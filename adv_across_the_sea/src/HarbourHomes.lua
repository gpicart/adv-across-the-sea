-- The houses of Olivine City's harbour (src/HarbourThings.lua): the common
-- home of Johto in the colours of a port, that of the man who fishes, and the
-- CAFE.  The door of all of them is on the second cell.
local folder = (...):gsub("[^.]+$", "")
local DeepRoof = require(folder .. "DeepRoof")
local JohtoHouses = require(folder .. "JohtoHouses")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local RoofSkins = require(folder .. "RoofSkins")

local HarbourHomes = {}

local INK, GRAY, WHITE = Parts.INK, Parts.GRAY, Parts.WHITE
local PLASTER = { { 247, 247, 239 }, { 222, 214, 206 }, { 231, 231, 222 }, { 165, 156, 165 } }
local SAND = { { 255, 239, 206 }, { 231, 206, 165 }, { 247, 222, 181 }, { 181, 148, 132 } }
local CORAL = { { 255, 189, 156 }, { 239, 132, 107 }, { 214, 99, 82 }, { 173, 66, 66 }, { 123, 49, 66 } }
local TEAL = { { 165, 231, 222 }, { 99, 198, 198 }, { 66, 156, 173 }, { 49, 115, 148 }, { 33, 74, 107 } }
local SEA = { { 173, 214, 255 }, { 115, 173, 239 }, { 82, 132, 214 }, { 57, 99, 173 }, { 41, 66, 132 } }
local RED = { { 255, 165, 132 }, { 222, 99, 74 }, { 189, 66, 58 } }
local NAVY = { { 156, 206, 239 }, { 66, 140, 189 }, { 41, 99, 148 } }
local WOOD = { { 239, 198, 140 }, { 206, 156, 99 }, { 165, 115, 74 }, { 115, 74, 66 } }
local GLASS = { { 206, 239, 255 }, { 140, 206, 247 }, { 90, 165, 230 } }
local LEAF = { { 156, 222, 115 }, { 82, 165, 82 } }
local GOLD = { { 255, 239, 148 }, { 247, 206, 74 } }
local SLATE = { { 82, 99, 132 }, { 57, 66, 99 } }

-- Shutters beside its window, and a box of flowers under it.
local function shutters(tones)
  return function(c)
    for _, x in ipairs({ 36, 64 }) do
      c:box(INK, x, 53, 5, 11)
      c:box(tones[2], x + 1, 54, 3, 9)
      for line = 55, 61, 2 do c:box(tones[3], x + 1, line, 3, 1) end
    end
    c:box(WOOD[3], 41, 64, 22, 3)
    for i = 0, 6 do
      c:box(LEAF[2], 41 + i * 3, 62, 3, 3)
      c:box(i % 2 == 0 and RED[2] or GOLD[1], 42 + i * 3, 62, 2, 2)
    end
  end
end

function HarbourHomes.coral() return JohtoHouses.cabinOf(CORAL, NAVY[2], NAVY, PLASTER, shutters(NAVY)) end
function HarbourHomes.sand() return JohtoHouses.cabinOf(TEAL, CORAL[3], RED, SAND, shutters(RED)) end

-- The house to buy (docs/dev/house-plan.md): four cells, white boards and a
-- porch lamp.  Its door is on the second cell.
local NEST = { w = 64, flat = 26, high = 11, deep = 36, seam = 4, lines = true }
local function nest(c)
  Parts.wall(c, PLASTER, 5, 2, { w = 53, inset = 5, foot = 69, roof = NEST })
  c:box(NAVY[3], 6, 66, 51, 3)
  Parts.post(c, PLASTER, 6, 51, 18, NAVY[3])
  Parts.post(c, PLASTER, 51, 51, 18, NAVY[3])
  Parts.door(c, NAVY, 17, 54, 15)
  Parts.window(c, 39, 53, 1, 9, 10)
  for _, x in ipairs({ 35, 51 }) do
    c:box(INK, x, 52, 4, 12)
    c:box(NAVY[2], x + 1, 53, 2, 10)
  end
  c:box(WOOD[3], 37, 64, 15, 3)
  for i = 0, 4 do
    c:box(LEAF[2], 37 + i * 3, 62, 3, 3)
    c:box(i % 2 == 0 and RED[2] or GOLD[1], 38 + i * 3, 62, 2, 2)
  end
  c:box(INK, 27, 41, 10, 9)
  c:box(GOLD[2], 28, 42, 8, 7)
  c:box(GOLD[1], 28, 42, 8, 2)
  c:box(RED[2], 30, 45, 4, 3)
  c:box(RED[2], 31, 44, 2, 1)
  Parts.roof(c, TEAL, 0, 2, NEST)
end
function HarbourHomes.nest() return Picture.draw(64, 72, nest) end

local RING = { "..#####..", ".#RWWRR#.", "#RR###RR#", "#W#...#W#", "#W#...#W#", "#W#...#W#", "#RR###RR#", ".#RWWRR#.",
  "..#####.." }
local FISH = { "...####...#", ".##SSSS#.##", "#S#SSSSS#S#", "#SSSSSSs#s#", ".##ssss#.##", "...####...#" }

-- A ring to throw to who falls in the water, and a fish over the door.
function HarbourHomes.fishers()
  return JohtoHouses.cabinOf(SEA, NAVY[2], RED, PLASTER, function(c)
    c:box(INK, 31, 41, 18, 9)
    c:box(WOOD[1], 32, 42, 16, 7)
    c:stamp(FISH, { ["#"] = INK, S = NAVY[1], s = NAVY[2] }, 34, 42)
    c:stamp(RING, { ["#"] = INK, R = RED[2], W = WHITE }, 7, 51)
    c:box(WOOD[3], 68, 38, 1, 28)
    c:box(WOOD[1], 67, 38, 1, 28)
    c:box(WOOD[1], 71, 42, 1, 24)
  end)
end

local ROOF = { x = 0, y = 14, w = 80, flat = 44, high = 9, deep = 32, thick = 6, base = 3, skin = RoofSkins.slates }

local function cafeWall(c)
  c:box(INK, 4, 40, 72, 54)
  c:box(SAND[1], 5, 40, 70, 53)
  c:box(SAND[3], 66, 40, 9, 53)
  c:box(WOOD[3], 5, 84, 70, 9)
  c:box(WOOD[2], 5, 84, 70, 2)
  for x = 11, 70, 7 do c:box(WOOD[4], x, 86, 1, 7) end
  c:box(GRAY, 76, 58, 2, 36)
  c:box(GRAY, 6, 94, 71, 1)
end

-- A cloth of stripes with its edge in rounds.
local function canopy(c, x, y, w)
  for column = 0, w - 1 do
    local isWhite = math.floor(column / 5) % 2 == 0
    local long = 10 + ((column % 5 == 0 or column % 5 == 4) and 0 or 2)
    c:box(INK, x + column, y, 1, long + 1)
    c:box(isWhite and WHITE or RED[2], x + column, y + 1, 1, long - 1)
    c:box(isWhite and PLASTER[2] or RED[3], x + column, y + 8, 1, long - 8)
  end
  c:box(INK, x, y, 1, 11)
  c:box(INK, x + w - 1, y, 1, 11)
end

-- The big window, with people's cups on its sill.
local function show(c)
  c:box(INK, 37, 67, 33, 17)
  c:box(GLASS[2], 38, 68, 31, 15)
  c:box(GLASS[3], 38, 68, 31, 4)
  for i = 0, 9 do c:box(GLASS[1], 51 - i, 72 + i, 2, 1) end
  c:box(INK, 53, 67, 1, 17)
  c:box(WOOD[1], 38, 81, 31, 2)
  for _, x in ipairs({ 42, 58, 63 }) do
    c:box(WHITE, x, 78, 3, 3)
    c:box(PLASTER[4], x + 3, 79, 1, 1)
  end
  c:light("light", 38, 68, 31, 13)
end

local CUP = { "..s..s....", "...s..s...", "..s..s....", "#########.", "#WWWWWWW##", "#WWWWWWD.#", "#WWWWWWD##",
  ".#WWWDD#..",
  "..#####...", "###########" }

local function sign(c)
  c:box(INK, 28, 42, 24, 17)
  c:box(NAVY[3], 29, 43, 22, 15)
  c:box(GOLD[2], 29, 43, 22, 1)
  c:box(GOLD[2], 29, 57, 22, 1)
  c:stamp(CUP, { ["#"] = GOLD[1], W = WHITE, D = PLASTER[2], s = GLASS[1] }, 35, 45)
end

-- What there is to eat today, on a slate by the door.
local function menu(c)
  c:box(INK, 6, 76, 9, 16)
  c:box(SLATE[1], 7, 77, 7, 13)
  c:box(SLATE[2], 7, 77, 1, 13)
  for i, w in ipairs({ 5, 3, 4, 3 }) do c:box(i == 1 and GOLD[1] or WHITE, 9, 76 + i * 3, w - 1, 1) end
end

function HarbourHomes.cafe()
  return Picture.draw(80, 96, function(c)
    cafeWall(c)
    show(c)
    Parts.door(c, NAVY, 17, 71, 23, true)
    canopy(c, 3, 57, 74)
    menu(c)
    DeepRoof.shade(c, { SAND[2], SAND[4] }, ROOF, 5, 74, 4)
    DeepRoof.draw(c, DeepRoof.tones(CORAL), ROOF)
    sign(c)
  end)
end

return HarbourHomes
