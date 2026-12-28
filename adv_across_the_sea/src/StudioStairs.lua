-- The stairs of the RADIO TOWER, in the wall and seen from before them: each
-- flight between two walls of its own, with rails of brass that end in a post
-- on the floor, and beside it a plate with the floor it goes to.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local T = require(folder .. "StudioTones")

local StudioStairs = {}

local INK, CREAM, GOLD, STEEL, NIGHT = T.INK, T.CREAM, T.GOLD, T.STEEL, T.NIGHT
local MIDDLE = 24 -- of the picture, which is three cells wide
local HALF = 9 -- of the opening

local function frame(c)
  c:box(INK, MIDDLE - HALF - 3, 2, HALF * 2 + 6, 30)
  c:box(CREAM[1], MIDDLE - HALF - 2, 3, HALF * 2 + 4, 29)
  c:box(CREAM[3], MIDDLE + HALF + 1, 4, 1, 28)
  c:box(GOLD[2], MIDDLE - HALF - 2, 3, HALF * 2 + 4, 1)
  c:box(INK, MIDDLE - HALF, 5, HALF * 2, 27)
end

-- A step: where one treads and what holds it up.
local function step(c, y, half, tread, riser, high)
  c:box(tread, MIDDLE - half, y, half * 2, high - 2)
  c:box(riser, MIDDLE - half, y + high - 2, half * 2, 2)
end

-- A rail between two points, with its light above.
local function rail(c, x, y, toX, toY)
  local long = math.abs(toY - y)
  for i = 0, long do
    local at = math.floor(x + (toX - x) * i / long + 0.5)
    local line = y + (toY > y and i or -i)
    c:box(INK, at - 1, line, 3, 1)
    c:dot(GOLD[1], at, line)
  end
end

local function post(c, x, y, high)
  c:box(INK, x - 2, y, 5, high)
  c:box(GOLD[2], x - 1, y + 1, 3, high - 2)
  c:box(GOLD[1], x - 1, y + 1, 1, high - 2)
  c:box(GOLD[3], x + 1, y + 2, 1, high - 3)
end

local WALLS = { { 250, 236, 205 }, { 234, 214, 184 } }
local STONE = { { 252, 248, 240 }, { 242, 235, 226 }, { 230, 221, 214 }, { 216, 205, 202 }, { 200, 188, 190 },
  { 183, 171, 179 } }

-- Up into the light: the steps are narrower the higher they are.
function StudioStairs.up()
  return Picture.draw(48, 48, function(c)
    frame(c)
    c:box(WALLS[1], MIDDLE - HALF + 1, 6, HALF * 2 - 2, 26)
    c:box(WALLS[2], MIDDLE - HALF + 1, 6, 2, 26)
    c:box(WALLS[2], MIDDLE + HALF - 3, 6, 2, 26)
    c:box(T.WHITE, MIDDLE - 4, 6, 8, 3)
    for i = 0, 5 do
      local half = math.min(HALF - 1, 5 + math.floor(i * 0.8))
      step(c, 9 + i * 4, half, STONE[6 - i], STEEL[i < 3 and 4 or 3], 4)
    end
    c:box(INK, MIDDLE - HALF - 2, 32, HALF * 2 + 4, 6)
    step(c, 32, HALF + 1, STONE[1], STEEL[3], 5)
    rail(c, MIDDLE - HALF, 28, MIDDLE - 5, 9)
    rail(c, MIDDLE + HALF - 1, 28, MIDDLE + 4, 9)
    post(c, MIDDLE - HALF - 1, 25, 14)
    post(c, MIDDLE + HALF, 25, 14)
    T.shadow(c, MIDDLE - HALF - 1, 36, HALF * 2 + 2, 2)
  end)
end

-- Down into the dark: the steps go away and lower, and less is seen of each.
function StudioStairs.down()
  return Picture.draw(48, 48, function(c)
    frame(c)
    c:box(NIGHT[3], MIDDLE - HALF + 1, 6, HALF * 2 - 2, 26)
    c:box(NIGHT[2], MIDDLE - HALF + 1, 6, 2, 26)
    c:box(NIGHT[2], MIDDLE + HALF - 3, 6, 2, 26)
    local tones, y = { STONE[2], STONE[5], STEEL[4], STEEL[5], NIGHT[1] }, 32
    for i, high in ipairs({ 6, 5, 4, 3, 2 }) do
      y = y - high
      local half = HALF - 1 - math.floor(i * 0.7)
      c:box(tones[i], MIDDLE - half, y, half * 2, high - 1)
      c:box(NIGHT[3], MIDDLE - half, y + high - 1, half * 2, 1)
    end
    rail(c, MIDDLE - HALF, 24, MIDDLE - 5, 13)
    rail(c, MIDDLE + HALF - 1, 24, MIDDLE + 4, 13)
    c:box(INK, MIDDLE - HALF - 1, 32, HALF * 2 + 2, 3)
    c:box(GOLD[2], MIDDLE - HALF, 32, HALF * 2, 2)
    c:box(GOLD[1], MIDDLE - HALF, 32, HALF * 2, 1)
    post(c, MIDDLE - HALF - 1, 22, 15)
    post(c, MIDDLE + HALF, 22, 15)
  end)
end

-- The plate: a floor, and an arrow up or down; `x`, where it is in its cell,
-- on the side away from the stairs.
local function plate(number, isUp, x)
  return Picture.draw(16, 32, function(c)
    c:box(T.BLUE[3], x + 1, 9, 11, 13)
    T.round(c, { T.BLUE[4], T.BLUE[5], NIGHT[1] }, x, 7, 11, 14)
    T.write(c, number .. "F", T.WHITE, x + 2, 9)
    for i = 0, 2 do c:box(GOLD[1], x + 5 - i, isUp and 15 + i or 18 - i, i * 2 + 1, 1) end
  end)
end

-- `pieces`: those of src/Furniture.lua.
function StudioStairs.add(pieces)
  pieces.studioUp = { draw = StudioStairs.up, high = 3, flat = true }
  pieces.studioDown = { draw = StudioStairs.down, high = 3, flat = true }
  for number = 1, 5 do
    for side, x in pairs({ Left = 0, Right = 5 }) do
      pieces["up" .. number .. side] = { draw = function() return plate(number, true, x) end, high = 2, flat = true }
      pieces["down" .. number .. side] = { draw = function() return plate(number, false, x) end, high = 2,
        flat = true }
    end
  end
  return pieces
end

return StudioStairs
