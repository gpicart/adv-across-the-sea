-- Goldenrod City's GYM, a greenhouse: pink tiles, the maze of flowers
-- (src/GreenhouseBeds.lua), a heart where one comes in, the garden at both
-- sides (src/GreenhouseGarden.lua) and the wall with its windows
-- (src/GreenhouseWall.lua).
--
--   .  tiles    F  flowers    S  a statue    W  the wall
--   L  the garden
local folder = (...):gsub("[^.]+$", "")
local GreenhouseBeds = require(folder .. "GreenhouseBeds")
local GreenhouseGarden = require(folder .. "GreenhouseGarden")
local GreenhouseWall = require(folder .. "GreenhouseWall")
local GymRoom = require(folder .. "GymRoom")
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

GreenhouseFloor.FLOOR = HoleFloor.new(rows(), ".S", "all")

local TILE = { { 255, 239, 231 }, { 255, 222, 222 }, { 247, 198, 206 }, { 247, 156, 173 } }
local HEART = { { 255, 165, 181 }, { 247, 115, 140 }, { 222, 82, 115 }, { 255, 255, 255 }, { 206, 74, 115 } }

-- Square tiles in two tones, with a small dark one where four meet.
local function tiles(x, y)
  local column, line = x % CELL, y % CELL
  if column == 0 or line == 0 then return TILE[3] end
  if math.min(column, CELL - column) + math.min(line, CELL - line) < 4 then return TILE[4] end
  local isOdd = (math.floor(x / CELL) + math.floor(y / CELL)) % 2 == 1
  return (isOdd and column > 1 and line > 1) and TILE[2] or TILE[1]
end

-- Whether a point from its middle is inside a heart of such a size.
local function isHeart(dx, dy, size)
  local x, y = (dx + 0.5) / size, 0.15 - (dy + 0.5) / size
  return (x * x + y * y - 1) ^ 3 - x * x * y ^ 3 <= 0
end

local function heartTone(dx, dy)
  if not isHeart(dx, dy, 13) then return nil end
  if not isHeart(dx, dy, 11.8) then return HEART[5] end
  if not isHeart(dx, dy, 9.8) then return HEART[4] end
  if dx % 6 == 0 or dy % 6 == 0 then return HEART[3] end
  return HEART[dx + dy < -10 and 1 or 2]
end

-- Of small stones, between the statues.
local function heart(c, x, y)
  for dy = -17, 17 do
    for dx = -17, 17 do c:dot(heartTone(dx, dy), x + dx, y + dy) end
  end
end

local PETALS = { { 130, 120 }, { 150, 230 }, { 230, 160 }, { 300, 206 }, { 250, 310 }, { 330, 120 }, { 410, 170 },
  { 214, 246 }, { 390, 330 }, { 190, 98 } }

local function loose(c)
  for _, one in ipairs(PETALS) do
    c:box({ 255, 132, 173 }, one[1], one[2], 2, 1)
    c:dot({ 255, 198, 214 }, one[1] + 1, one[2] + 1)
  end
  c:butterflies({ { 180, 204, { 255, 198, 99 }, { 231, 132, 66 } }, { 356, 170, { 173, 206, 255 }, { 107, 140, 222 } },
    { 286, 250, { 255, 255, 255 }, { 214, 189, 231 } } }, { 74, 57, 82 })
end

local function draw(c)
  local left, top = GreenhouseFloor.LEFT * CELL, GreenhouseFloor.TOP * CELL
  c:tiles(".FS", tiles)
  GreenhouseGarden.draw(c)
  c:shade(left, top, CELL, c.height - top, { 0.93, 0.9, 0.95 })
  GreenhouseWall.draw(c)
  c:shade(left, top - 1, c.width - left * 2, 6)
  heart(c, 160, 297)
  GreenhouseBeds.draw(c)
  loose(c)
end

-- `pieces`: those of src/Furniture.lua.
function GreenhouseFloor.add(pieces)
  pieces.greenhouse = GymRoom.piece(GreenhouseFloor.FLOOR, draw)
  return pieces
end

return GreenhouseFloor
