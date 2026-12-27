-- What does not move in Goldenrod City's GYM, a greenhouse: tiles with the
-- sun that comes in through the roof, hearts of small stones, the maze of
-- flowers (src/GreenhouseBeds.lua) and the iron and glass around
-- (src/GreenhouseWall.lua), by which the garden is seen.
--
--   .  tiles    F  flowers    S  a statue    W  the glass at the end
--   L  the glass at the sides
local folder = (...):gsub("[^.]+$", "")
local GreenhouseBeds = require(folder .. "GreenhouseBeds")
local GreenhouseWall = require(folder .. "GreenhouseWall")
local HoleFloor = require(folder .. "HoleFloor")

local GreenhouseFloor = {}

local CELL = 16
GreenhouseFloor.LEFT, GreenhouseFloor.TOP = 7, 5 -- the first cell of the maze
GreenhouseFloor.MAZE = {
  "FF................FF",
  ".......FFFFF........",
  "..FFFFFF....FFFFFF..",
  "...FFF.F..FFF.FFF..F",
  ".F..F....FF....F....",
  ".F..F.........F.....",
  "....F..F..F...F.FF..",
  ".FFFF..F..F...F..FF.",
  "..F...........FF..F.",
  "...FF.F.FF..F...F.F.",
  ".F..F..........FF.F.",
  "..F.FF........F...F.",
  "F....F..........FF..",
  "......F.FFFF..FFF.F.",
  ".S..S.FFF..FF.F.....",
  "F......FF....FF.F...",
  "..........FF......FF",
}

local function rows()
  local out = {}
  local side = ("L"):rep(GreenhouseFloor.LEFT)
  for y = 1, GreenhouseFloor.TOP do out[y] = ("W"):rep(#side * 2 + #GreenhouseFloor.MAZE[1]) end
  for _, row in ipairs(GreenhouseFloor.MAZE) do out[#out + 1] = side .. row .. side end
  return out
end

GreenhouseFloor.FLOOR = HoleFloor.new(rows(), ".FS", "all")
GreenhouseFloor.BEDS = GreenhouseBeds.new(GreenhouseFloor.MAZE)

local TILE = { { 255, 239, 214 }, { 247, 222, 198 }, { 231, 198, 181 }, { 247, 156, 165 }, { 231, 115, 140 } }
local HEARTS = { { 255, 206, 214 }, { 255, 140, 165 }, { 231, 74, 115 }, { 173, 41, 90 }, { 255, 247, 239 } }
local SHADE = { 0.87, 0.84, 0.95 } -- of the roof's iron and of the flowers

local shaded = {}

local function shade(rgb)
  if not shaded[rgb] then
    shaded[rgb] = { rgb[1] * SHADE[1], rgb[2] * SHADE[2], rgb[3] * SHADE[3] }
  end
  return shaded[rgb]
end

-- Tiles with eight sides, and a small pink one between them.
local function tileAt(x, y)
  local dx, dy = x % CELL, y % CELL
  local cx, cy = math.min(dx, CELL - dx), math.min(dy, CELL - dy)
  local corner = cx + cy
  if corner < 4 then return TILE[corner < 2 and 4 or 5] end
  if corner == 4 or dx == 0 or dy == 0 then return TILE[3] end
  if dx == 1 or dy == 1 then return TILE[1] end
  return TILE[(math.floor(x / CELL) + math.floor(y / CELL)) % 2 == 0 and 1 or 2]
end

local PANE = { w = 52, h = 60, line = 5 } -- the glass of the roof, as the sun draws it

local function isUnderIron(x, y)
  return (x + y * 0.55) % PANE.w < PANE.line or (y - x * 0.12) % PANE.h < PANE.line
end

-- The light comes from the upper left, over the flowers.
local function isBeside(x, y)
  local column = math.floor((x - 5) / CELL) - GreenhouseFloor.LEFT
  local row = math.floor((y - 3) / CELL) - GreenhouseFloor.TOP
  return GreenhouseFloor.BEDS:has(column, row)
end

-- How far a point is inside a heart as wide as 2: up to 1.
local function heartAt(x, y)
  local a = x * x + (y - 0.62 * math.sqrt(math.abs(x))) ^ 2
  return math.sqrt(a)
end

-- { middle x, middle y, half its width }
local MOSAICS = { { 256, 121, 19 }, { 160, 306, 13 } }

local function mosaicAt(x, y)
  for _, one in ipairs(MOSAICS) do
    local far = heartAt((x - one[1]) / one[3], (one[2] - y) / one[3])
    if far <= 1.12 then
      local small = (x % 4 == 0 or (y + math.floor(x / 4) % 2 * 2) % 4 == 0)
      if far > 1 then return HEARTS[4] end
      if far > 0.86 then return HEARTS[5] end
      local tone = far > 0.62 and 3 or far > 0.34 and 2 or 1
      return small and HEARTS[math.min(4, tone + 1)] or HEARTS[tone]
    end
  end
end

local function floorPart(c, wide, high)
  for y = GreenhouseFloor.TOP * CELL, high - 1 do
    for x = GreenhouseFloor.LEFT * CELL, wide - GreenhouseFloor.LEFT * CELL - 1 do
      local tone = mosaicAt(x, y) or tileAt(x, y)
      if isUnderIron(x, y) or isBeside(x, y) or y < GreenhouseFloor.TOP * CELL + 5 then tone = shade(tone) end
      c:dot(tone, x, y)
    end
  end
end

local function draw(c)
  local floor = GreenhouseFloor.FLOOR
  floorPart(c, floor.wide, floor.high)
  GreenhouseWall.draw(c, floor.wide, floor.high)
end

-- `pieces`: those of src/Furniture.lua.
function GreenhouseFloor.add(pieces)
  pieces.greenhouse = GreenhouseFloor.FLOOR:piece(draw)
  GreenhouseFloor.BEDS:add(pieces)
  return pieces
end

return GreenhouseFloor
