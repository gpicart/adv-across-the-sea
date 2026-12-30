-- The ELECTRODE that feed the transmitter of TEAM ROCKET, never still: they
-- rock and scowl, and every so often the machine drains them: they shut their
-- eyes, grit their teeth, shake and throw sparks, and then catch their breath.
local ElectrodeArt = {}

local SIZE, TURNS = 32, 32 -- of a picture, and how many there are
local LEFT, TOP = 8, 8 -- where the ball begins: a wall covers the lower half of its cell
local FACE = 3 -- where its face does, inside the ball
local EYES, MOUTH = 5, 10 -- and the lines above them
local DRAINED, TIRED = 16, 27 -- the first turns of each thing it does; before them, it scowls
local BLINK = 7

local COLORS = {
  ["#"] = { 0, 0, 0 }, W = { 255, 255, 255 }, w = { 206, 206, 222 }, g = { 148, 148, 165 },
  ["1"] = { 115, 16, 33 }, ["2"] = { 181, 33, 49 }, ["3"] = { 230, 74, 58 }, ["4"] = { 255, 140, 107 },
  Y = { 255, 222, 66 }, y = { 255, 255, 189 }, o = { 239, 148, 33 },
}
-- Lit by its own sparks.
local LIT = { W = { 255, 255, 206 }, w = { 247, 222, 132 }, g = { 214, 165, 82 },
  ["2"] = { 214, 66, 49 }, ["3"] = { 255, 115, 74 }, ["4"] = { 255, 189, 115 } }
setmetatable(LIT, { __index = COLORS })

local BALL = {
  ".....######.....", "...##WWWWWW##...", "..#WWWWWWWWWw#..", ".#WWWWWWWWWWww#.",
  ".#WWWWWWWWWWww#.", "#WWWWWWWWWWWwwg#", "#WWWWWWWWWWWwwg#", "#WWWWWWWWWWwwwg#",
  "#34WWWWWWWWww32#", "#33444444433332#", "#33333333333322#", ".#333333333322#.",
  ".#333333333322#.", "..#2333333221#..", "...##222221##...", ".....######.....",
}

-- The eyes and the mouth, three lines of each.
local SCOWL = { { "##......##", "#W##..##W#", ".##....##." }, { "..######..", ".#W#WW#W#.", ".##....##." } }
local LIDS = { "..........", "###....###", ".........." }
local CLOSED = { LIDS, SCOWL[2] }
local STRAIN = { { "##......##", "..##..##..", "##......##" }, { ".########.", ".#W#WW#W#.", ".########." } }
local BREATH = { LIDS, { "....##....", "...#11#...", "....##...." } }

-- The sparks, in two moments: { column, line, drawing }.
local BOLT = { "..Y.", ".Yy.", "Yyyo", "..Yo", ".Yo.", ".o.." }
local LOB = { ".Y..", ".yY.", "oyyY", "oY..", ".oY.", "..o." }
local SPARKS = {
  { { 3, 5, BOLT }, { 25, 15, LOB } },
  { { 25, 4, LOB }, { 3, 16, BOLT } },
  { { 14, 1, BOLT }, { 2, 11, LOB }, { 26, 10, BOLT } },
}

local ROCKING = { 0, 1, 1, 1, 0, -1, -1, -1 } -- how far the face is turned, two turns each

local function faceAt(turn)
  if turn >= TIRED then return BREATH, 0 end
  if turn >= DRAINED then return STRAIN, 0 end
  return turn == BLINK and CLOSED or SCOWL, ROCKING[math.floor(turn / 2) % #ROCKING + 1]
end

local function drawBall(pixels, turn, top)
  local face, turned = faceAt(turn)
  local isDrained = turn >= DRAINED and turn < TIRED
  local colors = isDrained and turn % 4 < 2 and LIT or COLORS
  local x = LEFT + (isDrained and turn % 2 or 0)
  pixels:stamp(BALL, colors, x, top + TOP)
  pixels:stamp(face[1], colors, x + FACE + turned, top + TOP + EYES)
  pixels:stamp(face[2], colors, x + FACE + turned, top + TOP + MOUTH)
end

local function drawSparks(pixels, turn, top)
  if turn < DRAINED or turn >= TIRED or turn % 2 == 1 then return end
  for _, spark in ipairs(SPARKS[turn / 2 % #SPARKS + 1]) do
    pixels:stamp(spark[3], COLORS, spark[1], top + spark[2])
  end
end

-- As src/JohtoCast.lua has one: `draw` leaves all its turns, one under the other.
ElectrodeArt.electrode = { wide = true, colors = COLORS, turns = TURNS, draw = function(pixels)
  for turn = 0, TURNS - 1 do
    drawBall(pixels, turn, turn * SIZE)
    drawSparks(pixels, turn, turn * SIZE)
  end
end }

return ElectrodeArt
