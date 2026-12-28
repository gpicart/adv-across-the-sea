-- The buildings of Ecruteak City, drawn with the pieces of src/OldParts.lua:
-- red roofs, the DANCE THEATER, and its two towers of nine roofs, the one that
-- stands and what a fire left of the other.
local folder = (...):gsub("[^.]+$", "")
local DeepRoof = require(folder .. "DeepRoof")
local OldParts = require(folder .. "OldParts")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local EcruteakHouses = {}

local INK, GRAY, WHITE = Parts.INK, Parts.GRAY, Parts.WHITE
local GOLD, RED, STONE, TIMBER = OldParts.GOLD, OldParts.RED, OldParts.STONE, OldParts.TIMBER
local wall, window, door = OldParts.wall, OldParts.window, OldParts.doubleDoor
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

local DARKER = { { 181, 206, 173 }, { 140, 165, 156 } }

-- Ribs that come towards us, and rows of tiles across them.
local function ribs(across, along)
  local at = across % 8
  if at == 0 then return 2 elseif at == 1 then return -1 end
  return along % 9 == 8 and 1 or 0
end

local RED_ROOF = { x = 0, y = 6, w = 80, flat = 42, high = 11, deep = 40, thick = 5, base = 3, bend = 1.4, skin = ribs }

-- A home with a red roof whose two sides fall.
local function redHome(front)
  return Picture.draw(80, 80, function(c)
    wall(c, 6, 44, 67, 34, { 28 })
    DeepRoof.shade(c, DARKER, RED_ROOF, 7, 71, 6)
    front(c)
    DeepRoof.draw(c, DeepRoof.tones(BRICK), RED_ROOF)
    crest(c, 18, 4, 44)
  end)
end

-- Its door is on the second cell.
function EcruteakHouses.home()
  return redHome(function(c)
    c:box(TIMBER[2], 35, 46, 2, 14)
    window(c, 40, 58, 23, 11)
    OldParts.door(c, OldParts.OAK, 16, 60, 18)
    c:box(RED[3], 16, 57, 16, 4)
    c:box(RED[2], 16, 57, 16, 1)
  end)
end

-- Where the sages live, seen from behind: one goes in from their hall.
function EcruteakHouses.sagesHome()
  return redHome(function(c)
    for _, x in ipairs({ 12, 43 }) do window(c, x, 58, 23, 11) end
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

-- A blue roof whose two edges are white tiles.
local function blueRoof(c, roof)
  DeepRoof.draw(c, DeepRoof.tones(BLUE), roof)
  for _, column in ipairs({ 1, roof.w - 5 }) do
    for i = 0, 3 do
      local top = roof.y + DeepRoof.fall(roof, column + i)
      for line = 1, roof.deep - roof.thick - 1 do
        c:dot(line % 5 == 0 and STONE[2] or WHITE, roof.x + column + i, top + line)
      end
    end
  end
end

local BLUE_ROOFS = {
  { x = 0, y = 34, w = 112, flat = 64, high = 11, deep = 46, thick = 5, base = 3, bend = 1.4, skin = ribs },
  { x = 10, y = 9, w = 92, flat = 48, high = 9, deep = 33, thick = 5, base = 3, bend = 1.4, skin = ribs },
}

-- The DANCE THEATER: two blue roofs with a gold crest on red posts, and
-- lanterns.  Its door is on the fourth cell.
function EcruteakHouses.theatre()
  return Picture.draw(112, 116, function(c)
    wall(c, 4, 76, 103, 38, {})
    window(c, 18, 92, 16, 11)
    window(c, 78, 92, 16, 11)
    c:box(INK, 44, 85, 24, 28)
    DeepRoof.shade(c, DARKER, BLUE_ROOFS[1], 5, 105, 4)
    door(c, OldParts.OAK, 48, 95, 18)
    curtain(c, 45, 87, 22, 10)
    redPosts(c, 78, 35, { 4, 38, 68, 101 })
    blueRoof(c, BLUE_ROOFS[1])
    wall(c, 20, 40, 71, 18, {})
    for i = 0, 4 do window(c, 26 + i * 12, 46, 10, 7) end
    redPosts(c, 42, 15, { 20, 85 })
    c:box(BLUE[5], 22, 58, 71, 2)
    blueRoof(c, BLUE_ROOFS[2])
    crest(c, 32, 6, 48)
    for _, x in ipairs({ 11, 32, 74, 95 }) do lantern(c, x, 91) end
  end)
end

local ROOFS, STEP, FOOT = 9, 21, 188 -- of the tower: its roofs, and how far apart

-- TIN TOWER: nine roofs, each a little narrower, and its door on the third
-- cell.
function EcruteakHouses.bellTower()
  local clay = DeepRoof.tones(TERRACOTTA)
  return Picture.draw(96, 240, function(c)
    wall(c, 10, FOOT + 17, 75, 32, { 1, 25, 47, 71 })
    window(c, 15, FOOT + 29, 18, 10)
    window(c, 62, FOOT + 29, 18, 10)
    door(c, OldParts.OAK, 40, FOOT + 31, 18)
    for floor = 0, ROOFS - 1 do
      local w, y = 95 - floor * 4, FOOT - floor * STEP
      local x = math.floor((95 - w) / 2)
      if floor > 0 then OldParts.storey(c, x + 9, y + 17, w - 18) end
      DeepRoof.draw(c, clay, { x = x, y = y, w = w, flat = w - 30, high = 5, deep = 20, thick = 3, base = 3, bend = 1.5,
        skin = ribs })
    end
    OldParts.ridge(c, { TERRACOTTA[2], TERRACOTTA[4], TERRACOTTA[4] }, 32, 17, 31)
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
  for y = 40, 50 do
    for x = 56, 84 do if hole(x, y, HOLES[1]) then c:dot(DARK, x, y) end end
  end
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

local BURNT_ROOFS = {
  { x = 0, y = 34, w = 112, flat = 72, high = 9, deep = 40, thick = 5, base = 3, bend = 1.4, skin = ribs },
  { x = 14, y = 5, w = 84, flat = 52, high = 7, deep = 26, thick = 4, base = 2, bend = 1.4, skin = ribs },
}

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
    DeepRoof.draw(roof, DeepRoof.tones(OldParts.SLATE), BURNT_ROOFS[1])
    local upper = ruined(c, burnt, function(x, y) return x < 58 - (y % 9) and broken(9, 16, 12)(x, y) end)
    OldParts.storey(upper, 22, 30, 66)
    DeepRoof.draw(upper, TERRACOTTA, BURNT_ROOFS[2])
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

-- Wide ribs, half in the light and half in the shade.
local function folds(across)
  local at = across % 8
  return at == 0 and -1 or at < 4 and 0 or at < 7 and 2 or 3
end

local SAGES = { x = 0, y = 9, w = 128, flat = 86, high = 10, deep = 46, thick = 6, base = 3, bend = 1.4, skin = folds }

-- The hall of the sages: a long roof in dark red ribs, a gable over its double
-- door, which is on the fourth cell.
function EcruteakHouses.sagesHall()
  return Picture.draw(128, 102, function(c)
    wall(c, 5, 52, 118, 48, { 32, 80 })
    DeepRoof.shade(c, DARKER, SAGES, 6, 121, 5)
    for _, x in ipairs({ 13, 91 }) do window(c, x, 76, 23, 11) end
    DeepRoof.draw(c, DeepRoof.tones(BRICK), SAGES)
    OldParts.ridge(c, { BRICK[2], BRICK[4], BRICK[4] }, 21, 7, 86)
    for _, x in ipairs({ 25, 61, 97 }) do
      c:box(INK, x, 1, 6, 9)
      c:box(TIMBER[2], x + 1, 2, 4, 7)
      c:box(TIMBER[1], x + 1, 2, 1, 7)
    end
    c:box(INK, 40, 70, 32, 30)
    door(c, OldParts.OAK, 45, 77, 22, 22)
    OldParts.gable(c, 30, 44, 53, 28, BRICK)
    c:box(GOLD[2], 53, 58, 7, 7)
    c:box(GOLD[1], 54, 59, 5, 3)
    for _, x in ipairs({ 37, 71 }) do lantern(c, x, 78) end
  end)
end

local VERMILION = { { 247, 140, 90 }, { 222, 82, 57 }, { 173, 49, 49 }, { 115, 33, 49 } }
local LACQUER = { { 107, 99, 123 }, { 66, 57, 82 } }
local TORII = 96 -- pixels: its width

-- A pillar of the torii, on a black foot, and its shadow on the ground.
local function pillar(c, x)
  c:box(GRAY, x + 9, 58, 3, 4)
  c:box(INK, x, 12, 9, 50)
  for i, tone in ipairs({ 1, 2, 2, 2, 3, 3, 4 }) do c:box(VERMILION[tone], x + i, 12, 1, 43) end
  c:box(INK, x - 1, 54, 11, 9)
  c:box(LACQUER[2], x, 55, 9, 7)
  c:box(LACQUER[1], x + 1, 55, 2, 7)
end

-- A beam from `x` to the same distance of the other side, in `tones` from its
-- top line to the lowest, whose ends turn up by `bend` pixels.
local function beam(c, x, y, tones, bend)
  local middle = (TORII - 1) / 2
  for column = x, TORII - 1 - x do
    local up = round(bend * (math.abs(column - middle) / (middle - x)) ^ 3)
    local ending = column == x or column == TORII - 1 - x
    for line, tone in ipairs(tones) do c:dot(ending and INK or tone, column, y - up + line - 1) end
  end
end

-- The tablet between the two beams.
local function tablet(c)
  c:box(INK, 42, 15, 12, 15)
  c:box(GOLD[2], 43, 16, 10, 13)
  c:box(GOLD[1], 43, 16, 10, 1)
  c:box(LACQUER[2], 45, 18, 6, 9)
  c:box(GOLD[1], 47, 19, 2, 3)
  c:box(GOLD[1], 47, 23, 2, 3)
end

-- The torii where the road from the south comes in.  One walks between its
-- pillars, on the third cell and the fourth, and its beam ends over the trees.
function EcruteakHouses.torii()
  local red, black = VERMILION, LACQUER
  return Picture.draw(TORII, 64, function(c)
    for _, x in ipairs({ 19, 68 }) do pillar(c, x) end
    beam(c, 11, 26, { INK, red[1], red[2], red[2], red[3], INK }, 0)
    tablet(c)
    beam(c, 6, 10, { INK, red[1], red[2], red[2], red[3], red[4], INK }, 4)
    beam(c, 2, 5, { INK, black[1], black[1], black[2], black[2], INK }, 5)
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
