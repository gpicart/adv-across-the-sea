-- The old buildings of Johto, drawn anew with the pieces of src/OldParts.lua.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local DeepRoof = require(folder .. "DeepRoof")
local OldParts = require(folder .. "OldParts")
local Picture = require(folder .. "Picture")
local RoofSkins = require(folder .. "RoofSkins")

local OldHouses = {}

local INK, GRAY, WHITE = Parts.INK, Parts.GRAY, Parts.WHITE
local PLUM, LILAC, BARK, TIMBER = OldParts.PLUM, OldParts.LILAC, OldParts.BARK, OldParts.TIMBER
local STONE, GOLD = OldParts.STONE, OldParts.GOLD
local SHADE = { { 57, 57, 82 }, { 33, 33, 57 } }
local wall, window = OldParts.wall, OldParts.window

-- What a roof darkens of the plaster under it.
local DARKER = { { 181, 206, 173 }, { 140, 165, 156 } }

-- As deep as the homes of the other towns, its ridge towards us.
local GABLE = { x = 0, y = 4, w = 80, flat = 0, high = 17, deep = 46, thick = 6, base = 3, skin = RoofSkins.slates }

-- A home, its door on the second cell and the end of its ridge over it.
function OldHouses.gabled(tones, leaf, more)
  return Picture.draw(80, 92, function(c)
    wall(c, 5, 65, 69, 25, {})
    OldParts.gableWall(c, 0, 4, { w = 80, high = 17, deep = 46 }, 62)
    c:box(INK, 5, 62, 69, 5)
    c:box(TIMBER[1], 6, 63, 67, 1)
    c:box(TIMBER[2], 6, 64, 67, 2)
    window(c, 41, 69, 23, 11)
    OldParts.door(c, leaf, 17, 72, 18)
    DeepRoof.draw(c, DeepRoof.tones(tones), GABLE)
    c:box(tones[5], 47, 8, 2, 44)
    OldParts.beam(c, 33, 0, 55)
    if more then more(c) end
  end)
end

function OldHouses.home() return OldHouses.gabled(PLUM, OldParts.MOSS) end

-- The well of the SLOWPOKE: a ring of stones around the dark, open at the
-- front, where the steps go down.
local WELL = { w = 48, h = 42, x = 23.5, y = 20 }
local function stone(angle, depth)
  local seam = angle * 16 / (2 * math.pi) % 1
  if seam < 0.12 or depth > 0.94 then return INK end
  return depth < 0.8 and STONE[1] or STONE[2]
end

function OldHouses.well()
  return Picture.draw(WELL.w, WELL.h, function(c)
    for y = 0, WELL.h - 1 do
      for x = 0, WELL.w - 1 do
        local across, down = (x - WELL.x) / 24, (y - WELL.y) / 20
        local depth = math.sqrt(across * across + down * down)
        if depth <= 1 and depth > 0.66 then c:dot(stone(math.atan2(down, across), depth), x, y) end
        if depth <= 0.66 then c:dot(depth > 0.6 and INK or down < -0.2 and SHADE[1] or SHADE[2], x, y) end
      end
    end
    c:box(INK, 14, 22, 20, 20)
    for step = 0, 4 do
      c:box(STONE[step < 2 and 2 or 1], 15, 23 + step * 4, 18, 2)
      c:box(GRAY, 15, 25 + step * 4, 18, 1)
    end
  end)
end

-- A shrine as tall as a person: a small roof on two posts, its doors shut and
-- a paper on each side of them, on a step of stone with moss.
local MOSS = { 115, 156, 82 }
local SHRINE_ROOF = { w = 30, h = 17, top = 6 }

function OldHouses.shrine()
  return Picture.draw(32, 44, function(c)
    c:box(INK, 3, 36, 26, 7)
    c:box(STONE[1], 4, 37, 24, 2)
    c:box(STONE[2], 4, 39, 24, 3)
    for _, x in ipairs({ 5, 11, 20, 25 }) do c:box(MOSS, x, 40, 2, 2) end
    c:box(INK, 6, 15, 20, 21)
    c:box(TIMBER[2], 7, 16, 18, 19)
    c:box(TIMBER[1], 10, 19, 5, 15)
    c:box(TIMBER[1], 17, 19, 5, 15)
    for line = 21, 31, 3 do
      c:box(TIMBER[3], 11, line, 3, 1)
      c:box(TIMBER[3], 18, line, 3, 1)
    end
    c:box(INK, 15, 18, 2, 17)
    c:box(GOLD[1], 15, 26, 2, 2)
    OldParts.slopes(c, BARK, 1, 0, SHRINE_ROOF)
    for _, x in ipairs({ 8, 21 }) do
      c:box(WHITE, x, 17, 2, 3)
      c:box(WHITE, x + 1, 20, 2, 3)
    end
    c:box(INK, 5, 0, 22, 1)
    c:box(BARK[1], 6, 1, 20, 1)
    c:box(BARK[4], 6, 2, 20, 2)
  end)
end

-- EARL's academy: twice as wide, its door on the fourth cell under a small
-- roof, and a lookout with a pointed one over the ridge.
local function lookout(c, x, y)
  wall(c, x + 4, y + 30, 36, 18, {})
  c:box(SHADE[1], x + 10, y + 31, 24, 8)
  OldParts.pointed(c, OldParts.SLATE, x, y, { w = 44, h = 34, point = 13 })
  c:box(GOLD[2], x + 17, y + 6, 10, 8)
  c:box(GOLD[1], x + 19, y + 7, 6, 4)
  c:box(INK, x + 20, y - 6, 3, 13)
  c:box(GOLD[1], x + 21, y - 5, 1, 12)
end

local ACADEMY = { x = 0, y = 26, w = 128, flat = 84, high = 11, deep = 46, thick = 6, base = 3,
  skin = RoofSkins.slates }

-- The gold along its ridge, at the back of the roof.
local function goldRidge(c)
  for column = 4, 123 do
    local top = ACADEMY.y - 3 + DeepRoof.fall(ACADEMY, column)
    local tone = column < 22 and 1 or column < 106 and 2 or 3
    c:box(INK, column, top, 1, 8)
    c:box(GOLD[1], column, top + 1, 1, 2)
    c:box(GOLD[math.min(2, tone)], column, top + 3, 1, 4)
    if column % 8 == 6 or column == 4 or column == 123 then c:box(OldParts.OAK[3], column, top + 1, 1, 6) end
  end
end

function OldHouses.academy()
  return Picture.draw(128, 106, function(c)
    wall(c, 5, 72, 118, 32, { 37, 62 })
    DeepRoof.shade(c, DARKER, ACADEMY, 6, 121, 6)
    for _, x in ipairs({ 42, 67 }) do c:box(TIMBER[2], x + 1, 72, 2, 12) end
    window(c, 15, 83, 23, 11)
    window(c, 74, 83, 18, 11)
    window(c, 96, 83, 18, 11)
    OldParts.doubleDoor(c, OldParts.OAK, 49, 86, 18)
    DeepRoof.draw(c, DeepRoof.tones(LILAC), ACADEMY)
    goldRidge(c)
    lookout(c, 35, 6)
    c:box(INK, 42, 77, 30, 8)
    c:box(LILAC[2], 43, 78, 28, 5)
    c:box(LILAC[1], 43, 79, 28, 1)
    c:box(LILAC[4], 43, 83, 28, 1)
  end)
end

-- The strip of wall under one of the tower's upper roofs, and what that roof
-- darkens of the one below.
local function between(c, x, y, w)
  c:box(INK, x, y, w, 9)
  c:box(SHADE[1], x + 1, y, w - 2, 8)
  for i = 0, 6 do
    local post = x + 3 + math.floor(i * (w - 10) / 6)
    c:box(INK, post, y, 4, 9)
    c:box(TIMBER[1], post + 1, y, 1, 8)
    c:box(TIMBER[2], post + 2, y, 1, 8)
  end
  c:box(LILAC[5], x + 2, y + 9, w + 2, 2)
end

-- SPROUT TOWER: three roofs, one narrower than the other, and in its
-- middle a door of two leaves, one on each cell.
function OldHouses.tower()
  return Picture.draw(128, 154, function(c)
    c:box(INK, 14, 145, 100, 8)
    c:box(STONE[1], 15, 146, 98, 2)
    c:box(STONE[2], 15, 148, 98, 4)
    wall(c, 22, 125, 84, 27, { 24, 56 })
    window(c, 29, 131, 16, 10)
    window(c, 83, 131, 16, 10)
    OldParts.doubleDoor(c, OldParts.OAK, 50, 134, 18, 28)
    for floor = 0, 2 do
      local x, foot, w = 4 + floor * 5, 129 - floor * 24, 119 - floor * 10
      if floor > 0 then between(c, x + 8, foot, w - 16) end
      OldParts.pointed(c, LILAC, x, foot - 68, { w = w, h = 68, point = 27 })
    end
    OldParts.spire(c, 63, 9)
  end)
end

return OldHouses
