-- Azalea Town's two thatched houses, as src/MapThings.lua has them: KURT's,
-- whose ridge comes towards us under crossed logs, and the charcoal makers',
-- with its chimney.  Pieces and colours are src/OldParts.lua's.
local folder = (...):gsub("[^.]+$", "")
local OldParts = require(folder .. "OldParts")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local ThatchHouses = {}

local INK, GRAY, WHITE = Parts.INK, Parts.GRAY, Parts.WHITE
local STRAW = { { 247, 222, 123 }, { 222, 181, 82 }, { 189, 140, 57 }, { 148, 99, 49 }, { 107, 66, 41 } }
local STONE, TIMBER, RED = OldParts.STONE, OldParts.TIMBER, OldParts.RED
local LOG = { 90, 66, 74 }

local WIDE = 80

-- A bundle of straw is a short stroke, lighter or darker than those around
-- it.  `slant` is how much a stroke goes down by column.
local function straw(column, line, slant, base)
  local along = line - math.floor(column * slant)
  local strand = Pixels.chance(math.floor(column / 6 + along % 5 * 0.4), along, 11)
  local tone = base + (strand > 0.84 and -1 or strand < 0.2 and 1 or 0)
  return STRAW[math.max(1, math.min(4, tone))]
end

local GABLE = { high = 19, deep = 32, eave = 6 }

-- Both slopes of a roof whose end is seen, from its ridge to the eaves.
local function slopes(c, y)
  local middle = (WIDE - 1) / 2
  for column = 0, WIDE - 1 do
    local away = math.abs(column - middle)
    local top = y + math.floor(GABLE.high * away / middle + 0.5)
    for line = 0, GABLE.deep - 1 do
      local left = GABLE.deep - 1 - line
      local tone = straw(away, line + 40, 0.45, column < middle and 3 or 2)
      if left < GABLE.eave then tone = STRAW[left < 2 and 5 or 4] end
      if left == GABLE.eave then tone = STRAW[1] end
      if line == 0 or left == 0 or column == 0 or column == WIDE - 1 then tone = INK end
      c:dot(tone, column, top + line)
    end
  end
end

-- Logs crossed over the ridge, one pair after another.
local function crossed(c, x, y, count)
  for i = 0, count - 1 do
    local top = y + i * 7
    c:box(INK, x + 3, top, 6, 7)
    c:box(LOG, x + 4, top + 1, 4, 5)
    c:box(INK, x, top + 1, 4, 3)
    c:box(INK, x + 8, top + 1, 4, 3)
    c:box(LOG, x + 1, top + 2, 2, 1)
    c:box(LOG, x + 9, top + 2, 2, 1)
  end
end

local function ball(c, x, y)
  c:box(INK, x, y, 8, 8)
  c:box(RED[2], x + 1, y + 1, 6, 3)
  c:box(RED[1], x + 2, y + 1, 2, 1)
  c:box(WHITE, x + 1, y + 5, 6, 2)
  c:box(WHITE, x + 3, y + 3, 2, 2)
end

local function front(c, leaf)
  OldParts.wall(c, 7, 50, 65, 28, {})
  OldParts.window(c, 41, 58, 23, 11)
  OldParts.door(c, leaf, 17, 60, 18)
end

function ThatchHouses.kurts()
  return Picture.draw(WIDE, 80, function(c)
    front(c, OldParts.OAK)
    OldParts.gableWall(c, 0, 4, { w = WIDE, high = GABLE.high, deep = GABLE.deep }, 52)
    c:box(INK, 7, 52, 65, 4)
    c:box(TIMBER[1], 8, 53, 63, 2)
    slopes(c, 4)
    crossed(c, 34, 0, 5)
    ball(c, 36, 43)
  end)
end

local HIP = { top = 13, h = 41, cut = 11, crest = 28 }

local function hipCut(line)
  local edge = math.min(line, HIP.h - 1 - line)
  return math.max(0, HIP.cut - edge)
end

local function hipped(c)
  for line = 0, HIP.h - 1 do
    local cut = hipCut(line)
    for column = cut, WIDE - 1 - cut do
      local side = math.min(column, WIDE - 1 - column) - cut
      local base = side < 8 and 3 or line < HIP.h * 0.55 and 2 or 3
      local tone = straw(line, column, 0.2, base)
      if HIP.h - 1 - line < 5 then tone = STRAW[4] end
      if side == 0 or line == 0 or line == HIP.h - 1 then tone = INK end
      c:dot(tone, column, HIP.top + line)
    end
  end
end

-- The straw is thicker along its ridge, and three logs hold it down.
local function crest(c)
  local x, y = (WIDE - HIP.crest) / 2, HIP.top - 4
  c:box(INK, x, y, HIP.crest, 11)
  c:box(STRAW[1], x + 1, y + 1, HIP.crest - 2, 3)
  c:box(STRAW[2], x + 1, y + 4, HIP.crest - 2, 4)
  c:box(STRAW[4], x + 1, y + 8, HIP.crest - 2, 2)
  for i = 0, 2 do
    c:box(INK, x + 3 + i * 9, y - 3, 5, 11)
    c:box(RED[3], x + 4 + i * 9, y - 2, 3, 9)
    c:box(RED[2], x + 4 + i * 9, y - 2, 1, 9)
  end
end

local function chimney(c)
  c:box(INK, 60, 0, 12, 10)
  c:box(STONE[1], 61, 1, 10, 8)
  c:box(STONE[2], 66, 1, 5, 8)
  c:box(GRAY, 62, 2, 8, 2)
  c:box(INK, 62, 9, 8, 8)
  c:box(STONE[2], 63, 9, 6, 8)
end

function ThatchHouses.kiln()
  return Picture.draw(WIDE, 80, function(c)
    front(c, OldParts.OAK)
    chimney(c)
    hipped(c)
    crest(c)
  end)
end

-- Firewood, tied: the cut ends of the logs are seen.
function ThatchHouses.logs()
  return Picture.draw(16, 16, function(c)
    c:box(GRAY, 2, 13, 14, 2)
    for i, at in ipairs({ { 1, 7 }, { 8, 7 }, { 4, 2 } }) do
      c:box(INK, at[1], at[2], 7, 7)
      c:box(OldParts.OAK[2], at[1] + 1, at[2] + 1, 5, 5)
      c:box(OldParts.OAK[1], at[1] + 2, at[2] + 2, 3, 3)
      c:box(OldParts.OAK[3], at[1] + 3, at[2] + 3, 1, 1)
      if i == 3 then c:box(WHITE, at[1] + 1, at[2] + 4, 5, 1) end
    end
  end)
end

return ThatchHouses
