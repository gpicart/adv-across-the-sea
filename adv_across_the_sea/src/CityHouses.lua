-- The two buildings only Goldenrod City has: the RADIO TOWER and the station
-- of the MAGNET TRAIN.  Their shapes follow HeartGold and SoulSilver, and they
-- are drawn anew in the flat colours of the city around them.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local CityHouses = {}

local INK, GRAY, WHITE = Parts.INK, Parts.GRAY, Parts.WHITE
local STONE = { { 247, 247, 255 }, { 222, 222, 239 }, { 189, 189, 214 }, { 148, 148, 181 } }
local GLASS = { { 206, 239, 255 }, { 140, 206, 247 }, { 90, 165, 230 }, { 58, 115, 189 } }
local RED = { { 255, 165, 132 }, { 231, 90, 74 }, { 181, 49, 58 } }
local SLEEPER = { { 156, 107, 82 }, { 107, 74, 66 } }
local STEEL = { { 206, 222, 239 }, { 156, 181, 214 }, { 115, 140, 181 }, { 82, 99, 148 }, { 58, 74, 115 } }

-- Lit on the left, in the shade on the right: which tone a column of a wall has.
local function lit(column, w)
  if column < 3 then return 1 elseif column < w - 10 then return 2 end
  return column < w - 4 and 3 or 4
end

local function block(c, tones, x, y, w, h)
  c:box(INK, x, y, w, h)
  for column = 1, w - 2 do c:box(tones[lit(column, w)], x + column, y + 1, 1, h - 2) end
end

-- A line of glass across a wall, with a post every `every` pixels.
local function band(c, x, y, w, h, every)
  c:box(INK, x, y, w, h)
  for line = 1, h - 2 do
    c:box(GLASS[line <= 1 and 4 or line < h - 3 and 3 or 2], x + 1, y + line, w - 2, 1)
  end
  for column = every, w - 2, every do c:box(INK, x + column, y, 1, h) end
  for column = 2, w - 4, every do c:box(GLASS[1], x + column, y + h - 4, 2, 2) end
  c:box(STONE[1], x, y + h, w, 1)
  c:light("wall", x + 1, y + 1, w - 2, h - 2)
end

-- Two sheets of glass that slide, under a small roof.
local function entrance(c, x, y, h)
  c:box(INK, x - 1, y, 18, h)
  c:box(GLASS[2], x + 1, y + 2, 6, h - 3)
  c:box(GLASS[2], x + 9, y + 2, 6, h - 3)
  c:box(GLASS[1], x + 1, y + 2, 2, h - 6)
  c:box(GLASS[1], x + 9, y + 2, 2, h - 6)
  c:box(GLASS[3], x + 1, y + h - 4, 6, 3)
  c:box(GLASS[3], x + 9, y + h - 4, 6, 3)
  c:light("light", x + 1, y + 2, 14, h - 3)
  c:door("glass", x + 1, y + 2, 14, h - 3)
end

local function canopy(c, tones, x, y, w)
  c:box(INK, x, y, w, 8)
  c:box(tones[1], x + 1, y + 1, w - 2, 2)
  c:box(tones[2], x + 1, y + 3, w - 2, 2)
  c:box(tones[3], x + 1, y + 5, w - 2, 2)
end

local ROOF = { w = 144, high = 14, deep = 58 }

-- How far down the roof's edge is: it is round, seen from the front.
local function arch(column)
  local away = math.abs(column - (ROOF.w - 1) / 2) / (ROOF.w / 2)
  return math.floor(ROOF.high * away ^ 2.6 + 0.5)
end

local function roofTone(column, line)
  if line == 0 or line == ROOF.deep - 1 or column == 0 or column == ROOF.w - 1 then return INK end
  if line < 3 then return STEEL[1] elseif line >= ROOF.deep - 4 then return STEEL[4] end
  if column % 12 == 0 then return STEEL[4] elseif column % 12 == 1 then return STEEL[1] end
  if line > 14 and line < 42 and column > 36 and column < 107 then
    return (line == 15 or line == 28) and STEEL[5] or GLASS[(column + line) % 24 < 5 and 1 or line < 22 and 3 or 2]
  end
  return STEEL[column < 24 and 1 or column < 118 and 2 or 3]
end

local function roundRoof(c, y)
  for column = 0, ROOF.w - 1 do
    local top = y + arch(column)
    for line = 0, ROOF.deep - 1 do c:dot(roofTone(column, line), column, top + line) end
  end
  c:light("wall", 37, y + 16, 70, 26)
end

-- A train from the front, on its sign.
local function trainSign(c, x, y)
  c:box(INK, x, y, 26, 16)
  c:box(GLASS[4], x + 1, y + 1, 24, 14)
  c:box(WHITE, x + 7, y + 3, 12, 8)
  c:box(WHITE, x + 9, y + 2, 8, 1)
  c:box(GLASS[4], x + 9, y + 5, 8, 2)
  c:box(RED[2], x + 7, y + 8, 12, 1)
  c:box(WHITE, x + 5, y + 12, 16, 1)
end

local function frontWall(c, y, h)
  block(c, STONE, 5, y, 134, h)
  c:box(STONE[4], 6, y + 14, 132, 3)
  c:box(STEEL[4], 6, y + h - 6, 132, 5)
  c:box(RED[2], 6, y + h - 9, 132, 2)
  for _, x in ipairs({ 11, 91 }) do band(c, x, y + 17, 42, 15, 10) end
  for _, x in ipairs({ 6, 56, 83, 133 }) do
    c:box(STONE[1], x, y, 3, h - 1)
    c:box(STONE[4], x + 3, y, 1, h - 1)
  end
end

-- The station, its door on the fifth cell.
function CityHouses.station()
  return Picture.draw(144, 110, function(c)
    frontWall(c, 58, 50)
    roundRoof(c, 1)
    trainSign(c, 59, 56)
    canopy(c, STEEL, 56, 75, 32)
    entrance(c, 64, 83, 25)
    c:box(GRAY, 6, 108, 134, 1)
  end)
end

-- Two cells by two of the railway: its bed of stones, the sleepers and the
-- rails.  Where a street goes over it (`crossed`) the bed is boards.
local function track(c, crossed)
  c:box(crossed and STONE[2] or STONE[4], 0, 3, 32, 26)
  for column = 0, 31 do
    local at = (column * 7) % 5
    if not crossed then
      c:box(STONE[3], column, 3 + (column * 11) % 26, 1, 1)
      c:dot(STONE[2], column, 4 + (column * 17 + at) % 24)
    elseif column % 8 == 7 then
      c:box(STONE[3], column, 3, 1, 26)
    end
  end
  for x = 1, 25, 8 do
    if not crossed then
      c:box(SLEEPER[1], x, 5, 5, 22)
      c:box(SLEEPER[2], x + 4, 5, 1, 22)
      c:box(SLEEPER[2], x, 26, 5, 1)
    end
  end
  for _, y in ipairs({ 9, 20 }) do
    c:box(STEEL[5], 0, y + 3, 32, 1)
    c:box(STEEL[3], 0, y + 1, 32, 2)
    c:box(STEEL[1], 0, y, 32, 1)
  end
end

function CityHouses.track()
  return Picture.draw(32, 32, function(c) track(c, false) end)
end

function CityHouses.crossing()
  return Picture.draw(32, 32, function(c) track(c, true) end)
end

return CityHouses
