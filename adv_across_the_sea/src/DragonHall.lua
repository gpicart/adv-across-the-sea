-- The DRAGON'S DEN: the shrine in the middle of its lake from outside (inside
-- it is src/ShrineHall.lua), and the buoys that show how far one may swim.
-- Drawn with the pieces of src/OldParts.lua.
local folder = (...):gsub("[^.]+$", "")
local DeepRoof = require(folder .. "DeepRoof")
local OldParts = require(folder .. "OldParts")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local DragonHall = {}

local CELL = 16
local INK, WHITE = Parts.INK, Parts.WHITE
local GOLD, RED, STONE = OldParts.GOLD, OldParts.RED, OldParts.STONE
local ROOF = { { 165, 189, 222 }, { 115, 140, 189 }, { 90, 107, 165 }, { 66, 82, 140 }, { 41, 49, 99 } }

-- The head of a dragon at each end of the ridge.
local HEAD = {
  "..##....", ".#Gg#.#.", ".#GGg#g#", "#GGGGgg#", "#G#GGgg#", "#GGGGgy#", ".###Ggy#", "...#Ggy#",
}

local function dragonHead(c, x, y, mirrored)
  local rows = {}
  for i, row in ipairs(HEAD) do rows[i] = mirrored and row:reverse() or row end
  c:stamp(rows, { ["#"] = INK, G = GOLD[1], g = GOLD[2], y = { 156, 107, 41 } }, x, y)
end

local function lantern(c, x, y)
  c:box(INK, x, y, 6, 10)
  c:box(RED[2], x + 1, y + 2, 4, 6)
  c:box(RED[1], x + 1, y + 2, 1, 5)
  c:box(GOLD[1], x + 1, y + 1, 4, 1)
  c:box(GOLD[1], x + 1, y + 8, 4, 1)
  c:light("small", x + 1, y + 1, 4, 8)
end

local function tiles(across, along)
  local at = across % 8
  return at == 0 and 2 or at == 1 and -1 or along % 9 == 8 and 1 or 0
end

local OUTSIDE = { x = 0, y = 10, w = 64, flat = 34, high = 9, deep = 32, thick = 4, base = 3, bend = 1.4, skin = tiles }

-- Four cells wide, with its door on the second one.
function DragonHall.outside()
  return Picture.draw(64, 74, function(c)
    c:box(INK, 2, 66, 60, 7)
    c:box(STONE[1], 3, 67, 58, 2)
    c:box(STONE[2], 3, 69, 58, 3)
    OldParts.wall(c, 5, 40, 53, 28, { 32 })
    DeepRoof.shade(c, { { 181, 206, 173 }, { 140, 165, 156 } }, OUTSIDE, 6, 56, 4)
    OldParts.doubleDoor(c, OldParts.OAK, 16, 50, 18)
    OldParts.window(c, 41, 51, 13, 10)
    lantern(c, 9, 52)
    lantern(c, 34, 52)
    DeepRoof.draw(c, DeepRoof.tones(ROOF), OUTSIDE)
    OldParts.ridge(c, { GOLD[1], GOLD[2], GOLD[2] }, 14, 8, 36)
    dragonHead(c, 9, 1, false)
    dragonHead(c, 47, 1, true)
    c:box(INK, 28, 5, 8, 9)
    c:box(GOLD[2], 29, 6, 6, 7)
    c:box(RED[2], 30, 7, 4, 5)
    c:box(GOLD[1], 31, 8, 2, 3)
  end)
end

-- Two balls on a rope, with the water around them.
local BALL = { ".####.", "#rRR3#", "#RRR3#", "#WWWw#", "#wwwg#", ".####." }
local BUOY_COLORS = { ["#"] = INK, r = { 255, 189, 165 }, R = { 239, 99, 74 }, ["3"] = { 189, 57, 57 }, W = WHITE,
  w = { 214, 222, 239 }, g = { 156, 165, 198 }, c = { 214, 239, 255 } }

local function buoys(isDown)
  return function()
    return Picture.draw(CELL, CELL, function(c)
      for i = 0, 1 do
        local x, y = isDown and 5 or 1 + i * 8, isDown and 1 + i * 8 or 5
        if isDown then c:box(INK, 7, y - 1, 1, 8) else c:box(INK, x - 1, 8, 8, 1) end
        c:stamp({ "cccccc" }, BUOY_COLORS, x, y + 6)
        c:stamp(BALL, BUOY_COLORS, x, y)
      end
    end)
  end
end
DragonHall.buoysAcross, DragonHall.buoysDown = buoys(false), buoys(true)

-- `things`: those of src/MapThings.lua.
function DragonHall.add(things)
  things.dragonHall = { cells = { 4, 3 }, high = 5, draw = DragonHall.outside }
  things.buoysAcross = { cells = { 1, 1 }, high = 1, draw = DragonHall.buoysAcross }
  things.buoysDown = { cells = { 1, 1 }, high = 1, draw = DragonHall.buoysDown }
  return things
end

return DragonHall
