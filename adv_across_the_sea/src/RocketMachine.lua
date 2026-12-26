-- What we draw for the hideout of TEAM ROCKET: the great transmitter that
-- drives POKéMON wild, and the statue of a cat with a camera in its eyes.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")

local RocketMachine = {}

local INK, WHITE = { 41, 41, 66 }, { 247, 247, 255 }
local STEEL = { { 222, 222, 239 }, { 181, 181, 206 }, { 140, 140, 173 }, { 99, 99, 132 }, { 74, 74, 107 } }
local RED = { { 255, 148, 132 }, { 222, 66, 74 }, { 148, 33, 57 } }
local GLASS = { { 33, 66, 74 }, { 49, 99, 99 }, { 115, 255, 181 } }
local LIGHTS = { { 255, 222, 74 }, { 115, 239, 148 }, { 255, 115, 99 }, { 115, 206, 255 } }
local CABLE = { { 90, 82, 107 }, { 57, 49, 74 } }
local WIDE, HIGH = 160, 96

-- A box of steel with the light on its left and its top.
local function panel(c, x, y, w, h, tones)
  c:box(INK, x, y, w, h)
  c:box(tones[2], x + 1, y + 1, w - 2, h - 2)
  c:box(tones[1], x + 1, y + 1, w - 2, 1)
  c:box(tones[1], x + 1, y + 1, 1, h - 2)
  c:box(tones[3], x + w - 3, y + 2, 2, h - 3)
  c:box(tones[3], x + 2, y + h - 3, w - 4, 2)
end

-- A screen with a wave on it.
local function screen(c, x, y, w, h, fast)
  c:box(INK, x, y, w, h)
  c:box(GLASS[1], x + 1, y + 1, w - 2, h - 2)
  for line = y + 3, y + h - 3, 4 do c:box(GLASS[2], x + 1, line, w - 2, 1) end
  local last
  for column = 0, w - 5 do
    local at = y + math.floor(h / 2 + math.sin(column * fast) * (h / 2 - 3) + 0.5)
    local from, to = math.min(last or at, at), math.max(last or at, at)
    c:box(GLASS[3], x + 2 + column, from, 1, to - from + 1)
    last = at
  end
end

local function lights(c, x, y, count, first)
  for i = 0, count - 1 do
    c:box(INK, x + i * 5, y, 4, 4)
    c:box(LIGHTS[(i * 3 + first) % 4 + 1], x + i * 5 + 1, y + 1, 2, 2)
  end
end

local function vents(c, x, y, w, count)
  for i = 0, count - 1 do
    c:box(STEEL[5], x, y + i * 3, w, 2)
    c:box(STEEL[1], x, y + i * 3 + 2, w, 1)
  end
end

local R = { "RRRRRR..", "RRRRRRR.", "RR...RR.", "RR...RR.", "RRRRRR..", "RRRRR...", "RR.RRR..", "RR..RRR.", "RR...RRR" }

-- The antenna: a mast with rings that grow smaller towards its red tip.
local function mast(c, x)
  c:box(INK, x - 3, 6, 8, 34)
  c:box(STEEL[2], x - 2, 7, 6, 33)
  c:box(STEEL[1], x - 1, 7, 1, 33)
  c:box(STEEL[3], x + 2, 7, 2, 33)
  for i, half in ipairs({ 8, 13, 18 }) do
    local y = 4 + i * 8
    c:box(INK, x - half, y, half * 2 + 2, 5)
    c:box(RED[2], x - half + 1, y + 1, half * 2, 3)
    c:box(RED[1], x - half + 1, y + 1, half * 2, 1)
    c:box(RED[3], x + half - 3, y + 2, 4, 2)
  end
  c:box(INK, x - 2, 1, 6, 6)
  c:box(RED[2], x - 1, 2, 4, 4)
  c:box(WHITE, x - 1, 2, 2, 2)
end

-- One of its two towers; `mirror` puts its lamps on the other side.
local function tower(c, x, mirror)
  panel(c, x, 18, 40, 66, STEEL)
  c:box(RED[2], x + 1, 20, 38, 3)
  c:box(RED[3], x + 1, 23, 38, 1)
  screen(c, x + 5, 28, 30, 18, mirror and 0.9 or 0.5)
  lights(c, x + 5, 49, 6, mirror and 2 or 0)
  vents(c, x + (mirror and 5 or 19), 57, 16, 5)
  panel(c, x + (mirror and 24 or 5), 56, 11, 16, RED)
  c:box(WHITE, x + (mirror and 27 or 8), 59, 2, 4)
end

-- Where the POKéMON are held, with its cables.
local function sockets(c)
  c:box(INK, 0, 82, WIDE, 14)
  c:box(STEEL[4], 1, 83, WIDE - 2, 5)
  c:box(STEEL[3], 1, 83, WIDE - 2, 1)
  c:box(STEEL[5], 1, 88, WIDE - 2, 7)
  for x = 8, WIDE - 16, 16 do
    c:box(CABLE[2], x - 2, 78, 5, 14)
    c:box(CABLE[1], x - 1, 78, 2, 14)
    c:box(LIGHTS[1], x + 4, 85, 3, 2)
  end
end

function RocketMachine.transmitter()
  return Picture.draw(WIDE, HIGH, function(c)
    mast(c, 79)
    panel(c, 40, 36, 80, 48, STEEL)
    tower(c, 0, false)
    tower(c, 120, true)
    screen(c, 46, 42, 68, 16, 0.32)
    c:box(INK, 68, 60, 24, 20)
    c:box(WHITE, 69, 61, 22, 18)
    c:stamp(R, { R = RED[2] }, 76, 65)
    lights(c, 46, 62, 4, 1)
    lights(c, 95, 62, 4, 3)
    vents(c, 46, 69, 19, 4)
    vents(c, 95, 69, 19, 4)
    sockets(c)
  end)
end

-- A cat that sits up straight, a cell wide.
local CAT = {
  "...##......##...", "..#YY#....#Yy#..", "..#YYY####YYy#..", "..#YYYYRRYYYy#..", "..#YYYYRRYYYy#..",
  "..#YeeYYYYeeo#..",
  "..#YerYYYYreo#..", "..#YYYYkkYYyo#..", "...#YYYYYYyo#...", "....#oyyyoo#....", ".....#YYyo#.....",
  "....#YYYyyo#....",
  "...#YYYYYyyo#...", "...#YYYYYyyo#...", "...#YyYYYyoo#...", "...#YyYYYyoo##..", "...#YyYyYyoo#y#.",
  "...#YyYyYyoo#Yo#",
  "...#YyYyYyoo##o#", "...#YYYyYYyo#oo#", "...############.", "..#WWWWWWwwwww#.", "..#sssssssssst#.",
  "..#sssssssssst#.",
  "..#ssrrrrrrsst#.", "..#ssssssssstt#.", "..#tttttttttttt#", "..##############",
}

function RocketMachine.cat()
  return Picture.draw(16, 32, function(c)
    c:stamp(CAT, { ["#"] = INK, Y = { 247, 222, 148 }, y = { 214, 173, 99 }, o = { 165, 115, 74 }, R = RED[2],
      e = { 74, 41, 41 }, r = RED[2], k = { 90, 57, 57 }, W = STEEL[1], w = STEEL[2], s = STEEL[3], t = STEEL[4] },
      0, 4)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function RocketMachine.add(pieces)
  pieces.transmitter = { draw = RocketMachine.transmitter, high = 6,
    solid = { "", "", "##########", "##########", "##########", "##########" } }
  pieces.catStatue = { draw = RocketMachine.cat, high = 2, solid = { ".", "#" } }
  return pieces
end

return RocketMachine
