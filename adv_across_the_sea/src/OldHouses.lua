-- The old buildings of Johto, drawn anew with the pieces of src/OldParts.lua.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local OldParts = require(folder .. "OldParts")
local Picture = require(folder .. "Picture")

local OldHouses = {}

local INK, GRAY, WHITE = Parts.INK, Parts.GRAY, Parts.WHITE
local PLUM, LILAC, BARK, TIMBER = OldParts.PLUM, OldParts.LILAC, OldParts.BARK, OldParts.TIMBER
local STONE, GOLD = OldParts.STONE, OldParts.GOLD
local SHADE = { { 57, 57, 82 }, { 33, 33, 57 } }
local wall, window = OldParts.wall, OldParts.window

local GABLE = { w = 80, high = 17, deep = 33 }

-- A home, its door on the second cell and the end of its ridge over it.
function OldHouses.gabled(tones, leaf, more)
  return Picture.draw(80, 80, function(c)
    wall(c, 5, 53, 69, 25, {})
    OldParts.gableWall(c, 0, 4, GABLE, 50)
    c:box(INK, 5, 50, 69, 5)
    c:box(TIMBER[1], 6, 51, 67, 1)
    c:box(TIMBER[2], 6, 52, 67, 2)
    window(c, 41, 57, 23, 11)
    OldParts.door(c, leaf, 17, 60, 18)
    OldParts.shingles(c, tones, 0, 4, GABLE)
    OldParts.beam(c, 33, 0, 43)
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
  for column = 0, 43 do
    for line = 0, 32 do
      local side, foot = math.min(column, 43 - column), 32 - line
      local ring = math.floor(math.min(side, line / 1.3, foot) / 4)
      local edge = side == 0 or line == 0 or foot == 0
      c:dot(edge and INK or OldParts.SLATE[side < foot and (column < 22 and 2 or 4) or 1 + ring % 2 * 2],
        x + column, y + line)
    end
  end
  c:box(GOLD[2], x + 17, y + 6, 10, 8)
  c:box(GOLD[1], x + 19, y + 7, 6, 4)
  c:box(INK, x + 20, y - 6, 3, 13)
  c:box(GOLD[1], x + 21, y - 5, 1, 12)
end

function OldHouses.academy()
  return Picture.draw(128, 92, function(c)
    wall(c, 5, 62, 117, 28, { 37, 62 })
    window(c, 15, 69, 23, 11)
    window(c, 74, 69, 18, 11)
    window(c, 96, 69, 18, 11)
    OldParts.doubleDoor(c, OldParts.OAK, 49, 72, 18)
    OldParts.shingles(c, LILAC, 0, 24, { w = 127, high = 0, deep = 42, even = true })
    c:box(INK, 0, 29, 127, 7)
    c:box(GOLD[2], 1, 30, 125, 5)
    c:box(GOLD[1], 1, 30, 125, 2)
    for column = 6, 122, 8 do c:box(OldParts.OAK[3], column, 30, 1, 5) end
    lookout(c, 35, 6)
    c:box(INK, 42, 63, 30, 8)
    c:box(LILAC[2], 43, 64, 28, 5)
    c:box(LILAC[1], 43, 65, 28, 1)
    c:box(LILAC[4], 43, 69, 28, 1)
  end)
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
      OldParts.pointed(c, LILAC, 8 + floor * 3, 51 - floor * 19, { w = 111 - floor * 6, h = 78, point = 30 })
    end
    OldParts.spire(c, 63, 9)
  end)
end

return OldHouses
