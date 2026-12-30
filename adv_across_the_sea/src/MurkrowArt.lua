-- PETREL's MURKROW: it blinks and turns its head on its perch, and flaps its
-- wings wherever it goes.  Seen from its left, as the engine asks.
local MurkrowArt = {}

local SIZE = 32 -- of a picture
local RESTS, FLAPS = 24, 4 -- how many there are of it on its perch, and in the air
local LEFT, TOP, HIGH = 8, 15, 4 -- where the bird begins, and how much higher it is in the air
local BLINKS = { [9] = true, [10] = true }
local PECKS = { [15] = true, [16] = true, [17] = true, [20] = true, [21] = true } -- it lowers its head
local EYE = { 4, 8 }
local HEAD = 10 -- how many lines of the bird are its head

local COLORS = {
  ["#"] = { 16, 16, 33 }, k = { 49, 57, 90 }, N = { 74, 82, 140 }, n = { 115, 132, 189 }, e = { 33, 41, 66 },
  W = { 255, 255, 255 }, R = { 206, 41, 49 }, Y = { 255, 206, 66 }, y = { 214, 140, 41 },
}

local BIRD = {
  "......##........", "....##kN##......", "...#NkNkN#......", "..#nNkkkN##.....",
  ".##kNNNNNk##....", "#kkkkkkkkkkk#...", ".####NNNNN###...", "...#N#NNNNN#....",
  "..##WRNNNNN#....", ".#YYY#NNNNkk#...", "#YyyyNNNNkkkk#..", ".####kNNkkeekk#.",
  "...#kkkkkeeekk#.", "....#kkkkkeek##.", ".....##kkkk#....", "......#y#y#.....",
}

-- The wing on this side in each moment, from a line of the picture on.
local WINGS = {
  { 1, { "........##..", "......##nn#.", ".....#nNNn#.", "....#nNNNk#.", "...#nNNNkk#.", "..#kNNNkk#..",
    "..#kNNNk#...", "..#kkkk#....", "...####....." } },
  { 9, { "...######...", "..#nnnnnn##.", "..#kNNNNNNn#", "..#kkNNkkk##", "...##kk###..", ".....##....." } },
  { 12, { "...###......", "..#nnn#.....", "..#kNNn#....", "..#kNNNn#...", "...#kNNNn#..", "....#kNNN#..",
    ".....#kkk#..", "......###..." } },
}
local MOMENTS = { 1, 2, 3, 2 } -- which wing is seen in each picture of its flight
local RISES = { 0, 0, 1, 1 } -- and how much its body goes up as the wings go down
local SHOULDER = 6

local function perched(pixels, turn, top)
  local down = PECKS[turn] and 1 or 0
  for line, row in ipairs(BIRD) do
    if line > HEAD then pixels:stamp({ row }, COLORS, LEFT, top + TOP + line - 1) end
  end
  for line = 1, HEAD do pixels:stamp({ BIRD[line] }, COLORS, LEFT, top + TOP + line - 1 + down) end
  if BLINKS[turn] then pixels:stamp({ "NN" }, COLORS, LEFT + EYE[1], top + TOP + EYE[2]) end
end

local function flying(pixels, moment, top)
  local wing, up = WINGS[MOMENTS[moment]], HIGH + RISES[moment]
  pixels:stamp({ unpack(BIRD, 1, #BIRD - 1) }, COLORS, LEFT, top + TOP - up)
  pixels:stamp(wing[2], COLORS, LEFT + SHOULDER, top + TOP - up + wing[1] - 1)
end

-- As src/JohtoCast.lua has one: `draw` leaves all its turns, one under the other.
MurkrowArt.murkrow = { wide = true, colors = COLORS, turns = RESTS + FLAPS, rests = RESTS, draw = function(pixels)
  for turn = 0, RESTS - 1 do perched(pixels, turn, turn * SIZE) end
  for moment = 1, FLAPS do flying(pixels, moment, (RESTS + moment - 1) * SIZE) end
end }

return MurkrowArt
