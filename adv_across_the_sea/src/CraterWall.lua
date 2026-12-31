-- The walls of Blackthorn City's GYM (src/CraterFloor.lua): the rock at its
-- sides, with fire that runs down it, and at its end a wall with banners,
-- torches and the picture of a dragon with its wings open.
local folder = (...):gsub("[^.]+$", "")
local GymRoom = require(folder .. "GymRoom")

local CraterWall = {}

local CELL, HIGH = 16, 48
local INK, GOLD = { 49, 41, 66 }, GymRoom.GOLD
local BRICK = { { 132, 123, 165 }, { 107, 99, 140 }, { 82, 74, 115 }, { 90, 82, 123 } }
local ROCK = { a = { 173, 115, 115 }, b = { 148, 90, 99 }, c = { 115, 66, 82 }, d = { 74, 41, 66 } }
local ROUGH = { "aaaaaaabbaaaaabc", "abaaabbbbaaabbbc", "bbbabbbccbabbbcc", "bbbbbbccdbbbbccd", "cbbbccddacbbccda",
  "dcccddaaaacccdaa", "addddaaabaadddab", "aaaaaabbbbaaaabb", "aaabbaaaaaaabaaa", "aabbbbaaabbabbba",
  "abbbbcbabbbbbbcb", "bbbbccdbbbbbbccd", "cbbccddacbbbccda", "dccddaaaadcccdaa", "addaaabaaaddaaba",
  "aaaaabbbaaaaabbb" }

local function rock(c)
  c:cells("R", function(x, _, left, top)
    c:stamp(ROUGH, ROCK, left, top)
    c:box(INK, left + (x == 0 and 15 or 0), top, 1, CELL)
  end)
end

-- Where the fire comes out of the rock: the cell, and its rows.
local STREAMS = { { 0, { 4, 9, 14 } }, { 25, { 6, 11, 16 } } }

local function streams(c, tones)
  for _, side in ipairs(STREAMS) do
    for _, row in ipairs(side[2]) do
      for i = 0, 29 do
        local sway = 2 * math.sin(i / 4 + row)
        local x = side[1] * CELL + 5 + (sway < 0 and math.ceil(sway) or math.floor(sway))
        local wide = i < 24 and 4 or 6
        c:boxes({ { tones.shore, -1, 0, wide + 2, 1 }, { tones[2], 0, 0, wide, 1 }, { tones.bright, 1, 0, 1, 1 } },
          x, row * CELL + i)
      end
    end
  end
end

local function bricks(c)
  local wide = c.width
  c:boxes({ { BRICK[2], 0, 0, wide, HIGH }, { BRICK[4], 0, 0, wide, 3 }, { GOLD[2], 0, 3, wide, 3 },
    { GOLD[3], 0, 6, wide, 1 } })
  for row = 1, 4 do
    for x = -CELL, wide - 1, 32 do
      c:boxes({ { BRICK[1], 1, 1, 30, 1 }, { BRICK[3], 0, 7, 32, 1 }, { BRICK[3], 0, 0, 1, 8 } }, x + row % 2 * 16,
        row * 8)
    end
  end
  c:boxes({ { GOLD[2], 0, 40, wide, 3 }, { GOLD[3], 0, 43, wide, 1 }, { BRICK[3], 0, 44, wide, 3 },
    { INK, 0, 47, wide, 1 } })
end

local BANNER = { "kkkkkkkkkkkk", "kGGGGGGGGGGk", "krrrrrrrrrRk", "krrGGGGrrrRk", "krrrrrGGrrRk", "krrrrrGGrrRk",
  "krrrrGGrrrRk", "krrrGGrrrrRk", "krrrGGrrrrRk", "krrrrGGGGrRk", "krrrrrrrrrRk", "krrrrrrrrrRk", "krrkrrrkrrRk",
  ".kk.kkk.kkk." }
local TORCH = { "....y....", "...yy....", "..yoyy...", "..yooyy..", ".yooooy..", ".yowwoy..", ".yowwoo..",
  "..ooooo..", ".kSSSSSk.", "..kSSSk..", "...kSk...", "...kSk...", "....k...." }

local function hangings(c)
  for _, x in ipairs({ 20, 100, 304, 384 }) do
    c:stamp(BANNER, { k = INK, G = GOLD[2], r = { 206, 66, 74 }, R = { 148, 41, 66 } }, x, 14)
  end
  for _, x in ipairs({ 68, 138, 286, 348 }) do
    c:stamp(TORCH,
      { k = INK, S = { 148, 132, 165 }, y = { 255, 148, 66 }, o = { 255, 206, 90 }, w = { 255, 255, 231 } },
      x, 13)
  end
end

-- The right half of the dragon, and its left as in a mirror.
local DRAGON = {
  ".......k.........kk........kkkkkkkkkkkk..................",
  "......kG........kcckkkkkkkkggggggggggggkkkkk.............",
  ".....kGb.......GkckkgggggggPPPPPPPPPPPPgggggkkkkk........",
  "....kGbk......GGkkGGGkkkGGGGGGGGGGGGGPPPPPPPgggggkkkkk...",
  "kkkkGbk......GGgGGGGkGGpkkkkkkkkkkkkkGGGGGGGGGGGGgggggkkk",
  "gGGGbkk.....GggGGqGkGkkGGppppppppppppkkkkkkkkkkkkkGGGGggg",
  "gGGGGkbk...GgGGGpqkGkGpkkGGpppppppppppppppppppppqqkkkkkkk",
  "gGGgGGGk..GgGGGppqPGpkGppkkGGpppppppppppppppppppppppk....",
  "gGkrwGk.kGgGGGPppqPGppkGpppkkGGppppppppppppppppppppkp....",
  "gGrrGGkkGgGGGPPppqPkGppkGppppkkGGppppppppppppppppppk.....",
  "ggGGGkkGgGGGkPpppqPPGpppkGpppppkkGGpppppppppppppppkp.....",
  "gggGk.kGgGGkPPpppqpPGpppqkGppppppkkGGpppppppppppppk......",
  "ggkGkkGgGGkPPPpppqpPkGpppqkGpppppppkkGGppppppppppkp......",
  "gggbkGgGGkPPPppppqpPPGppppqGpppppppppkkGGppppppppkp......",
  "bbwkkgGGGkPPPppppqpPPkGppppkGppppppppppkkGGppppppk.......",
  "kkkGGkGGkPPPpppppqpPPPGpppppkGpppppppppppkkGGkppkp.......",
  "yyyGGGkkPPPPpppppqpPPPGppppppkGpppppppppppkkkGGkk........",
  "yyyyyyGkPPPPpppppqpPPPkGpppppqkGpppppppppk...kkGG........",
  "yyyyyyGGbPPppppppqpPPPPGppppppqkGppppppkk......kk........",
  "yybbbbGGbPPppppppqpPPPPGpppppppqkGppppkpp................",
  "bbyyyyGGbPPppppppqPPPPPkGppppppkkkGpppkp.................",
  "yyyyyyGGbkpppppkkkkkkPPPGpppppk...kGppk..................",
  "yyyyyyGGbkkppkk......kPPkGppkk.....kGkp..................",
  "yybbbbkkbgGkk.........kPPGpkp.......kG...................",
  "bbyyyyGgbggGGk.........kPGpk.........k...................",
  "yyyyyyggbgggGk..........kkGp.............................",
  "yyyyyyggbgggGGk...........G..............................",
  "yybbbbggbgggGGk...........k..............................",
  "bbyyyyGgbggGGGk..........................................",
  "yyyyyyGGggGGGGk..........................................",
  "yyyyyGGGGGGGGGk..........................................",
  "yybbbbGGGGGGGk...........................................",
  "bbyyGkkkkkkkkkkk.........................................",
  "yyyykkGGGGGGGGGk.........................................",
  "kkk..kGcGGcGGcGk.........................................",
  ".....kkckkckkckk.........................................",
  ".......c..c..c...........................................",
}
local PAINT = { k = { 66, 33, 49 }, g = GOLD[1], G = GOLD[2], b = GOLD[3], p = { 231, 90, 90 }, P = { 189, 57, 74 },
  q = { 132, 41, 66 }, c = { 255, 247, 222 }, y = { 255, 239, 181 }, r = { 255, 82, 66 }, w = { 255, 255, 255 } }
local FRAME = { x = 152, y = 1, w = 128, h = 45 }

local function picture(c)
  local w, h = FRAME.w, FRAME.h
  c:boxes({ { INK, 0, 0, w, h }, { GOLD[2], 1, 1, w - 2, h - 2 }, { GOLD[1], 1, 1, w - 2, 1 },
    { GOLD[3], 1, h - 2, w - 2, 1 }, { INK, 3, 3, w - 6, h - 6 }, { { 57, 82, 156 }, 4, 4, w - 8, h - 8 },
    { { 41, 57, 115 }, 4, 4, w - 8, 2 } }, FRAME.x, FRAME.y)
  for x = 160, 268, 12 do
    c:dot({ 99, 140, 206 }, x, 9 + math.floor(x / 12) % 2 * 28)
    c:dot({ 99, 140, 206 }, x + 6, 23)
  end
  local middle = FRAME.x + w / 2
  c:stamp(DRAGON, PAINT, middle, 5)
  c:placed(DRAGON, PAINT, middle - #DRAGON[1], 5, true)
end

-- `tones`: those of the lava (src/CraterFloor.lua).
function CraterWall.draw(c, tones)
  rock(c)
  streams(c, tones)
  bricks(c)
  hangings(c)
  picture(c)
  c:shade(CELL, HIGH, c.width - 32, 5, { 0.78, 0.72, 0.72 })
  c:box(INK, 0, c.height - 17, c.width, 1)
  c:box(GymRoom.BLACK, 0, c.height - 16, c.width, 16)
end

return CraterWall
