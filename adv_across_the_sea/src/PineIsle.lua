-- The islet in the lake of Violet City, put together from what is around it:
-- the grass, the rocks of the shore and a tree of Kanto's towns, read from the
-- player's own import (src/HostTiles.lua).  The lake's shore goes round water
-- and this one goes round land, so each side of the islet is the lake's
-- opposite one, and its corners are rounded here.

local PineIsle = {}

local CELL = 16
local WIDTH, HEIGHT = 48, 64
local LAND = { left = 2, top = 17, right = 45, bottom = 59 }
-- How round its corners are, above and below: no two alike, as nobody built it.
local ROUND = { above = { left = 13, right = 9 }, below = { left = 10, right = 15 } }
local SHADE = 4 -- pixels of water darkened by the shore, before it and beside it

local GRASS = { 0x008, 0x009, 0x010, 0x011 } -- two by two
-- The rows and columns of the lake's blocks that are its shore, from the
-- water to the grass.
local FRONT = { block = 0x1A6, 3, 2, 1, 0 }
local LEFT = { block = 0x1AF, 12, 13, 14, 15 }
local RIGHT = { block = 0x1AD, 3, 2, 1, 0 }
local BACK = { block = 0x133, 0, 1 }
local DARK = { block = 0x1A6, at = 6 * CELL } -- the water in the shade

-- A tree that stands alone, and where: its point, its crown and its foot.
local TREE = { x = 8, y = 5, rows = { { 0x00E, 0x00F }, { 0x01E, 0x01F }, { 0x026, 0x027 } } }

-- How many pixels a line loses at one end, `away` lines from the edge.
local function cut(radius, away)
  local rise = radius - away - 0.5
  return rise > 0 and math.floor(radius - math.sqrt(radius * radius - rise * rise) + 0.5) or 0
end

local function isLand(x, y)
  if y < LAND.top or y > LAND.bottom then return false end
  local above, below = y - LAND.top, LAND.bottom - y
  local left = math.max(cut(ROUND.above.left, above), cut(ROUND.below.left, below))
  local right = math.max(cut(ROUND.above.right, above), cut(ROUND.below.right, below))
  return x >= LAND.left + left and x <= LAND.right - right
end

-- How many pixels from here the land ends that way, up to `most`; nil if it
-- goes on.
local function toWater(x, y, dx, dy, most)
  for away = 1, most do
    if not isLand(x + dx * away, y + dy * away) then return away end
  end
end

-- The colour of the rocks at a pixel of the land, nil further in.
local function shore(tiles, x, y)
  local front = toWater(x, y, 0, 1, #FRONT)
  if front then return tiles:block(FRONT.block, "under")[FRONT[front] * CELL + x % CELL] end
  local left, right = toWater(x, y, -1, 0, #LEFT), toWater(x, y, 1, 0, #RIGHT)
  if left then return tiles:block(LEFT.block, "under")[y % CELL * CELL + LEFT[left]] end
  if right then return tiles:block(RIGHT.block, "under")[y % CELL * CELL + RIGHT[right]] end
  local back = toWater(x, y, 0, -1, #BACK)
  return back and tiles:block(BACK.block, "under")[BACK[back] * CELL + x % CELL]
end

local function grass(tiles, x, y)
  local block = GRASS[math.floor(y / CELL) % 2 * 2 + math.floor(x / CELL) % 2 + 1]
  return tiles:block(block, "under")[y % CELL * CELL + x % CELL]
end

local function isShaded(x, y)
  for up = 0, SHADE do
    local wide = math.floor(math.sqrt(SHADE * SHADE - up * up) + 0.5)
    if isLand(x - wide, y - up) or isLand(x, y - up) or isLand(x + wide, y - up) then return true end
  end
  return false
end

local function ground(tiles, x, y)
  if isLand(x, y) then return shore(tiles, x, y) or grass(tiles, x, y) end
  return isShaded(x, y) and tiles:block(DARK.block, "under")[DARK.at] or nil
end

-- A block of the tree without the grass behind it, which would hide the water.
local function plant(tiles, pixels, block, left, top)
  local behind = tiles:colorsOf(GRASS)
  local under, over = tiles:block(block, "under"), tiles:block(block, "over")
  for at = 0, CELL * CELL - 1 do
    local color = over[at] or under[at]
    if color and not behind[color] then
      pixels[(top + math.floor(at / CELL)) * WIDTH + left + at % CELL] = color
    end
  end
end

function PineIsle.draw(tiles)
  local pixels = {}
  for y = 0, HEIGHT - 1 do
    for x = 0, WIDTH - 1 do pixels[y * WIDTH + x] = ground(tiles, x, y) end
  end
  for row, blocks in ipairs(TREE.rows) do
    for column, block in ipairs(blocks) do
      plant(tiles, pixels, block, TREE.x + (column - 1) * CELL, TREE.y + (row - 1) * CELL)
    end
  end
  return { width = WIDTH, height = HEIGHT, pixels = pixels }
end

return PineIsle
