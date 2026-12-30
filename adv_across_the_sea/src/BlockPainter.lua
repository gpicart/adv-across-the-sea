-- Paints the blocks of a map of ours, each in two layers, as the engine draws
-- them: under and over the people.  The ground is Kanto's (src/HostTiles.lua)
-- and on it are the pictures that stand there.
local BlockPainter = {}
BlockPainter.__index = BlockPainter

local CELL, SIZE = 16, 256

-- `blocks`: src/MapBlocks.lua.  `pictures(name, frame)` gives the picture of one
-- of src/MapThings.lua.
function BlockPainter.new(blocks, tiles, pictures)
  return setmetatable({ blocks = blocks, tiles = tiles, pictures = pictures }, BlockPainter)
end

local function copy(colors)
  local out = {}
  for at = 0, SIZE - 1 do out[at] = colors[at] end
  return out
end

-- Whether a cell is above those a thing stands on.
local function isAbove(thing, cell) return not thing.kind.flat and cell.y <= thing.y - thing.kind.cells[2] end

-- The part of a picture that falls on a cell.  Above the cells it stands on
-- it goes over the people; on them it hides whatever was over them.
local function stand(picture, thing, cell, under, over)
  local left = (cell.x - thing.x) * CELL
  local top = picture.height - (thing.y + 1 - cell.y) * CELL
  local above = isAbove(thing, cell)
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

-- How many pictures the map has of what moves in it.
function BlockPainter:frames()
  local most = 0
  for _, block in ipairs(self.blocks.list) do
    for _, thing in ipairs(block.cell and block.cell.things or {}) do most = math.max(most, thing.kind.frames or 0) end
  end
  return most
end

-- Whether some of that is seen in a layer of a block, "under" or "over".
function BlockPainter.sways(_, block, layer)
  for _, thing in ipairs(block.cell and block.cell.things or {}) do
    if thing.kind.frames and isAbove(thing, block.cell) == (layer == "over") then return true end
  end
  return false
end

-- The pictures on a cell: those that lie on the ground, or the rest.
function BlockPainter:pictured(block, frame, isFlat, under, over)
  for _, thing in ipairs(block.cell and block.cell.things or {}) do
    if (thing.kind.flat or false) == isFlat then
      stand(self.pictures(thing.name, thing.kind.frames and frame), thing, block.cell, under, over)
    end
  end
end

-- The two layers of a block: colours by pixel, nil where it is see-through.
-- `frame`: in which picture of what moves, from 0.  `moved`: the ground, where
-- it moves by itself, as the sea is then.
function BlockPainter:paint(block, frame, moved)
  local under, over = moved or self.tiles:block(block.ground, "under"), self.tiles:block(block.ground, "over")
  if not (block.cell or block.side) then return under, over end
  under, over = copy(under), copy(over)
  self:pictured(block, frame, true, under, over)
  if block.side then lean(self.tiles, block.side, under, over) end
  self:pictured(block, frame, false, under, over)
  if block.cell and block.cell.tip then
    for at, color in pairs(self.tiles:block(block.cell.tip, "over")) do over[at] = color end
  end
  return under, over
end

-- What of a block hides a reflection in its water: the rocks around it and what
-- stands there.  `under`: what `paint` gives.
function BlockPainter:cover(block, under)
  local ground, rocks, out = self.tiles:block(block.ground, "under"), self.tiles:hides(block.ground), {}
  for at, color in pairs(under) do
    if rocks[at] or color ~= ground[at] then out[at] = color end
  end
  return out
end

return BlockPainter
