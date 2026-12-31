-- What stands in the hall of the DRAGON'S DEN's shrine (src/ShrineHall.lua):
-- two dragons of silver on their plinths, the lamps, whose light never keeps
-- still, a post and a carved chest in each corner, and the mat before the door.
local folder = (...):gsub("[^.]+$", "")
local GymRoom = require(folder .. "GymRoom")
local ShrineHall = require(folder .. "ShrineHall")
local Tones = require(folder .. "ShrineTones")

local ShrineThings = {}

local INK, GOLD, RED, WOOD, WHITE = Tones.INK, Tones.GOLD, Tones.RED, Tones.WOOD, Tones.WHITE
local METAL = Tones.SILVER

local function painted(wide, high, draw)
  local c = GymRoom.new({ wide = wide, high = high })
  draw(c)
  return { width = wide, height = high, pixels = c.pixels }
end

local STATUE = {
  "......#......#......",
  ".....#W#....#W#.....",
  ".....#Wa#..#aW#.....",
  "#.....#ab##ba#.....#",
  "W#....#bWaaWb#....#W",
  "aW#..#WaWWWWaW#..#Wa",
  "bab#.##kkWWkk##.#bab",
  "cbab#.#aWaaWa#.#babc",
  "cbaab##baWWab##baabc",
  "#cbab#cW#WW#Wc#babc#",
  ".#cbb#cbW##Wbc#bbc#.",
  "..#cb##WbbbbW##bc#..",
  "...#c#a#WWWW#a#c#...",
  "....##aa#bb#aa##....",
  ".....#aWabbaWa#.....",
  "....#WabaWWabaW#....",
  "....#aab#ab#baa#....",
  "....#bb#cbbc#bb#....",
  "..################..",
  "..#aaaaaaaaaaaaab#..",
  "..#abbbbbbbbbbbbc#..",
  "..#cccccccccccccd#..",
  "...##############...",
  "...#abbbbbbbbbbc#...",
  "...#ab########bc#...",
  "...#ab#gggggg#bc#...",
  "...#ab#ghhhhg#bc#...",
  "...#ab#gggggg#bc#...",
  "...#ab########bc#...",
  "...#bbbbbbbbbbbc#...",
  "..################..",
  "..#aaaaaaaaaaaabc#..",
  "..#bccccccccccccd#..",
  "..################..",
}
local SILVER = { ["#"] = INK, W = WHITE, a = METAL[2], b = METAL[3], c = METAL[4], d = METAL[4], k = RED[3],
  g = GOLD[2], h = GOLD[1] }

function ShrineThings.statue()
  return painted(48, 48, function(c)
    c:stamp(STATUE, SILVER, 14, 11)
  end)
end

-- The bowl on three claws, and a foot as round as a wheel.
local LAMP = {
  "##............##",
  "#a#..........#b#",
  ".#a#........#b#.",
  ".#ab#......#bc#.",
  "..#ab######bc#..",
  "..##aabbbbcc##..",
  "...###bbbc###...",
  ".....#abc#......",
  ".....#abc#......",
  "....##abc##.....",
  "...#aabbbcc#....",
  "....##abc##.....",
  ".....#abc#......",
  ".....#abc#......",
  "...###abc###....",
  "..#aaabbbccc#...",
  ".#aabbbbbbccc#..",
  ".#cbbbbbbbccd#..",
  "..#ccccccddd#...",
  "...#########....",
}
local BRONZE = { ["#"] = INK, a = GOLD[1], b = GOLD[2], c = GOLD[3], d = GOLD[3] }

-- Its fire: "o" the edge, "y" the flame, "w" its heart.
local FLAMES = {
  { "...o....", "..oo.o..", "..oyoo..", ".ooyyoo.", ".oyyyyo.",
    "ooywwyoo", "oywwwwyo", "oywwwwyo", ".oywwyo.", "..oooo.." },
  { "....o...", ".o.oo...", ".ooyo...", ".oyyoo..", ".oyyyoo.",
    "ooywyyo.", "oywwwyoo", "oywwwwyo", ".oywwyo.", "..oooo.." },
  { "........", "...oo...", "..oyyo..", ".oyyyoo.", ".oyyyyo.",
    "ooywwyo.", "oywwwwyo", "oywwwwyo", ".oywwyo.", "..oooo.." },
  { "...o....", "...oo.o.", "...oyoo.", "..ooyyo.", ".ooyyyo.",
    ".oyywyoo", "ooywwwyo", "oywwwwyo", ".oywwyo.", "..oooo.." },
}
local FIRE = { o = RED[1], y = GOLD[1], w = WHITE }
local FRAMES = 16

function ShrineThings.lamp(frame)
  local step = math.floor((frame or 0) / 2) % #FLAMES + 1
  return painted(16, 32, function(c)
    c:stamp(LAMP, BRONZE, 0, 10)
    c:stamp(FLAMES[step], FIRE, 4, 5)
  end)
end

local POST = {
  ".....##.....",
  "....#gg#....",
  "...#ggoo#...",
  "..#gggooq#..",
  "..#ggoooq#..",
  "...#oooq#...",
  "..########..",
  ".#ggooooqq#.",
  "############",
}
local CHEST = {
  "##############",
  "#aaaaaaaaaaab#",
  "#abbbbbbbbbbc#",
  "##############",
  "#abbbbbbbbbbc#",
  "#ab########bc#",
  "#ab#ccaacc#bc#",
  "#ab#cagoac#bc#",
  "#ab#caooac#bc#",
  "#ab#ccaacc#bc#",
  "#ab########bc#",
  "#bccccccccccd#",
  "##############",
  "##ab######cd##",
  ".####....####.",
}
local LETTERS = { ["#"] = INK, a = WOOD[2], b = WOOD[3], c = WOOD[4], d = WOOD[5], g = GOLD[1], o = GOLD[2],
  q = GOLD[3] }

-- A red post with a band of silver and a knob of gold, and the chest by it.
local function corner(c)
  c:boxes({ { INK, 0, 8, 12, 40 }, { RED[2], 1, 9, 10, 38 }, { RED[1], 2, 9, 2, 38 }, { RED[3], 9, 9, 2, 38 },
    { INK, 0, 18, 12, 17 }, { METAL[3], 1, 19, 10, 15 }, { WHITE, 2, 19, 2, 15 }, { METAL[4], 9, 19, 2, 15 } }, 1)
  c:stamp(POST, LETTERS, 1, 0)
  c:stamp(CHEST, LETTERS, 14, 32)
end

function ShrineThings.cornerLeft() return painted(32, 48, corner) end

function ShrineThings.cornerRight()
  return painted(32, 48, function(c)
    corner(setmetatable({ dot = function(_, tone, x, y) c:dot(tone, 31 - x, y) end }, { __index = c }))
  end)
end

-- The day outside on the last boards, and the mat, half of it out of the room.
function ShrineThings.doorMat()
  return painted(48, 32, function(c)
    c:boxes({ { Tones.LIT[2], 6, 6, 36, 10 }, { Tones.LIT[1], 9, 8, 30, 8 } })
    c:boxes({ { INK, 0, 0, 28, 14 }, { Tones.LIT[2], 1, 1, 26, 12 }, { RED[3], 3, 3, 22, 8 }, { RED[2], 3, 3, 22, 7 },
      { RED[1], 4, 4, 20, 1 } }, 10, 10)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function ShrineThings.add(pieces)
  pieces.shrineHall = { draw = ShrineHall.picture, high = 11, flat = true, solid = ShrineHall.SOLID }
  pieces.silverDragon = { draw = ShrineThings.statue, high = 3, flat = true, solid = { "...", "...", ".#." } }
  pieces.shrineLamp = { draw = ShrineThings.lamp, high = 2, frames = FRAMES, solid = { ".", "#" } }
  pieces.shrineCornerLeft = { draw = ShrineThings.cornerLeft, high = 3, flat = true }
  pieces.shrineCornerRight = { draw = ShrineThings.cornerRight, high = 3, flat = true }
  pieces.shrineMat = { draw = ShrineThings.doorMat, high = 2, flat = true }
  return pieces
end

return ShrineThings
