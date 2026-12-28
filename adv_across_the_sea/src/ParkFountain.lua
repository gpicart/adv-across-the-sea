-- The fountain of the National Park, whose water moves: a jet that falls in a
-- bowl, and from its rim in the basin below.  Three cells wide.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local ParkFountain = { FRAMES = 8 } -- its pictures, one after another and again

local WIDTH, HEIGHT, MIDDLE = 48, 64, 23.5
local INK, WHITE = Parts.INK, Parts.WHITE
local STONE = { { 239, 247, 255 }, { 206, 214, 231 }, { 173, 181, 206 }, { 132, 140, 173 } }
local WATER = { { 222, 247, 255 }, { 165, 214, 255 }, { 115, 173, 239 }, { 74, 132, 214 } }

-- Seen from above and in front: the line of its middle, half its width and
-- half its height, how thick its rim is and how deep its side.
local BASIN = { y = 47, wide = 24, high = 11, rim = 3, side = 5 }
local BOWL = { y = 25, wide = 13, high = 5, rim = 2, side = 6, foot = 4 }
local COLUMN = { top = 29, foot = 48, half = 4 }

-- What falls from the bowl: which way, in degrees; those of the front come
-- after the column.
local BEHIND, BEFORE = { 200, 340 }, { 25, 65, 115, 155 }
local REACH, DROP = { 17, 6 }, 1.7 -- where it falls in the basin, and how it bends
local DROPS, GUSH, TOP = 10, 19, 4 -- of the jet: how many, how high, and its highest line
local DASH, SPEED = 6, 3 -- pixels between two lights of what falls, and how many it goes in a picture

local function round(value) return math.floor(value + 0.5) end

-- How far from the middle of an ellipse a pixel is: 1 at its edge.
local function depth(x, y, middle, line, wide, high)
  return math.sqrt(((x - middle) / wide) ^ 2 + ((y - line) / high) ^ 2)
end

-- The tone of a round stone at a column: the light is on the left.
local function stoneAt(x, half)
  local across = (x - MIDDLE) / half
  return across < -0.55 and STONE[1] or across < 0.1 and STONE[2] or across < 0.65 and STONE[3] or STONE[4]
end

-- Fills the pixels of a round thing; `tone(depth, x, y)` gives each its own.
local function fill(c, bowl, line, tone)
  for y = math.floor(line - bowl.high), math.ceil(line + bowl.high) do
    for x = 0, WIDTH - 1 do
      local far = depth(x, y, MIDDLE, line, bowl.wide, bowl.high)
      if far <= 1 then c:dot(tone(far, x, y), x, y) end
    end
  end
end

-- The side of a bowl, down to its foot, narrower there if it has a `foot`.
local function side(c, bowl)
  for step = bowl.side, 0, -1 do
    local narrow = bowl.foot and (step / bowl.side) ^ 2 * (bowl.wide - bowl.foot) or 0
    local ring = { wide = bowl.wide - narrow, high = bowl.high - narrow * bowl.high / bowl.wide }
    local edge = step == bowl.side
    fill(c, ring, bowl.y + step, function(far, x)
      local rim = math.abs(x - MIDDLE) > ring.wide - 1.2
      return (rim or edge and far > 0.86) and INK or stoneAt(x, ring.wide)
    end)
  end
end

-- Where what falls that way ends.
local function landing(way)
  local angle = math.rad(way)
  return MIDDLE + math.cos(angle) * REACH[1], BASIN.y + math.sin(angle) * REACH[2]
end

-- The rings on the water of the basin, wider with each picture: how light one
-- is at a pixel, or nil.
local function ringAt(x, y, turn)
  for number, ways in ipairs({ BEFORE, BEHIND }) do
    for i, way in ipairs(ways) do
      local age = (turn + i * 0.37 + number * 0.2) % 1
      local left, line = landing(way)
      local size = 1.5 + age * 6
      if math.abs(depth(x, y, left, line, size, size * 0.45) - 1) < 0.5 / (size * 0.45 + 0.5) then
        return age < 0.55 and WATER[1] or WATER[2]
      end
    end
  end
end

local function basinWater(turn)
  return function(far, _, y)
    if far > 0.93 or y < BASIN.y - 5 and far > 0.8 then return WATER[4] end
    return ringAt(x, y, turn) or WATER[3]
  end
end

local function bowlWater(turn)
  return function(far, _, y)
    if far > 0.85 and y < BOWL.y then return WATER[4] end
    local wave = math.abs(far - (turn * 2) % 1) < 0.16
    return wave and WATER[1] or WATER[2]
  end
end

-- A bowl with its rim of stone and its water.
local function vessel(c, bowl, water)
  side(c, bowl)
  fill(c, bowl, bowl.y, function(far, x, y)
    if far > 0.95 then return y < bowl.y and INK or STONE[3] end
    return y < bowl.y and STONE[2] or x < MIDDLE and STONE[1] or STONE[2]
  end)
  local inner = { wide = bowl.wide - bowl.rim - 1, high = bowl.high - bowl.rim * 0.6 - 0.6 }
  fill(c, { wide = inner.wide + 0.8, high = inner.high + 0.8 }, bowl.y, function() return STONE[4] end)
  fill(c, inner, bowl.y, water)
end

-- A thread of water from the rim of the bowl to the basin, with its lights
-- going down, and the foam where it falls.
local function thread(c, way, frame)
  local angle = math.rad(way)
  local x0, y0 = MIDDLE + math.cos(angle) * (BOWL.wide - 1), BOWL.y + math.sin(angle) * (BOWL.high - 1)
  local x1, y1 = landing(way)
  local wide = math.abs(math.cos(angle)) > 0.5 -- those of the front are thin and broken
  for y = round(y0), round(y1) do
    local down = (y - y0) / (y1 - y0)
    local x = round(x0 + (x1 - x0) * math.max(0, down) ^ (1 / DROP))
    local beat = (y - round(y0) - frame * SPEED) % DASH
    if wide or beat < 4 then c:dot(beat < 2 and WHITE or WATER[1], x, y) end
    if wide and beat < 5 then c:dot(beat < 3 and WATER[1] or WATER[2], x + (x < MIDDLE and 1 or -1), y) end
  end
  local splash = frame % 2
  c:dot(WHITE, round(x1) - 1 - splash, round(y1) - splash)
  c:dot(WHITE, round(x1) + 1 + splash, round(y1) - splash)
  c:box(WHITE, round(x1) - 1, round(y1) + 1, 3, 1)
end

local function column(c, frame)
  for x = MIDDLE - COLUMN.half + 0.5, MIDDLE + COLUMN.half - 0.5 do
    local edge = math.abs(x - MIDDLE) > COLUMN.half - 1
    c:box(edge and INK or stoneAt(x, COLUMN.half), x, COLUMN.top, 1, COLUMN.foot - COLUMN.top)
  end
  c:box(STONE[4], MIDDLE - 2.5, COLUMN.top, 6, 3) -- the shade of the bowl
  for x = -5, 5 do
    if (x + frame) % 4 ~= 0 then c:dot(WATER[1], MIDDLE + x + 0.5, COLUMN.foot - (x % 2)) end
  end
end

-- The jet: a stem that trembles, a head of foam, and drops that go up and fall
-- to both sides.
local function jet(c, frame)
  local top = TOP + (frame % 4 < 2 and 0 or 1)
  for y = top + 3, BOWL.y do
    local beat = (y + frame * SPEED) % DASH
    c:dot(beat < 2 and WHITE or WATER[1], 23, y)
    c:dot(beat < 4 and WATER[1] or WATER[2], 24, y)
    if y > top + 9 then c:dot(WATER[2], y % 2 == frame % 2 and 22 or 25, y) end
  end
  c:box(WHITE, 23, top, 2, 1)
  c:box(WHITE, 22, top + 1, 4, 3)
  for number = 0, DROPS - 1 do
    local age = (frame / ParkFountain.FRAMES + number * 0.31) % 1
    local toSide = (number % 2 == 0 and -1 or 1) * (4.5 + number % 5 * 1.1)
    local x = round(MIDDLE + toSide * age)
    local y = round(top + 2 - 3 * age + GUSH * age * age)
    c:dot(WHITE, x, y)
    c:dot(age < 0.75 and WATER[1] or WATER[2], x, y + 1)
  end
end

-- `frame`: which of its pictures, from 0.
function ParkFountain.draw(_, frame)
  frame = frame or 0
  local turn = frame / ParkFountain.FRAMES
  return Picture.draw(WIDTH, HEIGHT, function(c)
    vessel(c, BASIN, basinWater(turn))
    for _, way in ipairs(BEHIND) do thread(c, way, frame) end
    column(c, frame)
    vessel(c, BOWL, bowlWater(turn))
    jet(c, frame)
    for _, way in ipairs(BEFORE) do thread(c, way, frame) end
  end)
end

return ParkFountain
