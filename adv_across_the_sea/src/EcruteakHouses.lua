-- The buildings of Ecruteak City, drawn with the pieces of src/OldParts.lua:
-- red roofs, the DANCE THEATER, and its two towers of nine roofs, the one that
-- stands and what a fire left of the other.
local folder = (...):gsub("[^.]+$", "")
local OldParts = require(folder .. "OldParts")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local EcruteakHouses = {}

local INK, GRAY, WHITE = Parts.INK, Parts.GRAY, Parts.WHITE
local GOLD, RED, STONE, TIMBER = OldParts.GOLD, OldParts.RED, OldParts.STONE, OldParts.TIMBER
local wall, window, door, roofed = OldParts.wall, OldParts.window, OldParts.doubleDoor, OldParts.roofed
local TERRACOTTA = { { 255, 198, 156 }, { 222, 132, 99 }, { 189, 99, 82 }, { 148, 66, 66 }, { 107, 49, 58 } }

local BLUE = { { 148, 189, 247 }, { 82, 123, 214 }, { 57, 90, 173 }, { 49, 66, 132 }, { 33, 41, 90 } }
local BRICK = { { 247, 165, 132 }, { 206, 90, 74 }, { 173, 57, 57 }, { 123, 41, 49 }, { 82, 24, 41 } }
local RIDGE_GOLD = { GOLD[1], GOLD[2], GOLD[2] }

local function round(value) return math.floor(value + 0.5) end

-- The gold along a ridge, turned up at its ends.
local function crest(c, x, y, w)
  OldParts.ridge(c, RIDGE_GOLD, x, y, w)
  for _, end_ in ipairs({ x - 3, x + w - 2 }) do
    c:box(INK, end_, y - 4, 5, 5)
    c:box(GOLD[1], end_ + 1, y - 3, 3, 3)
  end
  for at = x + 8, x + w - 10, 12 do
    c:box(INK, at, y - 2, 5, 3)
    c:box(GOLD[1], at + 1, y - 1, 3, 2)
  end
end

-- A home with a red roof that falls to its four sides, its door on the second
-- cell.
function EcruteakHouses.home()
  return Picture.draw(80, 80, function(c)
    wall(c, 6, 48, 67, 30, { 28 })
    window(c, 40, 56, 23, 11)
    OldParts.door(c, OldParts.OAK, 16, 60, 18)
    c:box(RED[3], 16, 57, 16, 4)
    c:box(RED[2], 16, 57, 16, 1)
    roofed(c, BRICK, 0, 8, { w = 79, h = 45, top = 17 })
    crest(c, 17, 8, 45)
  end)
end

-- A lantern of red paper.
local function lantern(c, x, y)
  c:box(INK, x + 1, y, 4, 1)
  c:box(INK, x, y + 1, 6, 8)
  c:box(RED[2], x + 1, y + 2, 4, 6)
  c:box(RED[1], x + 1, y + 2, 1, 5)
  c:box(GOLD[1], x + 1, y + 1, 4, 1)
  c:box(GOLD[1], x + 1, y + 8, 4, 1)
  c:light("small", x + 1, y + 1, 4, 8)
end

-- A curtain that opens in the middle.
local function curtain(c, x, y, w, h)
  c:box(INK, x, y, w, h)
  for column = 1, w - 2 do
    local away = math.abs(column - (w - 1) / 2) / (w / 2)
    local long = round((h - 2) * (0.35 + 0.65 * away))
    c:box(RED[column % 5 == 0 and 3 or column % 5 == 1 and 1 or 2], x + column, y + 1, 1, long)
  end
  c:box(GOLD[2], x + 1, y + 1, w - 2, 1)
end

local function redPosts(c, y, h, columns)
  for _, x in ipairs(columns) do
    c:box(INK, x, y, 6, h)
    c:box(RED[2], x + 1, y, 4, h - 1)
    c:box(RED[1], x + 1, y, 1, h - 1)
    c:box(RED[3], x + 4, y, 1, h - 1)
  end
end

-- White tiles down both corners of a roof at `x`, `y`.
local function corners(c, x, y, roof)
  for line = 6, roof.h - 8 do
    local inset = round(roof.top * math.max(0, 1 - (line - 4) / (roof.h - 6)) ^ 1.7)
    for _, at in ipairs({ x + inset + 1, x + roof.w - inset - 5 }) do
      c:box(line % 5 == 0 and STONE[2] or WHITE, at, y + line, 4, 1)
    end
  end
end

local function blueRoof(c, x, y, roof)
  roofed(c, BLUE, x, y, roof)
  corners(c, x, y, roof)
end

-- The DANCE THEATER: two blue roofs with a gold crest on red posts, and
-- lanterns.  Its door is on the fourth cell.
function EcruteakHouses.theatre()
  return Picture.draw(112, 108, function(c)
    wall(c, 4, 76, 102, 29, {})
    window(c, 18, 84, 16, 11)
    window(c, 78, 84, 16, 11)
    c:box(INK, 44, 80, 24, 25)
    door(c, OldParts.OAK, 48, 87, 18)
    curtain(c, 45, 80, 22, 10)
    redPosts(c, 76, 29, { 4, 38, 68, 100 })
    blueRoof(c, 0, 40, { w = 111, h = 40, top = 12 })
    wall(c, 20, 38, 70, 14, {})
    for i = 0, 4 do window(c, 26 + i * 12, 41, 10, 7) end
    redPosts(c, 38, 13, { 20, 84 })
    blueRoof(c, 10, 8, { w = 91, h = 34, top = 18 })
    crest(c, 28, 8, 55)
    for _, x in ipairs({ 11, 32, 74, 94 }) do lantern(c, x, 79) end
  end)
end

local ROOFS, STEP, FOOT = 9, 21, 188 -- of the tower: its roofs, and how far apart

-- TIN TOWER: nine roofs, each a little narrower, and its door on the third
-- cell.
function EcruteakHouses.bellTower()
  return Picture.draw(96, 240, function(c)
    wall(c, 10, FOOT + 22, 75, 27, { 1, 25, 47, 71 })
    window(c, 15, FOOT + 29, 18, 10)
    window(c, 62, FOOT + 29, 18, 10)
    door(c, OldParts.OAK, 40, FOOT + 31, 18)
    for floor = 0, ROOFS - 1 do
      local w, y = 95 - floor * 4, FOOT - floor * STEP
      local x = math.floor((95 - w) / 2)
      if floor > 0 then OldParts.storey(c, x + 9, y + 17, w - 18) end
      roofed(c, TERRACOTTA, x, y, { w = w, h = 24, top = floor == ROOFS - 1 and 22 or 8 })
    end
    OldParts.finial(c, 46, 3)
  end)
end

local ASH = { { 132, 123, 132 }, { 99, 90, 107 }, { 74, 66, 82 }, { 49, 41, 57 }, { 33, 24, 41 } }

-- What a fire makes of a colour, by how light it was.
local function burnt(rgb)
  local light = (rgb[1] * 3 + rgb[2] * 5 + rgb[3] * 2) / 2550
  return ASH[math.max(1, math.min(#ASH, 5 - math.floor(light * 4.4)))]
end

-- And where it only left its smoke.
local function sooty(rgb)
  local ash, out = burnt(rgb), {}
  for i = 1, 3 do out[i] = round(rgb[i] * 0.72 + ash[i] * 0.28) end
  return out
end

-- A canvas on which only what `stays(x, y)` is drawn, as `turns(rgb)` has it.
local function ruined(c, turns, stays)
  return Pixels.new(c.width, c.height, function(x, y, rgb)
    if stays(x, y) then c:dot(turns(rgb), x, y) end
  end)
end

-- The lines where the fire stopped: above them nothing is left.
local function broken(seed, high, deep)
  return function(x, y) return y > high + round(Pixels.rough(x, seed, 26) * deep) + (x % 7 < 3 and 2 or 0) end
end

local function hole(x, y, at) return ((x - at[1]) / at[3]) ^ 2 + ((y - at[2]) / at[4]) ^ 2 < 1 end

local HOLES = { { 70, 52, 13, 10 }, { 31, 60, 6, 5 }, { 92, 66, 9, 9 } }

-- Beams that the roof no longer covers, and the dark behind them.
local DARK = { 24, 16, 33 }
local function beams(c)
  c:box(DARK, 16, 50, 84, 24)
  for x = 14, 98, 12 do
    local top = 22 + round(Pixels.chance(x, 3, 5) * 24)
    c:box(INK, x, top, 5, 74 - top)
    c:box(ASH[2], x + 1, top + 1, 1, 72 - top)
    c:box(ASH[4], x + 2, top + 1, 2, 72 - top)
  end
  for _, y in ipairs({ 44, 58 }) do
    c:box(INK, 12, y, 92, 4)
    c:box(ASH[3], 12, y + 1, 92, 1)
    c:box(ASH[4], 12, y + 2, 92, 1)
  end
end

local function rubble(c)
  for i = 0, 15 do
    local x, y = 2 + round(Pixels.chance(i, 1, 2) * 104), 91 + round(Pixels.chance(i, 2, 3) * 7)
    c:box(INK, x, y, 6, 4)
    c:box(ASH[1 + i % 3], x + 1, y + 1, 4, 2)
  end
end

-- BURNED TOWER: the first two floors of nine, with the sky coming in.  Its
-- door is on the fourth cell.
function EcruteakHouses.burnedTower()
  return Picture.draw(112, 104, function(c)
    beams(c)
    local lower = broken(4, 38, 9)
    local roof = ruined(c, sooty, function(x, y)
      if y < 72 and (hole(x, y, HOLES[1]) or hole(x, y, HOLES[2]) or hole(x, y, HOLES[3])) then return false end
      return lower(x, y)
    end)
    wall(roof, 6, 74, 98, 27, { 1, 24, 42, 63, 80, 94 })
    window(roof, 12, 81, 16, 10)
    window(roof, 78, 81, 16, 10)
    roofed(roof, OldParts.SLATE, 0, 38, { w = 111, h = 39, top = 10 })
    local upper = ruined(c, burnt, function(x, y) return x < 58 - (y % 9) and broken(9, 16, 12)(x, y) end)
    OldParts.storey(upper, 22, 30, 66)
    roofed(upper, TERRACOTTA, 14, 6, { w = 83, h = 27, top = 12 })
    c:box(INK, 48, 82, 16, 19)
    c:box(DARK, 49, 83, 14, 17)
    c:box(TIMBER[3], 47, 80, 18, 3)
    c:box(STONE[2], 46, 100, 20, 1)
    c:box(WHITE, 60, 86, 1, 1)
    rubble(c)
    c:box(DARK, 49, 88, 14, 13)
    c:box(GRAY, 49, 101, 14, 1)
  end)
end

-- The hall of the sages: a long roof in dark red ribs, a gable over its double
-- door, which is on the fourth cell.
local RIBS = { w = 127, h = 46, top = 9 }

local function ribbed(c, x, y)
  for column = 0, RIBS.w - 1 do
    local edge = math.min(column, RIBS.w - 1 - column)
    for line = 0, RIBS.h - 1 do
      if edge >= round(RIBS.top * (1 - line / RIBS.h) ^ 1.6) then
        local rib = (column - 3) % 8
        local tone = BRICK[rib == 0 and 1 or rib < 4 and 2 or rib < 7 and 4 or 5]
        if line > RIBS.h - 6 then tone = BRICK[rib < 4 and 3 or 5] end
        if line == RIBS.h - 1 or edge == round(RIBS.top * (1 - line / RIBS.h) ^ 1.6) then tone = INK end
        c:dot(tone, x + column, y + line)
      end
    end
  end
end

function EcruteakHouses.sagesHall()
  return Picture.draw(128, 92, function(c)
    wall(c, 4, 56, 118, 34, { 32, 80 })
    for _, x in ipairs({ 11, 91 }) do window(c, x, 66, 23, 11) end
    ribbed(c, 0, 14)
    OldParts.ridge(c, { BRICK[3], BRICK[4], BRICK[4] }, 9, 12, 109)
    for _, x in ipairs({ 12, 60, 108 }) do
      c:box(INK, x, 6, 6, 9)
      c:box(OldParts.TIMBER[2], x + 1, 7, 4, 7)
      c:box(OldParts.TIMBER[1], x + 1, 7, 1, 7)
    end
    c:box(INK, 40, 60, 32, 30)
    door(c, OldParts.OAK, 45, 67, 22, 22)
    OldParts.gable(c, 30, 36, 53, 26, BRICK)
    c:box(GOLD[2], 53, 49, 7, 7)
    c:box(GOLD[1], 54, 50, 5, 3)
    for _, x in ipairs({ 37, 71 }) do lantern(c, x, 68) end
  end)
end

-- The gate where the road from the south comes in: a tiled roof on two posts.
-- One walks between them.
function EcruteakHouses.arch()
  return Picture.draw(64, 58, function(c)
    for _, x in ipairs({ 5, 51 }) do
      c:box(GRAY, x + 8, 30, 3, 28)
      c:box(INK, x, 24, 8, 33)
      c:box(TIMBER[2], x + 1, 24, 6, 32)
      c:box(TIMBER[1], x + 1, 24, 2, 32)
      c:box(STONE[1], x + 1, 51, 6, 5)
    end
    c:box(INK, 3, 29, 58, 6)
    c:box(TIMBER[1], 4, 30, 56, 2)
    c:box(TIMBER[2], 4, 32, 56, 2)
    roofed(c, BRICK, 0, 2, { w = 63, h = 27, top = 5 })
  end)
end

-- A rock in a pond, with the water that comes out of it.
function EcruteakHouses.spring()
  return Picture.draw(32, 32, function(c)
    for line = 0, 17 do
      local half = 5 + round(math.sqrt(line / 17) * 8)
      for column = -half, half do
        local tone = OldParts.BARK[column < -half * 0.3 and 1 or column < half * 0.4 and 2 or 3]
        if (column * 3 + line * 5) % 11 == 0 then tone = OldParts.BARK[4] end
        if math.abs(column) == half or line == 0 or line == 17 then tone = INK end
        c:dot(tone, 16 + column, 3 + line)
      end
    end
    c:box(OldParts.SHINE, 13, 9, 7, 15)
    c:box(WHITE, 14, 9, 2, 15)
    c:box(WHITE, 18, 11, 1, 12)
    c:box(OldParts.SHINE, 8, 23, 17, 3)
    c:box(WHITE, 10, 22, 13, 2)
    c:box(WHITE, 6, 26, 4, 1)
    c:box(WHITE, 23, 26, 4, 1)
  end)
end

return EcruteakHouses
