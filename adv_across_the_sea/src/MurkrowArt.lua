-- PETREL's MURKROW, after a drawing made for it: on its perch it looks at who
-- comes in, blinks and turns its head to the side, and it flaps its wings
-- wherever it goes.  Seen from its left, as the engine asks.
local MurkrowArt = {}

local SIZE = 32 -- of a picture
local RESTS, FLAPS = 24, 4 -- how many there are of it on its perch, and in the air
local LEFT, TOP, HIGH = 8, 15, 4 -- where the bird begins, and how much higher it is in the air
local BLINKS = { [5] = true, [6] = true }
local ASIDE = { [13] = true, [14] = true, [15] = true, [16] = true, [17] = true, [18] = true }
local EYES = { { 3, "DD" }, { 10, "DD" } } -- where each eye begins, and the lid over it
local EYE_LINE = 7

local COLORS = {
  ["#"] = { 14, 14, 20 }, D = { 38, 44, 60 }, B = { 60, 76, 94 }, L = { 100, 120, 146 },
  Y = { 255, 206, 50 }, y = { 208, 148, 28 }, W = { 255, 255, 255 }, R = { 230, 34, 40 },
}

local FRONT = {
  ".......#.......", "...#..#L#..#...", "...#L##B##L#...", "..##BBBBBBB##..", "##BDBBBBBBBDB##",
  "#LBBLLLLLLLBBL#", ".#############.", "..#WR#DYD#RW#..", "..#DDyYYYyDD#..", ".#BDDDyYyDDDB#.",
  "#LBDBBDyDBBDBL#", "#BB#BLBBBLB#BB#", "#D##BBBLBBB##D#", ".#.#DBBBBBD#.#.", "....#Y###Y#....",
  "....#######....",
}

local SIDE = {
  ".......#.........", "...#..#L#.#......", "...#L#BB##B#.....", "..#LBBBBBBD#.....", "###BBBBBDDD###...",
  "#LLBBBBBBBBBL#...", ".############....", "..#WRDDBBD#......", ".#YYyDDBBD#......", "#YY##DBBBDD#.##..",
  "#y#.#BLBBBBD##LL#", ".#..#BBLBBDDRBBB#", "....#DBBBBBD#BLL#", ".....#DBBBD#.#BB#", "......#YY##...##.",
  ".....#####.......",
}
local BODY = 14 -- how many lines of its side are seen in the air
local BELLY = "......#####......" -- and what closes it below, with no feet

-- The wing on this side in each moment, from a line of the picture on.
local WINGS = {
  { 1, {
    ".........##..", ".......##LL#.", "......#LLBB#.", ".....#LLBBB#.", "....#LBBBBD#.", "...#LBBBBD#..",
    "...#BBBBD#...", "...#DBBD#....", "....####.....",
  } },
  { 8, {
    "....######...", "...#LLLLLL##.", "...#BBBBBBBL#", "...#DBBBBDD##", "....##DDD##..", "......###....",
  } },
  { 9, {
    "....###......", "...#LLL#.....", "...#BBBL#....", "...#DBBBL#...", "....#DBBBL#..", ".....#DBBB#..",
    "......#DDD#..", ".......###...",
  } },
}
local MOMENTS = { 1, 2, 3, 2 } -- which wing is seen in each picture of its flight
local RISES = { 0, 0, 1, 1 } -- and how much its body goes up as the wings go down
local SHOULDER = 5

local function perched(pixels, turn, top)
  pixels:stamp(ASIDE[turn] and SIDE or FRONT, COLORS, LEFT, top + TOP)
  if not BLINKS[turn] then return end
  for _, eye in ipairs(EYES) do pixels:stamp({ eye[2] }, COLORS, LEFT + eye[1], top + TOP + EYE_LINE) end
end

local function flying(pixels, moment, top)
  local wing, line = WINGS[MOMENTS[moment]], top + TOP - HIGH - RISES[moment]
  pixels:stamp({ unpack(SIDE, 1, BODY) }, COLORS, LEFT, line)
  pixels:stamp({ BELLY }, COLORS, LEFT, line + BODY)
  pixels:stamp(wing[2], COLORS, LEFT + SHOULDER, line + wing[1] - 1)
end

-- As src/JohtoCast.lua has one: `draw` leaves all its turns, one under the other.
MurkrowArt.murkrow = { wide = true, colors = COLORS, turns = RESTS + FLAPS, rests = RESTS, draw = function(pixels)
  for turn = 0, RESTS - 1 do perched(pixels, turn, turn * SIZE) end
  for moment = 1, FLAPS do flying(pixels, moment, (RESTS + moment - 1) * SIZE) end
end }

return MurkrowArt
