-- The DRAGON'S DEN: the shrine in the middle of its lake, from outside and
-- from inside, and the buoys that show how far one may swim.  Drawn with the
-- pieces of src/OldParts.lua.
local folder = (...):gsub("[^.]+$", "")
local DeepRoof = require(folder .. "DeepRoof")
local OldParts = require(folder .. "OldParts")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local DragonHall = {}

local CELL = 16
local INK, WHITE = Parts.INK, Parts.WHITE
local GOLD, RED, STONE, TIMBER = OldParts.GOLD, OldParts.RED, OldParts.STONE, OldParts.TIMBER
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

local CLOTH = { { 90, 123, 206 }, { 66, 90, 173 }, { 49, 66, 140 }, { 33, 41, 99 } }
local FLOOR = { { 156, 181, 222 }, { 132, 156, 206 }, { 115, 140, 189 }, { 90, 107, 165 } }
local SCALE = { { 189, 222, 247 }, { 123, 173, 222 }, { 82, 123, 189 }, { 57, 82, 148 } }

-- Curtains in folds over the wall, tied back from what is behind them.
local function curtains(c)
  for x = 0, 159 do
    local fold = x % 10
    local tone = CLOTH[fold < 2 and 1 or fold < 6 and 2 or fold < 8 and 3 or 4]
    c:box(tone, x, 0, 1, 30)
  end
  for x = 0, 159 do
    local low = 5 + math.floor(math.abs(math.sin(x * math.pi / 20)) * 4 + 0.5)
    c:box(GOLD[2], x, 0, 1, low - 2)
    c:box(GOLD[1], x, 1, 1, 1)
    c:box({ 156, 99, 49 }, x, low - 2, 1, 1)
    c:box(INK, x, low - 1, 1, 1)
  end
  c:box(CLOTH[4], 0, 28, 160, 3)
  c:box(INK, 0, 31, 160, 1)
end

-- Boards that go down, with a carpet from the door to the table.
local function boards(c)
  for y = 32, 159 do
    for x = 0, 159 do
      local across, plank = x % 16, math.floor(x / 16)
      local joint = (y + plank * 23) % 64
      local grain = Pixels.chance(x, math.floor(y / 9), 6) > 0.87
      local tone = (across == 15 or joint == 0) and FLOOR[4] or across == 0 and FLOOR[1]
      c:dot(tone or grain and FLOOR[3] or FLOOR[2], x, y)
    end
  end
  c:box(CLOTH[4], 0, 32, 160, 3)
end

local CARPET = { { 239, 115, 99 }, { 206, 66, 74 }, { 156, 41, 66 } }
local function carpet(c)
  c:box(INK, 64, 64, 32, 96)
  c:box(CARPET[2], 65, 64, 30, 96)
  for _, x in ipairs({ 67, 91 }) do
    c:box(GOLD[2], x, 64, 2, 96)
    c:box(GOLD[1], x, 64, 1, 96)
  end
  c:box(CARPET[1], 70, 64, 1, 96)
  c:box(CARPET[3], 89, 64, 1, 96)
  for y = 70, 150, 16 do
    for i = 0, 3 do
      c:box(CARPET[3], 80 - i, y + i, i * 2 + 1, 1)
      c:box(CARPET[3], 80 - i, y + 6 - i, i * 2 + 1, 1)
    end
  end
end

-- A dragon that climbs a pillar: `x` its middle; the other one is its mirror.
local function serpent(c, x, turn)
  c:box(INK, x - 13, 36, 26, 124)
  c:box(CLOTH[4], x - 12, 37, 24, 123)
  c:box(CLOTH[3], x - 11, 37, 22, 123)
  for y = 54, 156 do
    local middle = x + turn * math.sin((y - 54) / 9.5) * 6
    local half = math.max(1, math.min(5, (160 - y) / 6))
    for column = -half - 1, half + 1 do
      local light = column * turn / half
      local tone = math.abs(column) > half and INK or light < -0.4 and SCALE[1] or light < 0.5 and SCALE[2] or SCALE[3]
      if tone ~= INK and (y + math.floor(math.abs(column))) % 5 == 0 then tone = SCALE[4] end
      c:dot(tone, middle + column, y)
    end
  end
end

-- Seen from the front, with horns and whiskers.
local FACE = {
  "#...............#", "##..#.......#..##", ".#G##.......##G#.", ".#GG#.#####.#GG#.", "..#GG#aAAAa#GG#..",
  "...###AAAAA###...", "..#AAAAAAAAAAA#..", ".#AArr#AAA#rrAA#.", ".#AAr##AAA##rAA#.", "..#bAAAAAAAAAb#..",
  "...#bAAAAAAAb#...", "...#bA#AAA#Ab#...", "..W#bAAAAAAAb#W..", ".W.#W#W###W#W#.W.", "W...#bbbbbbb#...W",
  ".....#######.....",
}

local function face(c, x, y)
  c:stamp(FACE, { ["#"] = INK, G = GOLD[1], a = SCALE[1], A = SCALE[2], b = SCALE[3], r = RED[3], W = WHITE }, x - 8, y)
end

-- A low table with offerings: BERRIES, a dragon's fang and incense.  It is a
-- piece of its own, so that the upper part of it is over who sits behind.
function DragonHall.altar()
  return Picture.draw(64, 32, function(c)
    c:box(INK, 12, 12, 40, 20)
    c:box(TIMBER[1], 13, 13, 38, 6)
    c:box({ 206, 165, 115 }, 13, 13, 38, 1)
    c:box(TIMBER[2], 13, 19, 38, 8)
    c:box(TIMBER[3], 13, 27, 38, 4)
    for x = 18, 44, 13 do
      c:box(GOLD[2], x, 21, 4, 4)
      c:box(GOLD[1], x, 21, 4, 1)
    end
    for _, x in ipairs({ 14, 44 }) do
      c:box(INK, x, 7, 6, 9)
      c:box(GOLD[2], x + 1, 10, 4, 5)
      c:box(GOLD[1], x + 1, 10, 1, 5)
      c:box(RED[1], x + 2, 8, 2, 2)
    end
    c:box(INK, 22, 9, 10, 6)
    c:box({ 247, 247, 231 }, 23, 10, 8, 3)
    c:box({ 206, 206, 189 }, 23, 13, 8, 1)
  end)
end

-- A round cushion for who sits there all day.
local function cushion(c, x, y)
  for line = -6, 6 do
    local half = math.floor(7.6 * math.sqrt(1 - (line / 7) ^ 2) + 0.5)
    for column = -half, half do
      local rim = math.abs(column) == half or math.abs(line) == 6
      local tone = line < -2 and WHITE or line < 3 and { 222, 222, 239 } or { 181, 181, 214 }
      c:dot(rim and INK or tone, x + column, y + line)
    end
  end
  c:box(GOLD[2], x - 1, y - 1, 3, 2)
end

function DragonHall.inside()
  return Picture.draw(160, 160, function(c)
    curtains(c)
    boards(c)
    carpet(c)
    serpent(c, 16, 1)
    serpent(c, 143, -1)
    face(c, 16, 40)
    face(c, 143, 40)
    face(c, 48, 9)
    face(c, 112, 9)
    cushion(c, 40, 88)
    cushion(c, 120, 88)
  end)
end

-- What each cell of it does: walls and what is on them; then the table's.
DragonHall.SOLID = { "##########", "##########", "##......##", "##......##", "##......##", "##......##", "##......##",
  "##......##", "##......##", "##......##" }
DragonHall.ALTAR_SOLID = { "....", "#cc#" }

-- `things`: those of src/MapThings.lua.
function DragonHall.add(things)
  things.dragonHall = { cells = { 4, 3 }, high = 5, draw = DragonHall.outside }
  things.buoysAcross = { cells = { 1, 1 }, high = 1, draw = DragonHall.buoysAcross }
  things.buoysDown = { cells = { 1, 1 }, high = 1, draw = DragonHall.buoysDown }
  return things
end

return DragonHall
