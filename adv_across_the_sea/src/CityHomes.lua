-- Where people live and sell in Goldenrod City, as src/CityThings.lua has it:
-- timber houses under a roof of grey sheets, dark flats with a pale rooftop,
-- a tent, two small shops, and the ways into the UNDERGROUND.  And what stands in its streets.
local folder = (...):gsub("[^.]+$", "")
local OldParts = require(folder .. "OldParts")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local RoofSkins = require(folder .. "RoofSkins")
local SolidParts = require(folder .. "SolidParts")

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

-- A roof of metal sheets that falls to its four sides, its ridge at the line
-- `ridge` and its edge at `eave`.
local SHEETS = { { 247, 247, 255 }, { 222, 222, 231 }, { 189, 189, 206 }, { 148, 148, 173 }, { 107, 107, 140 } }

local function metalRoof(c, ridge, eave)
  SolidParts.hipped(c, SHEETS, { x = 0, w = 63, ridge = ridge + 2, eave = eave, side = 10, rise = 6, top = 13, bend = 1,
    thick = 5, base = 2, skin = RoofSkins.sheets })
  c:box(SHEETS[4], 14, ridge + 5, 35, 1)
  c:box(INK, 11, ridge, 41, 5)
  c:box(SHEETS[1], 12, ridge + 1, 39, 1)
  c:box(SHEETS[3], 12, ridge + 2, 39, 2)
end

local TIMBERS = SolidParts.skins({ WOOD[1], WOOD[3], WOOD[2], WOOD[4] }, WOOD[4])

-- A beam all around a house, that stands out of its walls: `w` wide with both
-- its sides, which are `side` wide and go up `rise`.
local function belt(c, x, y, w, side, rise)
  for column = 0, w - 1 do
    local edge = math.min(column, w - 1 - column)
    local lift = math.floor(rise * math.max(0, 1 - edge / side) + 0.5)
    local tone = column < side and 1 or column < w - side and 2 or 4
    c:box(INK, x + column, y - lift, 1, 5)
    c:box(WOOD[tone], x + column, y - lift + 1, 1, 2)
    c:box(WOOD[math.min(4, tone + 1)], x + column, y - lift + 3, 1, 1)
  end
  c:box(INK, x, y - rise, 1, 5)
  c:box(INK, x + w - 1, y - rise, 1, 5)
end

-- A window on its sill, which stands out of the wall.
local function sillPane(c, x, y)
  pane(c, x, y, 16, 10)
  c:box(INK, x - 1, y + 9, 18, 3)
  c:box(WOOD[1], x, y + 10, 16, 1)
end

-- Boards between beams, one storey over another.
local function house(doorAt)
  return function()
    return Picture.draw(64, 80, function(c)
      SolidParts.wall(c, TIMBERS, { x = 3, w = 57, top = 33, foot = 78, side = 6, rise = 4, skirt = 4, shadow = 10 })
      for _, x in ipairs({ 8, 51 }) do SolidParts.post(c, { WOOD[1], WOOD[2], WOOD[4] }, x, 36, 4, 43) end
      sillPane(c, 13, 44)
      sillPane(c, 34, 44)
      belt(c, 2, 57, 59, 7, 4)
      if not doorAt then sillPane(c, 13, 65) end
      sillPane(c, 34, 65)
      if doorAt then OldParts.door(c, OAK, doorAt, 62, 17) end
      metalRoof(c, 2, 41)
    end)
  end
end

CityHomes.house = house()
CityHomes.home = house(16) -- its door is on the second cell

-- A rooftop with a wall around it: that wall is seen from above, its inside
-- face at the back in the shade, and its outside one, `thick`, towards us.
local TOP = { w = 79, y = 4, h = 32, thick = 7, cut = 4 }

local function rooftop(c)
  for column = 0, TOP.w - 1 do
    local edge = math.min(column, TOP.w - 1 - column)
    local cut = math.max(0, TOP.cut - edge)
    local tones = column < TOP.cut and 1 or column < TOP.w - TOP.cut and 2 or 3
    c:box(INK, column, TOP.y + cut, 1, TOP.h - cut * 2 + TOP.thick)
    if edge > 0 then
      c:box(TEAL[1], column, TOP.y + cut + 1, 1, TOP.h - cut * 2 - 1)
      c:box(TEAL[tones], column, TOP.y + TOP.h - cut, 1, TOP.thick - 3)
      c:box(TEAL[4], column, TOP.y + TOP.h - cut + TOP.thick - 3, 1, 2)
    end
  end
  c:box(INK, 4, TOP.y + 4, TOP.w - 8, TOP.h - 8)
  c:box(CREAM[2], 5, TOP.y + 5, TOP.w - 10, TOP.h - 10)
  for line = 5, TOP.h - 8, 6 do c:box(CREAM[3], 5, TOP.y + line + 5, TOP.w - 10, 1) end
  for column = 14, TOP.w - 8, 10 do c:box(CREAM[3], column, TOP.y + 5, 1, TOP.h - 10) end
  c:box(TEAL[3], 5, TOP.y + 5, TOP.w - 10, 4)
  c:box(CREAM[4], 5, TOP.y + 9, 3, TOP.h - 14)
  c:box(CREAM[4], 5, TOP.y + 9, TOP.w - 10, 2)
end

-- The hut of the stairs and a water tank, up there.
local function onRooftop(c)
  local TANK = { SHEET[1], SHEET[2], SHEET[4] }
  c:box(CREAM[4], 66, 16, 5, 13)
  SolidParts.block(c, TANK, { x = 47, y = 5, w = 14, h = 15, top = 8, side = 5 })
  c:box(INK, 51, 17, 7, 10)
  c:box(SLATE[4], 52, 18, 5, 9)
  c:box(CREAM[4], 27, 20, 4, 8)
  SolidParts.block(c, { TEAL[1], TEAL[2], TEAL[3] }, { x = 15, y = 13, w = 8, h = 9, top = 6, side = 4 })
end

-- A balcony, which throws its shadow on the wall.
local function balcony(c, x, y, w)
  c:box(SLATE[3], x + 1, y + 6, w, 3)
  c:box(INK, x, y, w, 6)
  c:box(SHEET[1], x + 1, y + 1, w - 2, 1)
  c:box(SLATE[1], x + 1, y + 2, w - 2, 3)
  for column = x + 3, x + w - 3, 3 do c:box(SLATE[2], column, y + 2, 1, 3) end
end

local FLAT_SKINS = SolidParts.skins({ SLATE[2], SLATE[3], SLATE[2], SLATE[3] }, SLATE[4])
FLAT_SKINS.lines = nil

-- Four storeys of flats under a rooftop with its water tank.
function CityHomes.flats()
  return Picture.draw(80, 96, function(c)
    SolidParts.wall(c, FLAT_SKINS, { x = 2, w = 75, top = 38, foot = 94, side = 7, rise = 4, skirt = 7, shadow = 9 })
    for line = 47, 77, 15 do
      for _, x in ipairs({ 11, 31, 51 }) do
        if line < 77 or x ~= 31 then
          pane(c, x, line, 17, 9)
          balcony(c, x - 1, line + 6, 19)
        end
      end
    end
    OldParts.doubleDoor(c, OAK, 32, 77, 17)
    SolidParts.hood(c, TEAL, { x = 29, y = 71, w = 22, h = 6 }, SLATE[3])
    rooftop(c)
    onRooftop(c)
  end)
end

-- Cloth in stripes over a shop, its edge cut in rounds.
local function awning(c, tones, x, y, w, h)
  c:box(CREAM[4], x + 3, y + h + 1, w - 6, 4)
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

local SHOP_SKINS = SolidParts.skins({ CREAM[1], CREAM[3], CREAM[1], CREAM[4] }, CREAM[4])
SHOP_SKINS.lines = nil
local SHOP_WALL = { x = 3, w = 57, top = 30, foot = 78, side = 6, rise = 4, skirt = 5, shadow = 12 }

-- A shop with one big window, its door on the second cell.  `tones`: its
-- cloth, `goods(c)` what it shows, `sign(c)` what hangs over it.
local function shop(tones, goods, sign)
  return function()
    return Picture.draw(64, 80, function(c)
      SolidParts.wall(c, SHOP_SKINS, SHOP_WALL)
      metalRoof(c, 3, 37)
      pane(c, 35, 58, 19, 14)
      awning(c, tones, 2, 40, 59, 13)
      c:box(INK, 15, 58, 18, 20)
      c:box(GLASS[2], 17, 60, 6, 17)
      c:box(GLASS[2], 25, 60, 6, 17)
      c:box(GLASS[1], 17, 60, 2, 14)
      c:box(GLASS[1], 25, 60, 2, 14)
      c:light("light", 17, 60, 14, 17)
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
  board(c, 22, 20, 19)
  for _, at in ipairs({ { 30, 22 }, { 26, 25 }, { 34, 25 }, { 28, 29 }, { 32, 29 } }) do
    c:box(PINK[2], at[1], at[2], 3, 3)
    c:box(PINK[1], at[1], at[2], 2, 1)
  end
  c:box(GOLD[2], 30, 26, 3, 2)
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

CityHomes.bikeShop = shop(TEAL, function(c) bicycle(c, 38, 58) end, function(c)
  board(c, 20, 20, 23)
  bicycle(c, 23, 22)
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
    SolidParts.wall(c, SolidParts.skins({ SHEET[2], SHEET[4], SHEET[2], SHEET[4] }, SHEET[4]), SHOP_WALL)
    metalRoof(c, 3, 37)
    wayDown(c, 13, 58, 22, 20)
    c:box(INK, 7, 39, 49, 16)
    c:box(SLATE[3], 8, 40, 47, 14)
    c:box(SLATE[1], 8, 40, 47, 1)
    for step = 0, 3 do c:box(WHITE, 12 + step * 4, 43 + step * 2, 4, 9 - step * 2) end
    for line = 0, 2 do c:box(GOLD[1], 41 + line, 48 + line, 7 - line * 2, 1) end
    c:box(GOLD[1], 43, 43, 3, 5)
    pane(c, 39, 61, 14, 10)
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

local TENT_SKINS = SolidParts.skins({ PURPLE[2], PURPLE[3], PURPLE[2], PURPLE[4] }, PURPLE[4])
TENT_SKINS.lines = nil

-- The tent of the man of the names, its way in on the second cell.
function CityHomes.tent()
  return Picture.draw(64, 80, function(c)
    SolidParts.wall(c, TENT_SKINS, { x = 3, w = 57, top = 56, foot = 78, side = 7, rise = 4, skirt = 4, shadow = 6 })
    for column = 11, 51, 8 do
      c:box(PURPLE[4], column, 60, 1, 14)
      c:box(PURPLE[1], column + 1, 60, 2, 14)
    end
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
