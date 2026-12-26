-- Paints the blocks of a map of ours, each in two layers, as the engine draws
-- them: under and over the people.  The ground is Kanto's (src/HostTiles.lua)
-- and on it are the pictures that stand there.
local BlockPainter = {}
BlockPainter.__index = BlockPainter

local CELL, SIZE = 16, 256

-- `blocks`: src/MapBlocks.lua.  `pictures(name)` gives the picture of one of
-- src/MapThings.lua.
function BlockPainter.new(blocks, tiles, pictures)
  return setmetatable({ blocks = blocks, tiles = tiles, pictures = pictures }, BlockPainter)
end

local function copy(colors)
  local out = {}
  for at = 0, SIZE - 1 do out[at] = colors[at] end
  return out
end

-- The part of a picture that falls on a cell.  Above the cells it stands on
-- it goes over the people; on them it hides whatever was over them.
local function stand(picture, thing, cell, under, over)
  local left = (cell.x - thing.x) * CELL
  local top = picture.height - (thing.y + 1 - cell.y) * CELL
  local above = cell.y <= thing.y - thing.kind.cells[2]
  for at = 0, SIZE - 1 do
    local x, y = left + at % CELL, top + math.floor(at / CELL)
    local color = x < picture.width and y >= 0 and picture.pixels[y * picture.width + x]
    if color and above then over[at] = color elseif color then under[at], over[at] = color, nil end
  end
end

-- The side of a building, out of a block of Kanto's: all of it but the grass
-- and the path there.
local function lean(tiles, side, under, over)
  local ground, seen = tiles:nature(), tiles:block(side, "under")
  for at = 0, SIZE - 1 do
    if seen[at] and not ground[seen[at]] then under[at] = seen[at] end
  end
  local tip = copy(over)
  for at, color in pairs(tiles:block(side, "over")) do
    if not ground[color] then over[at] = tip[at] or color end
  end
end

-- The two layers of a block: colours by pixel, nil where it is see-through.
function BlockPainter:paint(block)
  local under, over = self.tiles:block(block.ground, "under"), self.tiles:block(block.ground, "over")
  if not (block.cell or block.side) then return under, over end
  under, over = copy(under), copy(over)
  if block.side then lean(self.tiles, block.side, under, over) end
  if not block.cell then return under, over end
  for _, thing in ipairs(block.cell.things) do
    stand(self.pictures(thing.name), thing, block.cell, under, over)
  end
  if block.cell.tip then
    for at, color in pairs(self.tiles:block(block.cell.tip, "over")) do over[at] = color end
  end
  return under, over
end

return BlockPainter
