-- Where people live and sell in Goldenrod City, as src/CityThings.lua has it:
-- timber houses under a roof of grey sheets, dark flats with a pale rooftop,
-- a tent, two small shops, and the ways into the UNDERGROUND.  And what stands in its streets.
local folder = (...):gsub("[^.]+$", "")
local DeepRoof = require(folder .. "DeepRoof")
local OldParts = require(folder .. "OldParts")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local RoofSkins = require(folder .. "RoofSkins")

local CityHomes = {}

local INK, GRAY, WHITE = Parts.INK, Parts.GRAY, Parts.WHITE
local SHEET = { { 239, 239, 247 }, { 206, 206, 222 }, { 173, 173, 198 }, { 132, 132, 165 } }
local WOOD = { { 222, 173, 123 }, { 189, 132, 90 }, { 148, 99, 74 }, { 107, 66, 58 } }
local SLATE = { { 148, 156, 189 }, { 115, 123, 165 }, { 90, 99, 140 }, { 66, 74, 115 } }
local CREAM = { { 255, 247, 206 }, { 247, 222, 156 }, { 222, 189, 115 }, { 173, 140, 82 } }
local TEAL = { { 156, 231, 222 }, { 82, 189, 189 }, { 49, 140, 156 }, { 41, 99, 123 } }
local PURPLE = { { 222, 165, 239 }, { 181, 107, 214 }, { 140, 74, 181 }, { 99, 49, 132 } }
local GLASS = { { 206, 239, 255 }, { 140, 206, 247 }, { 90, 165, 230 } }
local GOLD, RED, OAK, STONE = OldParts.GOLD, OldParts.RED, OldParts.OAK, OldParts.STONE
local PINK = { { 255, 189, 206 }, { 239, 115, 156 } }
local LEAF = { { 140, 214, 107 }, { 82, 165, 82 } }

local function pane(c, x, y, w, h)
  c:box(INK, x, y, w, h)
  c:box(GLASS[2], x + 1, y + 1, w - 2, h - 2)
  c:box(GLASS[3], x + 1, y + 1, w - 2, 1)
  c:box(GLASS[1], x + 2, y + 2, 2, h - 4)
  c:box(INK, x + math.floor(w / 2), y, 1, h)
  c:light("light", x + 1, y + 1, w - 2, h - 2)
end

local function shadow(c, x, y, w, h)
  c:box(GRAY, x + w, y + 5, 2, h - 4)
  c:box(GRAY, x + 2, y + h, w - 1, 1)
end

-- Sheets of metal side by side, over a roof whose two sides fall.
local SHEETS = { WHITE, SHEET[1], SHEET[2], SHEET[3], SHEET[4], { 107, 107, 140 } }
local METAL = { x = 0, y = 1, w = 64, flat = 36, high = 8, deep = 37, thick = 5, base = 3, skin = RoofSkins.sheets }

-- `shade`: what it darkens of the wall, two tones.
local function sheets(c, shade)
  DeepRoof.shade(c, shade, METAL, 4, 58, 3)
  DeepRoof.draw(c, SHEETS, METAL)
end

-- Boards between beams, one storey over another.
local function timber(c, x, y, w, h)
  c:box(INK, x, y, w, h)
  c:box(WOOD[1], x + 1, y, w - 2, h - 1)
  c:box(WOOD[3], x + 1, y, w - 2, 3)
  for line = y + 6, y + h - 3, 4 do c:box(WOOD[2], x + 1, line, w - 2, 1) end
  local middle = y + math.floor(h / 2)
  c:box(INK, x + 1, middle - 1, w - 2, 5)
  c:box(WOOD[3], x + 1, middle, w - 2, 3)
  c:box(WOOD[2], x + 1, middle, w - 2, 1)
  for _, post in ipairs({ 0, math.floor(w / 2) - 2, w - 5 }) do
    c:box(INK, x + post, y, 5, h)
    c:box(WOOD[3], x + post + 1, y, 3, h - 1)
    c:box(WOOD[2], x + post + 1, y, 1, h - 1)
  end
  c:box(WOOD[4], x + 1, y + h - 3, w - 2, 2)
  shadow(c, x, y, w, h)
end

local function house(doorAt)
  return function()
    return Picture.draw(64, 80, function(c)
      timber(c, 3, 37, 57, 41)
      sheets(c, { WOOD[3], WOOD[4] })
      for _, x in ipairs({ 11, 36 }) do pane(c, x, 44, 16, 10) end
      if not doorAt then pane(c, 11, 64, 16, 10) end
      pane(c, 36, 64, 16, 10)
      if doorAt then OldParts.door(c, OAK, doorAt, 60, 18) end
    end)
  end
end

CityHomes.house = house()
CityHomes.home = house(16) -- its door is on the second cell

-- The rooftop, seen from above: a wall around it, tiles, and the water tank,
-- which throws its shadow on them.
local function flatRoof(c, w)
  c:box(INK, 0, 1, w, 47)
  c:box(TEAL[2], 1, 2, w - 2, 45)
  c:box(TEAL[1], 1, 2, w - 2, 2)
  c:box(TEAL[1], 1, 2, 2, 38)
  c:box(TEAL[1], 1, 39, w - 2, 1)
  c:box(TEAL[3], 1, 41, w - 2, 4)
  c:box(TEAL[4], 1, 45, w - 2, 2)
  c:box(INK, 5, 6, w - 10, 33)
  c:box(CREAM[2], 6, 7, w - 12, 31)
  for line = 14, 34, 6 do c:box(CREAM[3], 6, line, w - 12, 1) end
  for column = 14, w - 12, 9 do c:box(CREAM[3], column, 7, 1, 31) end
  c:box(CREAM[4], 6, 7, w - 12, 3)
  c:box(CREAM[4], w - 9, 7, 3, 31)
  c:box(CREAM[4], w - 26, 27, 17, 3)
  c:box(INK, w - 28, 10, 17, 18)
  c:box(SHEET[1], w - 27, 11, 15, 9)
  c:box(SHEET[2], w - 25, 13, 11, 5)
  c:box(SHEET[4], w - 27, 20, 15, 7)
  for column = w - 25, w - 14, 3 do c:box(INK, column, 21, 1, 5) end
end

-- Four storeys of flats under a rooftop with its water tank.
function CityHomes.flats()
  return Picture.draw(80, 96, function(c)
    c:box(INK, 2, 34, 74, 60)
    c:box(SLATE[2], 3, 34, 72, 59)
    c:box(SLATE[1], 3, 34, 3, 59)
    c:box(SLATE[3], 68, 34, 7, 59)
    c:box(SLATE[4], 3, 48, 72, 3)
    for line = 52, 76, 12 do
      for _, x in ipairs({ 9, 29, 49 }) do
        if line < 76 or x ~= 29 then pane(c, x, line, 17, 8) end
      end
      c:box(SLATE[4], 7, line + 9, 62, 1)
    end
    c:box(SLATE[4], 3, 88, 72, 5)
    OldParts.doubleDoor(c, OAK, 32, 76, 18)
    shadow(c, 2, 34, 74, 60)
    flatRoof(c, 79)
  end)
end

-- Cloth in stripes over a shop, its edge cut in rounds.
local function awning(c, tones, x, y, w, h)
  for column = 0, w - 1 do
    local stripe = math.floor(column / 6) % 2
    local round = column % 6
    local long = h + ((round == 0 or round == 5) and 0 or 2)
    c:box(INK, x + column, y, 1, long + 1)
    c:box(stripe == 0 and WHITE or tones[2], x + column, y + 1, 1, long - 1)
    c:box(stripe == 0 and SHEET[2] or tones[3], x + column, y + h - 3, 1, long - h + 2)
  end
  c:box(INK, x, y, 1, h + 1)
  c:box(INK, x + w - 1, y, 1, h + 1)
end

local function flowers(c, x, y, count)
  for i = 0, count - 1 do
    local at = x + i * 6
    c:box(INK, at, y + 5, 6, 6)
    c:box(OAK[2], at + 1, y + 6, 4, 4)
    c:box(LEAF[2], at, y + 2, 6, 4)
    c:box(LEAF[1], at + 1, y + 3, 2, 1)
    c:box(({ RED[2], GOLD[1], PURPLE[1] })[i % 3 + 1], at + 1, y, 3, 3)
    c:box(WHITE, at + 2, y + 1, 1, 1)
  end
end

-- A shop with one big window, its door on the second cell.  `tones`: its
-- cloth, `goods(c)` what it shows, `sign(c)` what hangs over it.
local function shop(tones, goods, sign)
  return function()
    return Picture.draw(64, 80, function(c)
      c:box(INK, 3, 32, 57, 46)
      c:box(CREAM[1], 4, 32, 55, 45)
      c:box(CREAM[3], 54, 32, 5, 45)
      c:box(CREAM[4], 4, 73, 55, 4)
      sheets(c, { CREAM[3], CREAM[4] })
      pane(c, 35, 59, 22, 12)
      awning(c, tones, 2, 45, 59, 11)
      c:box(INK, 15, 58, 18, 20)
      c:box(GLASS[2], 17, 60, 6, 17)
      c:box(GLASS[2], 25, 60, 6, 17)
      c:box(GLASS[1], 17, 60, 2, 14)
      c:box(GLASS[1], 25, 60, 2, 14)
      c:light("light", 17, 60, 14, 17)
      shadow(c, 3, 32, 57, 46)
      goods(c)
      sign(c)
    end)
  end
end

local function board(c, x, y, w)
  c:box(INK, x, y, w, 15)
  c:box(WHITE, x + 1, y + 1, w - 2, 12)
  c:box(SHEET[2], x + 1, y + 11, w - 2, 2)
end

local function bloom(c)
  board(c, 22, 21, 19)
  for _, at in ipairs({ { 30, 23 }, { 26, 26 }, { 34, 26 }, { 28, 30 }, { 32, 30 } }) do
    c:box(PINK[2], at[1], at[2], 3, 3)
    c:box(PINK[1], at[1], at[2], 2, 1)
  end
  c:box(GOLD[2], 30, 27, 3, 2)
end

local function wheel(c, x, y)
  c:box(INK, x + 1, y, 4, 6)
  c:box(INK, x, y + 1, 6, 4)
  c:box(WHITE, x + 2, y + 2, 2, 2)
end

local function bicycle(c, x, y)
  wheel(c, x, y + 4)
  wheel(c, x + 11, y + 4)
  c:box(RED[3], x + 3, y + 5, 7, 1)
  c:box(RED[3], x + 5, y + 2, 7, 1)
  c:box(RED[3], x + 7, y + 3, 1, 3)
  c:box(RED[3], x + 12, y, 1, 6)
  c:box(INK, x + 11, y, 4, 1)
  c:box(INK, x + 4, y + 1, 4, 1)
end

CityHomes.flowerShop = shop(RED, function(c)
  flowers(c, 35, 67, 4)
  flowers(c, 4, 67, 2)
end, bloom)

CityHomes.bikeShop = shop(TEAL, function(c) bicycle(c, 38, 60) end, function(c)
  board(c, 20, 21, 23)
  bicycle(c, 23, 23)
end)

-- The steps that go down into the dark.
local function wayDown(c, x, y, w, h)
  c:box(INK, x, y, w, h)
  for step = 0, 4 do
    local tone = STONE[1]
    if step < 2 then tone = SLATE[4] elseif step < 4 then tone = SLATE[1] end
    c:box(tone, x + 5 - step, y + 4 + step * 3, w - 10 + step * 2, 2)
  end
  c:box(GOLD[2], x + 1, y + 1, 1, h - 2)
  c:box(GOLD[2], x + w - 2, y + 1, 1, h - 2)
end

-- One of the two ways into the UNDERGROUND: a hut of steel, on the second
-- cell the stairs, and over them a board that says where they go.
function CityHomes.underground()
  return Picture.draw(64, 80, function(c)
    c:box(INK, 3, 32, 57, 46)
    c:box(SHEET[2], 4, 32, 55, 45)
    for column = 8, 56, 8 do c:box(SHEET[3], column, 32, 1, 41) end
    c:box(SHEET[1], 4, 32, 2, 45)
    c:box(SHEET[4], 4, 73, 55, 4)
    sheets(c, { SHEET[4], SLATE[3] })
    wayDown(c, 13, 58, 22, 20)
    c:box(INK, 13, 41, 38, 15)
    c:box(SLATE[3], 14, 42, 36, 13)
    c:box(SLATE[1], 14, 42, 36, 1)
    for step = 0, 3 do c:box(WHITE, 17 + step * 4, 45 + step * 2, 4, 8 - step * 2) end
    for line = 0, 2 do c:box(GOLD[1], 39 + line, 50 + line, 7 - line * 2, 1) end
    c:box(GOLD[1], 41, 45, 3, 5)
    pane(c, 40, 60, 14, 10)
    shadow(c, 3, 32, 57, 46)
  end)
end

-- How wide half of the tent is, by the line under its top.
local function spread(line) return 4 + math.floor(27 * (line / 40) ^ 1.7 + 0.5) end

local function cloth(c, top)
  for line = 0, 40 do
    local half = spread(line)
    for column = -half, half do
      local along = math.floor((column / half + 1) * 4.5)
      local tone = along % 2 == 0 and PURPLE[column < half * 0.5 and 2 or 3] or GOLD[column < half * 0.5 and 1 or 2]
      if math.abs(column) == half then tone = INK end
      c:dot(tone, 31 + column, top + line)
    end
  end
end

-- The tent of the man of the names, its way in on the second cell.
function CityHomes.tent()
  return Picture.draw(64, 80, function(c)
    c:box(INK, 4, 52, 55, 26)
    for column = 0, 52 do
      local fold = column % 8
      c:box(PURPLE[fold == 0 and 4 or fold < 3 and 1 or 2], 5 + column, 52, 1, 25)
    end
    c:box(PURPLE[4], 5, 73, 53, 4)
    cloth(c, 12)
    for column = 0, 62 do
      local long = 4 + (column % 8 < 4 and column % 8 or 7 - column % 8)
      c:box(INK, column, 51, 1, long + 2)
      c:box(GOLD[column % 8 < 4 and 1 or 2], column, 52, 1, long)
    end
    c:box(INK, 27, 4, 9, 10)
    c:box(GOLD[2], 28, 5, 7, 8)
    c:box(GOLD[1], 29, 6, 3, 4)
    c:box(INK, 14, 58, 20, 20)
    c:box({ 66, 41, 99 }, 15, 58, 18, 19)
    c:box(PURPLE[3], 15, 58, 4, 14)
    c:box(PURPLE[3], 29, 58, 4, 14)
    c:box(GOLD[2], 15, 70, 4, 2)
    c:box(GOLD[2], 29, 70, 4, 2)
    shadow(c, 4, 52, 55, 26)
  end)
end

-- A street lamp.
function CityHomes.lamp()
  return Picture.draw(16, 32, function(c)
    c:box(GRAY, 6, 29, 9, 2)
    c:box(INK, 6, 12, 4, 18)
    c:box(TEAL[3], 7, 12, 2, 17)
    c:box(TEAL[1], 7, 12, 1, 17)
    c:box(INK, 4, 27, 8, 4)
    c:box(TEAL[3], 5, 28, 6, 2)
    c:box(INK, 3, 2, 10, 11)
    c:box(CREAM[1], 4, 4, 8, 7)
    c:box(WHITE, 5, 5, 3, 3)
    c:light("lamps", 4, 4, 8, 7)
    c:box(TEAL[4], 4, 3, 8, 1)
    c:box(TEAL[4], 4, 11, 8, 1)
  end)
end

local ARCH = { w = 64, rise = 14 }

-- The white arch over the street that leaves the city to the south.
function CityHomes.arch()
  return Picture.draw(ARCH.w, 48, function(c)
    for _, x in ipairs({ 2, ARCH.w - 14 }) do
      c:box(INK, x, 14, 12, 33)
      c:box(STONE[1], x + 1, 14, 10, 32)
      c:box(WHITE, x + 1, 14, 4, 32)
      c:box(STONE[2], x + 1, 42, 10, 4)
    end
    for column = 0, ARCH.w - 1 do
      local away = math.abs(column - 31.5) / 32
      local top = 1 + math.floor(ARCH.rise * away ^ 2 + 0.5)
      c:box(INK, column, top, 1, 14)
      c:box(WHITE, column, top + 1, 1, 4)
      c:box(STONE[1], column, top + 5, 1, 5)
      c:box(GOLD[2], column, top + 10, 1, 2)
    end
    c:box(INK, 0, 15, 1, 13)
    c:box(INK, ARCH.w - 1, 15, 1, 13)
  end)
end

return CityHomes
