-- The fire of KURT's workshop (src/KurtsWorkshop.lua): a hearth of stone and
-- clay with its hood, the bellows, the anvil on its stump and the barrel where
-- what is hot is cooled.
local folder = (...):gsub("[^.]+$", "")
local Pixels = require(folder .. "Pixels")
local Tones = require(folder .. "KurtsTones")

local KurtsHearth = {}

local INK, STONE, PLASTER, STEEL, WOOD = Tones.INK, Tones.STONE, Tones.PLASTER, Tones.STEEL, Tones.WOOD
KurtsHearth.MOUTH = { x = 11, y = 22, w = 20, h = 17 } -- where the flames are seen
KurtsHearth.ANVIL = { x = 25, y = 53 } -- the middle of what is hot on it

local MOUTH = KurtsHearth.MOUTH

-- Blocks of stone in rows, those of one row over the joints of the last.
local function masonry(c, x, y, w, h)
  for line = 0, h - 1 do
    local row, dy = math.floor(line / 6), line % 6
    for column = 0, w - 1 do
      local dx = (column + row * 5) % 11
      local block = Pixels.chance(math.floor((column + row * 5) / 11), row, 21)
      local tone = (dy == 5 or dx == 10) and 4 or (dy == 0 or dx == 0) and 1 or block < 0.35 and 3 or 2
      c:dot(STONE[tone], x + column, y + line)
    end
  end
end

-- How far the mouth reaches to each side of its middle, by lines from its top.
local function halfAt(line, more)
  local round = MOUTH.w / 2 + more
  local down = line + more
  if down >= round then return round end
  return math.sqrt(math.max(0, round * round - (round - down) ^ 2))
end

local function mouth(c, hole)
  local middle = MOUTH.x + MOUTH.w / 2
  for line = -4, MOUTH.h - 1 do
    local far, near = math.floor(halfAt(line, 4)), line >= 0 and math.floor(halfAt(line, 0)) or 0
    for column = -far, far - 1 do
      local isIn = line >= 0 and column >= -near and column < near
      local isRim = not isIn and (column == -near - 1 or column == near or line == -1 and math.abs(column) < 5)
      local angle = math.floor(math.atan2(line - 6, column) * 4)
      local tone = isRim and INK or Tones.RED[angle % 2 == 0 and 2 or 3]
      c:dot(isIn and hole or tone, middle + column, MOUTH.y + line)
    end
  end
end

-- The hood, that narrows up to the beam.
local function hood(c)
  for y = 0, 14 do
    local half = 11 + math.floor(math.max(0, y - 4) * 1.15)
    local left, right = 21 - half, 21 + half
    for x = left, right do
      local share = (x - left) / (right - left)
      local tone = share < 0.12 and 1 or share < 0.62 and 2 or share < 0.86 and 3 or 4
      c:dot((x == left or x == right) and INK or PLASTER[tone], x, y)
    end
  end
  c:box(INK, 0, 14, 43, 4)
  c:box(WOOD[2], 0, 15, 42, 2)
  c:box(WOOD[1], 0, 15, 42, 1)
end

local function coal(c, x, y)
  for i, spot in ipairs({ { 0, 4 }, { 5, 4 }, { 10, 4 }, { 2, 1 }, { 7, 1 } }) do
    c:box(INK, x + spot[1], y + spot[2], 6, 5)
    c:box({ 82, 74, 99 }, x + spot[1] + 1, y + spot[2] + 1, 3, 2)
    if i % 2 == 1 then c:box({ 132, 123, 148 }, x + spot[1] + 1, y + spot[2] + 1, 2, 1) end
  end
end

-- `hole`: the colour by which the flames are seen.
function KurtsHearth.fire(c, hole)
  c:box(INK, 0, 17, 43, 30)
  masonry(c, 0, 18, 42, 24)
  hood(c)
  mouth(c, hole)
  c:box(INK, 0, 39, 44, 9)
  c:box(STONE[1], 0, 40, 43, 2)
  c:box(STONE[2], 0, 42, 43, 3)
  c:box(STONE[3], 0, 45, 43, 2)
  c:box(STONE[4], 14, 42, 1, 5)
  c:box(STONE[4], 29, 42, 1, 5)
  coal(c, 32, 36)
end

local ANVIL = {
  "..ooooooooooooooo...", "oooSSSSSSSSSSSSSSoo.", "osssssssssssssssssgo", ".ogssssssssssssgggo.",
  "..ooggssssssggooo...",
  "....oogssssgoo......", ".....ogsssggo.......", "....oosssssggoo.....", "....oggsssggggo.....",
  "....ooooooooooo.....",
}

-- The stump: its top with rings, and the bark below.
local function stumpAt(dx, dy)
  local isTop = (dx / 9.5) ^ 2 + ((dy + 4) / 4.5) ^ 2 <= 1
  local foot = math.sqrt(math.max(0, 81 - dx * dx)) / 2.2
  if not isTop and (dy <= -4 or dy > 1 + foot) then return nil end
  if math.abs(dx) == 9 or dy > foot then return INK end
  if isTop then return WOOD[(dx + dy) % 5 == 0 and 3 or 2] end
  return WOOD[dx < -4 and 3 or dx % 3 == 0 and 5 or 4]
end

function KurtsHearth.anvil(c)
  local x, y = 24, 76
  for dy = -9, 6 do
    for dx = -9, 9 do c:dot(stumpAt(dx, dy), x + dx, y + dy) end
  end
  c:stamp(ANVIL, { o = INK, S = STEEL[1], s = STEEL[2], g = STEEL[3] }, x - 10, y - 14)
  local hot = KurtsHearth.ANVIL
  c:box(INK, hot.x - 5, hot.y + 5, 9, 4)
  c:box(Tones.HOT[4], hot.x - 4, hot.y + 5, 7, 3)
  c:box(Tones.HOT[3], hot.x - 3, hot.y + 5, 5, 2)
  c:box(Tones.HOT[1], hot.x - 2, hot.y + 5, 2, 1)
end

-- A barrel with water, and the tongs in it.
function KurtsHearth.barrel(c, x, y)
  c:box(INK, x + 1, y + 3, 14, 17)
  c:box(INK, x, y + 6, 16, 11)
  for column = 1, 14 do
    local tone = column < 4 and 1 or column % 4 == 0 and 4 or column < 11 and 2 or 3
    c:box(WOOD[tone], x + column, y + 6, 1, 11)
    if column > 1 and column < 14 then c:box(WOOD[tone], x + column, y + 5, 1, 14) end
  end
  c:box(STEEL[3], x + 1, y + 9, 14, 1)
  c:box(STEEL[3], x + 1, y + 15, 14, 1)
  c:box(INK, x + 2, y + 1, 12, 5)
  c:box({ 66, 132, 198 }, x + 3, y + 2, 10, 3)
  c:box({ 156, 214, 247 }, x + 4, y + 2, 4, 1)
  for i = 0, 7 do
    c:box(INK, x + 9 + math.floor(i / 3), y + 2 - i, 3, 1)
    c:box(STEEL[2], x + 10 + math.floor(i / 3), y + 2 - i, 1, 1)
  end
end

return KurtsHearth
