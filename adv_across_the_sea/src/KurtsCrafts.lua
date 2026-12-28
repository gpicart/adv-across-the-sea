-- What KURT makes and what he makes it of, small: BALLS with the colours of
-- src/KurtBallArt.lua, APRICORNS, and a BALL in each step of its making.
local folder = (...):gsub("[^.]+$", "")
local Apricorns = require(folder .. "Apricorns")
local Art = require(folder .. "KurtBallArt")
local KurtBalls = require(folder .. "KurtBalls")
local Tones = require(folder .. "KurtsTones")

local KurtsCrafts = { COUNT = #Apricorns.LIST }

local INK, WOOD, STEEL = Tones.INK, Tones.WOOD, Tones.STEEL
local WHITE, GRAY = { 255, 255, 255 }, { 198, 206, 222 }

local BALL = {
  "...ooooo...", "..ohhmmdo..", ".ohwhmmmdo.", "ohwhmmmmmdo", "ommmooommdo", "ooooowooooo",
  "owwwooowwso", "owwwwwwwsso", ".owwwwwsso.", "..owwssso..", "...ooooo...",
}
-- What tells one from another, over its shell: `1` and `2` are its own.
local MARKS = {
  ["LEVEL BALL"] = { { "2.....2", ".2...2.", "..1.1.." }, { 74, 66, 74 }, { 231, 66, 58 } },
  ["LURE BALL"] = { { "..1.1..", ".12121.", "..111.." }, { 239, 82, 99 }, { 255, 222, 90 } },
  ["MOON BALL"] = { { "..11...", "....1..", "..11..." }, { 255, 222, 90 } },
  ["FRIEND BALL"] = { { "..1....", ".....1.", ".1....." }, { 239, 90, 66 } },
  ["LOVE BALL"] = { { "..1.1..", "..111..", "...1..." }, { 255, 231, 247 } },
  ["FAST BALL"] = { { "...11..", "..111..", "...1..." }, { 255, 239, 99 } },
  ["HEAVY BALL"] = { { ".2...2.", ".......", "...1..." }, { 156, 198, 255 }, { 82, 132, 222 } },
}

-- The BALL number `kind` of src/KurtBalls.lua, eleven pixels wide.
function KurtsCrafts.ball(c, kind, x, y)
  local id = KurtBalls.LIST[kind].id
  local shell, mark = Art[id].shell, MARKS[id]
  c:stamp(BALL, { o = INK, h = shell[3], m = shell[1], d = shell[2], w = WHITE, s = GRAY }, x, y)
  c:stamp(mark[1], { ["1"] = mark[2], ["2"] = mark[3] }, x + 2, y + 1)
end

local FRUIT = {
  "...nN....", "..oNnoo..", ".ohmmmdo.", "ohwhmmmdo", "ohhmmmddo", "ommmmmddo", ".ommmddo.", "..ooooo..",
}

local function fruitColors(kind)
  local one = Apricorns.LIST[kind]
  return { o = INK, m = one.m, d = one.d, h = one.h, w = WHITE, n = WOOD[2], N = WOOD[4] }
end

-- An APRICORN of a colour of src/Apricorns.lua, nine pixels wide.
function KurtsCrafts.apricorn(c, kind, x, y) c:stamp(FRUIT, fruitColors(kind), x, y) end

local HALF = { ".ooooooo.", "ohmmmmmdo", "omkkkkkmo", "omkWWwkmo", ".omkkkmo.", "..ooooo.." }

-- Half of one, hollow.
function KurtsCrafts.half(c, kind, x, y)
  local colors = fruitColors(kind)
  colors.k, colors.W, colors.w = WOOD[4], WOOD[2], WOOD[3]
  c:stamp(HALF, colors, x, y)
end

local LID = { "...ooooo...", "..ohhmmdo..", ".ohwhmmmdo.", ".ohmmmmmdo.", ".okkkkkkko.", "..ooooooo.." }
local CUP = { "..ooooooo..", ".oSkkkkkSo.", ".oskkkkkso.", ".owsssssgo.", ".owwwwwsgo.", "..owwssgo..", "...ooooo..." }

-- The two halves of a BALL side by side, still without its button.
function KurtsCrafts.openBall(c, kind, x, y)
  local shell = Art[KurtBalls.LIST[kind].id].shell
  local colors = { o = INK, h = shell[3], m = shell[1], d = shell[2], k = STEEL[4], S = STEEL[1], s = STEEL[2],
    g = STEEL[3], w = WHITE }
  c:stamp(CUP, colors, x, y)
  c:stamp(LID, colors, x + 10, y + 1)
end

-- APRICORNS that dry on a string, from the beam down: `kinds`, one by one.
function KurtsCrafts.string(c, kinds, x, y)
  c:box(Tones.STRAW[4], x + 4, y, 1, #kinds * 9)
  for i, kind in ipairs(kinds) do KurtsCrafts.apricorn(c, kind, x, y + 2 + (i - 1) * 8) end
end

return KurtsCrafts
