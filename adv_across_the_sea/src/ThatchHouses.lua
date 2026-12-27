-- Azalea Town's two thatched houses, as src/MapThings.lua has them: KURT's,
-- whose ridge comes towards us under crossed logs, and the charcoal makers',
-- with its chimney.  Pieces and colours are src/OldParts.lua's.
local folder = (...):gsub("[^.]+$", "")
local OldParts = require(folder .. "OldParts")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local SolidParts = require(folder .. "SolidParts")

local ThatchHouses = {}

local INK, GRAY, WHITE = Parts.INK, Parts.GRAY, Parts.WHITE
local STONE, TIMBER, RED = OldParts.STONE, OldParts.TIMBER, OldParts.RED

local WIDE = 80

local THATCH = { { 255, 239, 148 }, { 239, 206, 107 }, { 214, 173, 74 }, { 181, 132, 57 }, { 132, 90, 49 },
  { 99, 66, 49 } }
local STONES = { { 222, 222, 231 }, { 181, 181, 198 }, { 132, 132, 156 }, { 107, 107, 132 } }
local SOOT = { 41, 33, 49 }

-- The walls' colours, by face: left, front and right.
local SKINS = {
  plaster = { { 247, 247, 222 }, { 222, 231, 198 }, { 165, 181, 165 } },
  rail = { { 214, 173, 115 }, { 173, 132, 90 }, { 115, 82, 66 } },
  boards = { { 165, 123, 82 }, { 132, 99, 66 }, { 90, 66, 57 }, { 82, 57, 49 } },
  shade = { { 148, 165, 156 }, { 107, 115, 132 }, { 181, 198, 173 } },
}

-- KURT's: its ridge comes towards us, and the gable is deep in the shadow of
-- the straw.
local GABLE = { x = 0, w = WIDE, y = 5, high = 19, deep = 36, thick = 8, back = 5 }
local GABLE_WALL = { x = 6, w = 67, top = 54, foot = 78, side = 7, rise = 4, skirt = 8, shadow = 4 }

-- The wall up to the straw, with its posts and what the roof darkens of it.
local function gableEnd(c)
  for column = 8, WIDE - 10 do
    local top = GABLE.y + SolidParts.gableFall(GABLE, column) + GABLE.deep
    for line = top, 53 do
      local deep = line - top
      c:dot(SKINS.shade[deep < 3 and 2 or deep < 7 and 1 or 3], column, line)
    end
  end
  for _, x in ipairs({ 22, 37, 52 }) do
    local top = GABLE.y + SolidParts.gableFall(GABLE, x + 2) + GABLE.deep - 2
    SolidParts.post(c, TIMBER, x, top, 5, 54 - top)
  end
  c:box(INK, 5, 51, 69, 6)
  c:box(TIMBER[1], 6, 52, 67, 1)
  c:box(TIMBER[2], 6, 53, 60, 3)
  c:box(TIMBER[3], 66, 53, 7, 3)
end

-- A roll of straw along the ridge, as light as it is round, and its end.
local function roll(c, x, y, h)
  local tones = { 3, 1, 1, 2, 2, 3, 3, 4, 5 }
  c:box(THATCH[6], x + 11, y + 4, 2, h - 6)
  c:box(INK, x, y + 1, 11, h)
  c:box(INK, x + 1, y, 9, h + 2)
  for i, tone in ipairs(tones) do c:box(THATCH[tone], x + i, y + 1, 1, h) end
  c:box(INK, x + 1, y + h - 8, 9, 1)
  c:box(THATCH[4], x + 1, y + h - 7, 9, 7)
  c:box(THATCH[3], x + 2, y + h - 6, 6, 5)
  c:box(THATCH[5], x + 4, y + h - 4, 3, 2)
end

-- Logs laid across the ridge, one after another, with their cut ends in sight
-- and the shadow of each on the straw.
local function crossed(c, x, y, count)
  for i = 0, count - 1 do
    local top = y + i * 8
    if i > 0 then c:box(THATCH[6], x + 3, top + 5, 15, 2) end
    c:box(INK, x, top + 1, 17, 5)
    c:box(INK, x + 3, top, 11, 5)
    c:box(TIMBER[1], x + 4, top + 1, 9, 1)
    c:box(TIMBER[2], x + 1, top + 2, 15, 2)
    c:box(TIMBER[3], x + 1, top + 4, 15, 1)
    c:box(OldParts.OAK[1], x + 1, top + 2, 2, 2)
    c:box(TIMBER[3], x + 14, top + 2, 2, 2)
  end
end

local function ball(c, x, y)
  c:box(INK, x, y, 8, 8)
  c:box(RED[2], x + 1, y + 1, 6, 3)
  c:box(RED[1], x + 2, y + 1, 2, 1)
  c:box(WHITE, x + 1, y + 5, 6, 2)
  c:box(WHITE, x + 3, y + 3, 2, 2)
end

-- The door, set back between its posts under a small lintel, and a window that
-- stands out of the wall over its own shadow.
local function solidFront(c)
  for _, x in ipairs({ 12, 34, 64 }) do SolidParts.post(c, TIMBER, x, 52, 5, 27) end
  c:box(INK, 16, 59, 18, 20)
  OldParts.door(c, OldParts.OAK, 17, 61, 18)
  c:box(SKINS.shade[2], 18, 61, 14, 2)
  OldParts.window(c, 41, 58, 21, 11)
  c:box(INK, 40, 68, 23, 3)
  c:box(TIMBER[1], 41, 69, 21, 1)
  c:box(STONE[1], 15, 77, 19, 1)
  c:box(STONE[2], 15, 78, 19, 1)
end

function ThatchHouses.kurts()
  return Picture.draw(WIDE, 80, function(c)
    SolidParts.wall(c, SKINS, GABLE_WALL)
    solidFront(c)
    gableEnd(c)
    SolidParts.gabled(c, THATCH, GABLE)
    roll(c, 34, 1, 39)
    crossed(c, 31, 2, 4)
    ball(c, 36, 47)
  end)
end

-- The charcoal makers': its ridge from side to side, straw in three layers on
-- its four slopes, and walls that turn away at both ends.
local KILN = { x = 0, w = 80, ridge = 11, eave = 57, side = 14, rise = 9, top = 22, thick = 7, layers = 3 }
local KILN_WALL = { x = 6, w = 67, top = 51, foot = 78, side = 7, rise = 4, skirt = 8, shadow = 11 }

-- The straw is thicker along its ridge, and three logs hold it down.
local function crest(c)
  local x, y, w = 18, 5, 44
  c:box(THATCH[5], x + 4, y + 11, w - 8, 3)
  c:box(INK, x, y + 1, w, 10)
  c:box(INK, x + 1, y, w - 2, 12)
  c:box(THATCH[1], x + 1, y + 1, w - 2, 3)
  c:box(THATCH[2], x + 1, y + 4, w - 2, 3)
  c:box(THATCH[4], x + 1, y + 7, w - 2, 3)
  c:box(THATCH[5], x + 1, y + 10, w - 2, 1)
  for column = x + 3, x + w - 4, 4 do c:box(THATCH[3], column, y + 2, 1, 4) end
  for _, at in ipairs({ x + 4, x + 17, x + 30 }) do
    c:box(THATCH[5], at + 6, y + 2, 2, 9)
    c:box(INK, at, y - 3, 6, 15)
    c:box(RED[2], at + 1, y - 2, 4, 5)
    c:box(RED[1], at + 1, y - 2, 4, 1)
    c:box(RED[1], at + 1, y - 2, 1, 12)
    c:box(RED[3], at + 2, y + 3, 3, 8)
  end
end

-- It stands on the slope towards us, which its shadow darkens.
local function chimney(c)
  for line = 0, 3 do c:box(THATCH[6], 58 + line, 28 + line, 9 - line, 1) end
  SolidParts.block(c, STONES, { x = 57, y = 3, w = 6, h = 21, top = 5, side = 4 })
  c:box(SOOT, 59, 5, 6, 2)
  for line = 12, 22, 5 do c:box(STONES[4], 58, line, 8, 1) end
end

function ThatchHouses.kiln()
  return Picture.draw(WIDE, 80, function(c)
    SolidParts.wall(c, SKINS, KILN_WALL)
    solidFront(c)
    SolidParts.hipped(c, THATCH, KILN)
    crest(c)
    chimney(c)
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
