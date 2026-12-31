-- The walls of Olivine City's GYM (src/FoundryFloor.lua): plates of steel, an
-- arch with a great wheel before the furnace, and pipes with their gauges at
-- both sides of the room.
local folder = (...):gsub("[^.]+$", "")
local GymGears = require(folder .. "GymGears")
local GymRoom = require(folder .. "GymRoom")

local FoundryWall = {}

local HIGH = 96 -- where the wall ends
local ARCH = { x = 216, y = 64, half = 62, foot = 88 }

local INK, RED = { 41, 41, 66 }, { 214, 66, 57 }
local STEEL = { { 222, 231, 239 }, { 198, 206, 222 }, { 173, 181, 206 }, { 148, 156, 189 }, { 123, 132, 165 },
  { 99, 107, 140 }, { 82, 90, 123 } }
local BRASS = { { 247, 206, 107 }, { 214, 165, 74 }, { 165, 115, 57 } }
local FIRE = { { 255, 206, 99 }, { 247, 148, 66 }, { 206, 90, 66 } }

local WHEEL = GymGears.first(216, 44, 34, 14, "steel")
FoundryWall.GEARS = { GymGears.with(WHEEL, 158, 62, 20, 9, "copper"), GymGears.with(WHEEL, 274, 62, 20, 9, "brass"),
  WHEEL }

local function sheet(c, x, y)
  c:boxes({ { STEEL[5], 0, 0, 32, 32 }, { STEEL[3], 1, 1, 30, 1 }, { STEEL[3], 1, 1, 1, 30 },
    { STEEL[4], 2, 2, 28, 28 },
    { STEEL[6], 0, 31, 32, 1 }, { STEEL[6], 31, 0, 1, 32 } }, x, y)
  for _, bolt in ipairs({ { 5, 5 }, { 26, 5 }, { 5, 26 }, { 26, 26 } }) do
    c:box(STEEL[6], x + bolt[1], y + bolt[2], 2, 2)
    c:dot(STEEL[1], x + bolt[1], y + bolt[2])
  end
end

local function plates(c)
  local wide = c.width
  c:boxes({ { STEEL[4], 0, 0, wide, HIGH }, { STEEL[2], 0, 0, wide, 6 }, { INK, 0, 6, wide, 1 } })
  for x = 0, wide - 1, 32 do
    sheet(c, x, 8)
    sheet(c, x, 40)
  end
  for _, x in ipairs({ 48, 96, 304, 352 }) do -- the mouths of the furnace
    c:boxes({ { INK, 0, 0, 32, 24 }, { FIRE[2], 2, 2, 28, 20 }, { FIRE[1], 2, 2, 28, 7 }, { INK, 9, 2, 1, 20 },
      { INK, 16, 2, 1, 20 }, { INK, 23, 2, 1, 20 } }, x, 16)
  end
  c:boxes({ { STEEL[6], 0, 73, wide, 16 }, { STEEL[5], 0, 74, wide, 3 }, { INK, 0, 72, wide, 1 },
    { STEEL[7], 0, 89, wide, 6 },
    { INK, 0, 95, wide, 1 } })
end

-- How far a point is from the middle of the arch.
local function reach(x, y)
  if y >= ARCH.y then return math.abs(x + 0.5 - ARCH.x) end
  return math.sqrt((x + 0.5 - ARCH.x) ^ 2 + ((y + 0.5 - ARCH.y) * 1.05) ^ 2)
end

local function fire(x, y)
  local isMixed = x % 8 < 4
  return FIRE[(y > 70 or y > 66 and isMixed) and 1 or (y > 44 or y > 40 and isMixed) and 2 or 3]
end

-- The furnace through the arch, its wheels, and the rim.
local function arch(c, drawGear)
  local left, right = ARCH.x - ARCH.half - 1, ARCH.x + ARCH.half + 1
  local inside = setmetatable({ dot = function(_, rgb, x, y)
    if y >= 0 and y < ARCH.foot and reach(x, y) <= 54 then c:dot(rgb, x, y) end
  end }, { __index = c })
  for y = 0, ARCH.foot - 1 do
    for x = left, right do
      local far = reach(x, y)
      local tone = far > 61 and INK or far > 58.5 and STEEL[1] or far > 55 and { 165, 173, 198 } or INK
      if far <= ARCH.half then c:dot(far <= 54 and fire(x, y) or tone, x, y) end
    end
  end
  for _, gear in ipairs(FoundryWall.GEARS) do drawGear(inside, gear) end
  for i = 0, 8 do
    local angle = math.pi * i / 8
    c:box(STEEL[6], ARCH.x - 1 + math.floor(-57.5 * math.cos(angle)), ARCH.y - 1 - math.ceil(54.8 * math.sin(angle)),
      2, 2)
  end
end

local function pipes(c, left)
  local long = c.height - 16
  for x = left, left + 16, 16 do
    c:boxes({ { INK, 0, 0, 16, long }, { { 165, 173, 198 }, 1, 0, 14, long }, { STEEL[1], 3, 0, 3, long },
      { STEEL[5], 11, 0, 4, long } }, x)
    for y = 24, long - 1, 64 do
      c:boxes({ { INK, 0, 0, 16, 8 }, { BRASS[2], 1, 1, 14, 6 }, { BRASS[1], 3, 1, 3, 6 },
        { BRASS[3], 11, 1, 4, 6 } }, x, y)
    end
  end
  c:box(INK, left, long - 1, 32, 1)
end

-- A gauge, and a red wheel that shuts the pipe.
local function gauge(c, x, y)
  c:rings(x, y, 9, 9, { { INK, 1 }, { STEEL[2], 0.9 }, { { 255, 255, 255 }, 0.68 } })
  c:line(RED, x, y, x + 4, y - 4)
  for _, spot in ipairs({ { 0, 0 }, { -5, 0 }, { 0, -5 } }) do c:dot(INK, x + spot[1], y + spot[2]) end
end

local function valve(c, x, y)
  local dark = { 74, 33, 49 }
  c:rings(x, y, 8, 8, { { dark, 1 }, { RED, 0.86 }, { dark, 0.55 }, { RED, 0.38 } })
  c:box(RED, x - 6, y, 12, 1)
  c:box(RED, x, y - 6, 1, 12)
end

-- `drawGear(canvas, gear)` draws each of its gears.
function FoundryWall.draw(c, drawGear)
  local right = c.width - 32
  plates(c)
  arch(c, drawGear)
  c:shade(32, HIGH, c.width - 64, 6, GymRoom.DEEP_SHADE)
  c:box(INK, 160, HIGH, 112, 1)
  for _, left in ipairs({ 0, right }) do
    pipes(c, left)
    gauge(c, left + 16, 120)
    gauge(c, left + 16, 248)
    valve(c, left + 16, 184)
  end
  c:box(GymRoom.BLACK, 0, c.height - 16, c.width, 16)
  c:box(INK, 0, c.height - 17, c.width, 1)
end

return FoundryWall
