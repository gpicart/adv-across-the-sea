-- A station of the MAGNET TRAIN inside: behind, the line under a roof of
-- glass and the train that waits; the platform with its yellow line; the
-- barrier with the two gates; and the hall, where one waits.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local TrainPicture = require(folder .. "TrainPicture")
local T = require(folder .. "StudioTones")

local StationHall = {}

local WIDE, HIGH = 240, 232
local INK, WHITE, CREAM, STEEL, BLUE = T.INK, T.WHITE, T.CREAM, T.STEEL, T.BLUE
local GLASS, GOLD, NIGHT = T.GLASS, T.GOLD, T.NIGHT
local RAIL, PLATFORM, HALL, STEP = 74, 80, 128, 224 -- where each begins, in pixels
local TRAIN = { x = -60, y = 34 }
local PAVING = { { 214, 217, 226 }, { 203, 206, 218 }, { 182, 185, 202 } }
local TILE = { { 230, 240, 247 }, { 218, 231, 242 }, { 194, 211, 229 }, { 244, 249, 252 } }

-- The far side: panes of glass between white pillars, and the city's hills.
local function farSide(c)
  c:box(INK, 0, 0, WIDE, 34)
  c:box(CREAM[1], 0, 1, WIDE, 3) c:box(CREAM[3], 0, 4, WIDE, 1)
  for y = 6, 29 do c:box(y < 12 and GLASS[3] or y < 19 and GLASS[2] or GLASS[1], 0, y, WIDE, 1) end
  for x = 0, WIDE - 1 do
    local far = math.floor(22 + 5 * math.sin(x / 19) + 2 * math.sin(x / 7))
    c:box({ 160, 196, 214 }, x, far, 1, 30 - far)
    local near = math.floor(26 + 2 * math.sin(x / 11 + 2))
    c:box({ 126, 178, 158 }, x, near, 1, 30 - near)
  end
  for x = -8, WIDE, 48 do
    c:box(INK, x, 4, 16, 30)
    c:box(CREAM[1], x + 1, 4, 5, 29) c:box(CREAM[2], x + 6, 4, 6, 29) c:box(CREAM[3], x + 12, 4, 3, 29)
    c:box(BLUE[4], x + 1, 12, 14, 4) c:box(GOLD[2], x + 1, 16, 14, 1)
  end
  for x = 23, WIDE, 48 do c:box(CREAM[1], x, 5, 2, 25) end
  c:box(STEEL[3], 0, 30, WIDE, 3) c:box(STEEL[1], 0, 30, WIDE, 1)
end

local function rail(c)
  c:box(NIGHT[2], 0, 34, WIDE, PLATFORM - 34)
  c:box(NIGHT[1], 0, 35, WIDE, 2)
  c:box(STEEL[4], 0, RAIL - 1, WIDE, 5)
  c:box(STEEL[2], 0, RAIL - 1, WIDE, 1)
  for x = 4, WIDE, 12 do c:box(T.TEAL[1], x, RAIL + 1, 5, 1) end
end

local function platform(c)
  for y = PLATFORM, HALL - 1 do
    for x = 0, WIDE - 1 do
      local isLine = x % 32 == 0 or (y - PLATFORM) % 16 == 15
      local isPale = (math.floor(x / 32) + math.floor((y - PLATFORM) / 16)) % 2 == 0
      c:dot(isLine and PAVING[3] or isPale and PAVING[1] or PAVING[2], x, y)
    end
  end
  c:box(INK, 0, PLATFORM - 1, WIDE, 1)
  c:box(WHITE, 0, PLATFORM, WIDE, 2)
  c:box(GOLD[2], 0, PLATFORM + 4, WIDE, 5)
  c:box(GOLD[3], 0, PLATFORM + 8, WIDE, 1)
  for x = 1, WIDE, 4 do c:box(GOLD[1], x, PLATFORM + 5, 2, 2) end
end

local function hall(c)
  for y = HALL, STEP - 1 do
    for x = 0, WIDE - 1 do
      local dx, dy = x % 16, (y - HALL) % 16
      local isPale = (math.floor(x / 16) + math.floor((y - HALL) / 16)) % 2 == 0
      local tone = isPale and TILE[1] or TILE[2]
      if dx == 0 or dy == 0 then tone = TILE[3] elseif dx + dy == 5 or dx + dy == 7 and dx > 2 and dy > 2 then
        tone = TILE[4]
      end
      c:dot(y < HALL + 4 and T.shade(tone, 0.84) or x < 7 and T.shade(tone, 0.88) or tone, x, y)
    end
  end
  -- The way from the door to the gates.
  c:box(BLUE[3], 98, HALL + 4, 1, STEP - HALL - 4) c:box(BLUE[3], 141, HALL + 4, 1, STEP - HALL - 4)
  for i, tone in ipairs({ CREAM[1], CREAM[2], CREAM[3], INK }) do
    c:box(tone, i - 1, HALL + 2, 1, STEP - HALL - 2) c:box(tone, WIDE - i, HALL + 2, 1, STEP - HALL - 2)
  end
  c:box(INK, 0, STEP, WIDE, 5)
  c:box(CREAM[1], 0, STEP + 1, WIDE, 1) c:box(CREAM[2], 0, STEP + 2, WIDE, 1) c:box(CREAM[3], 0, STEP + 3, WIDE, 1)
end

function StationHall.draw()
  return Picture.draw(WIDE, HIGH, function(c)
    farSide(c)
    rail(c)
    TrainPicture.paint({ width = 332, height = 41, dot = function(_, rgb, x, y)
      if x >= 0 and y >= 0 and x < 332 and y < 41 then c:dot(rgb, x + TRAIN.x, y + TRAIN.y) end
    end, box = c.box })
    platform(c)
    hall(c)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function StationHall.add(pieces)
  pieces.trackSide = { draw = function() return Picture.draw(1, 1, function() end) end, high = 5, flat = true,
    solid = { ("#"):rep(15), ("#"):rep(15), ("#"):rep(15), ("#"):rep(15), ("#"):rep(15) } }
  return pieces
end

return StationHall
