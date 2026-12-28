-- Azalea Town's two thatched houses, as src/MapThings.lua has them: KURT's,
-- whose ridge comes towards us under crossed logs, and the charcoal makers',
-- with its chimney.  Pieces and colours are src/OldParts.lua's.
local folder = (...):gsub("[^.]+$", "")
local DeepRoof = require(folder .. "DeepRoof")
local OldParts = require(folder .. "OldParts")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local ThatchHouses = {}

local INK, GRAY, WHITE = Parts.INK, Parts.GRAY, Parts.WHITE
-- From the light to the shade.
local STRAW = { { 247, 222, 123 }, { 222, 181, 82 }, { 189, 140, 57 }, { 148, 99, 49 }, { 107, 66, 41 } }
local STONE, TIMBER, RED = OldParts.STONE, OldParts.TIMBER, OldParts.RED
local LOG = { 90, 66, 74 }

local WIDE = 80

local DARKER = { { 181, 206, 173 }, { 140, 165, 156 } }

-- KURT's ridge comes towards us; the charcoal makers' roof is level in its
-- middle, and round at its sides.
local GABLE = { x = 0, y = 4, w = WIDE, flat = 0, high = 19, deep = 45, thick = 8, base = 3, skin = DeepRoof.straw,
  straw = true }
local KILN = { x = 0, y = 9, w = WIDE, flat = 36, high = 12, deep = 36, thick = 7, base = 3, bend = 1.5,
  skin = DeepRoof.straw, straw = true }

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

local function front(c, leaf, top, foot)
  OldParts.wall(c, 7, top, 65, foot - top, {})
  OldParts.window(c, 41, foot - 20, 23, 11)
  OldParts.door(c, leaf, 17, foot - 18, 18)
end

function ThatchHouses.kurts()
  return Picture.draw(WIDE, 92, function(c)
    front(c, OldParts.OAK, 62, 90)
    OldParts.gableWall(c, 0, 4, { w = WIDE, high = GABLE.high, deep = GABLE.deep }, 65)
    c:box(INK, 7, 64, 65, 4)
    c:box(TIMBER[1], 8, 65, 63, 2)
    DeepRoof.draw(c, DeepRoof.tones(STRAW), GABLE)
    crossed(c, 34, 0, 7)
    ball(c, 36, 55)
  end)
end

local CREST = 34 -- how wide it is

-- The straw is thicker along its ridge, and three logs hold it down.
local function crest(c)
  local x, y = (WIDE - CREST) / 2, KILN.y - 5
  c:box(INK, x, y, CREST, 11)
  c:box(STRAW[1], x + 1, y + 1, CREST - 2, 3)
  c:box(STRAW[2], x + 1, y + 4, CREST - 2, 4)
  c:box(STRAW[4], x + 1, y + 8, CREST - 2, 2)
  for i = 0, 2 do
    c:box(INK, x + 4 + i * 11, y - 3, 5, 11)
    c:box(RED[3], x + 5 + i * 11, y - 2, 3, 9)
    c:box(RED[2], x + 5 + i * 11, y - 2, 1, 9)
  end
end

-- It stands on the right slope, and throws its shadow down it.
local function chimney(c)
  c:box(STRAW[5], 70, 20, 4, 10)
  c:box(INK, 59, 6, 12, 23)
  c:box(STONE[1], 60, 7, 10, 5)
  c:box(INK, 62, 9, 6, 2)
  c:box(STONE[1], 60, 12, 6, 16)
  c:box(STONE[2], 66, 12, 4, 16)
  c:box(GRAY, 60, 16, 10, 1)
  c:box(GRAY, 60, 22, 10, 1)
end

function ThatchHouses.kiln()
  return Picture.draw(WIDE, 80, function(c)
    front(c, OldParts.OAK, 44, 78)
    c:box(INK, 7, 53, 65, 4)
    c:box(TIMBER[1], 8, 54, 63, 1)
    c:box(TIMBER[2], 8, 55, 63, 1)
    DeepRoof.shade(c, DARKER, KILN, 8, 70, 5)
    DeepRoof.draw(c, DeepRoof.tones(STRAW), KILN)
    chimney(c)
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
