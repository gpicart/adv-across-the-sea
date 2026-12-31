-- Where people live and sell in Goldenrod City, as src/CityThings.lua has it:
-- timber houses under a roof of sheets or tiles, two small shops, and the ways
-- into the UNDERGROUND.  And what stands in its streets.
local folder = (...):gsub("[^.]+$", "")
local CityParts = require(folder .. "CityParts")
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
local GOLD, RED, OAK, STONE = OldParts.GOLD, OldParts.RED, OldParts.OAK, OldParts.STONE
local PINK = { { 255, 189, 206 }, { 239, 115, 156 } }
local LEAF = { { 140, 214, 107 }, { 82, 165, 82 } }

-- Sheets of metal side by side, over a roof whose two sides fall.
local SHEETS = { WHITE, SHEET[1], SHEET[2], SHEET[3], SHEET[4], { 107, 107, 140 } }
local BLUES = { { 206, 239, 255 }, { 156, 181, 214 }, { 140, 206, 247 }, { 90, 165, 230 }, { 58, 115, 189 }, INK }
local TILES = DeepRoof.tones({ { 239, 173, 140 }, { 214, 123, 99 }, { 189, 99, 82 }, { 148, 66, 66 }, { 115, 49, 66 } })
local METAL = { x = 0, y = 1, w = 64, flat = 36, high = 8, deep = 37, thick = 5, base = 3, skin = RoofSkins.sheets }
local SLATES = { x = 0, y = 1, w = 64, flat = 36, high = 8, deep = 37, thick = 5, base = 3, skin = RoofSkins.slates }

-- `shade`: what it darkens of the wall, two tones.
local function sheets(c, shade, tones)
  DeepRoof.shade(c, shade, METAL, 4, 58, 3)
  DeepRoof.draw(c, tones or SHEETS, tones == TILES and SLATES or METAL)
end

-- Timber between posts, two storeys, each window with boards at its side.
local function timber(c, wall)
  CityParts.wall(c, wall)
  CityParts.belt(c, wall, 57)
  for _, x in ipairs({ 28, 32 }) do c:box(WOOD[4], x, 39, 1, 18) end
  c:box(WOOD[1], 29, 39, 3, 18)
end

-- `look`: { roof, wall, foot, door }, the tones of each.
local function house(look, doorAt)
  local wall = { x = 3, y = 37, w = 57, h = 41, tones = look.wall, pattern = CityParts.PATTERNS.boards,
    foot = look.foot }
  return function()
    return Picture.draw(64, 80, function(c)
      timber(c, wall)
      sheets(c, { GRAY, look.wall[4] }, look.roof)
      for _, x in ipairs({ 12, 37 }) do CityParts.window(c, x, 43, 13, 10) end
      CityParts.window(c, 37, 61, 13, 8)
      if doorAt then
        CityParts.porch(c, look.foot, doorAt, 61, 16, 77)
        CityParts.woodDoor(c, look.door, doorAt, 61, 16)
      else
        CityParts.window(c, 12, 61, 13, 8)
      end
    end)
  end
end

local GRAYS = { roof = SHEETS, wall = WOOD, foot = SLATE, door = OAK }
CityHomes.house = house(GRAYS)
CityHomes.home = house(GRAYS, 16) -- its door is on the second cell
CityHomes.tileHouse = house({ roof = TILES, wall = CREAM, foot = SLATE, door = OAK })
CityHomes.billsHome = house({ roof = BLUES, wall = CREAM, foot = SLATE, door = RED }, 16)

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

local FRONT = { x = 3, y = 37, w = 57, h = 41, tones = CREAM, pattern = CityParts.PATTERNS.dots, foot = SLATE }

-- A shop with one big window, its door on the second cell.  `tones`: its
-- cloth, `goods(c)` what it shows, `sign(c)` what hangs over it.
local function shop(tones, goods, sign)
  return function()
    return Picture.draw(64, 80, function(c)
      CityParts.wall(c, FRONT)
      sheets(c, { GRAY, CREAM[4] })
      CityParts.window(c, 35, 58, 21, 14)
      awning(c, tones, 4, 45, 55, 9)
      CityParts.glassDoor(c, 16, 59, 18)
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

local HUT = { x = 3, y = 37, w = 57, h = 41, tones = SHEET, pattern = CityParts.PATTERNS.sheets, foot = SLATE }

-- One of the two ways into the UNDERGROUND: a hut of steel, on the second
-- cell the stairs, and over them a board that says where they go.
function CityHomes.underground()
  return Picture.draw(64, 80, function(c)
    CityParts.wall(c, HUT)
    sheets(c, { GRAY, SHEET[4] })
    CityParts.porch(c, SHEET, 13, 58, 22, 77)
    wayDown(c, 13, 58, 22, 20)
    c:box(INK, 13, 41, 38, 15)
    c:box(SLATE[3], 14, 42, 36, 13)
    c:box(SLATE[1], 14, 42, 36, 1)
    for step = 0, 3 do c:box(WHITE, 17 + step * 4, 45 + step * 2, 4, 8 - step * 2) end
    for line = 0, 2 do c:box(GOLD[1], 39 + line, 50 + line, 7 - line * 2, 1) end
    c:box(GOLD[1], 41, 45, 3, 5)
    CityParts.window(c, 41, 59, 13, 10)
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
