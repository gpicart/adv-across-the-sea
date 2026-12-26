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
local WIDE, HIGH = 96, 112
local CELL = 16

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
  panel(c, x, 24, 28, 76, STEEL)
  c:box(RED[2], x + 1, 26, 26, 3)
  c:box(RED[3], x + 1, 29, 26, 1)
  screen(c, x + 4, 34, 20, 16, mirror and 0.9 or 0.5)
  lights(c, x + 4, 53, 4, mirror and 2 or 0)
  vents(c, x + (mirror and 4 or 13), 62, 11, 6)
  panel(c, x + (mirror and 16 or 4), 61, 8, 18, RED)
  c:box(WHITE, x + (mirror and 18 or 6), 64, 2, 5)
  lights(c, x + 4, 84, 4, mirror and 1 or 3)
end

-- What it stands on, with the ends of its cables.
local function base(c)
  c:box(INK, 0, 96, WIDE, 16)
  c:box(STEEL[4], 1, 97, WIDE - 2, 6)
  c:box(STEEL[3], 1, 97, WIDE - 2, 1)
  c:box(STEEL[5], 1, 103, WIDE - 2, 8)
  for x = 8, WIDE - 16, 16 do
    c:box(CABLE[2], x - 2, 92, 5, 15)
    c:box(CABLE[1], x - 1, 92, 2, 15)
    c:box(LIGHTS[1], x + 4, 99, 3, 2)
  end
end

function RocketMachine.transmitter()
  return Picture.draw(WIDE, HIGH, function(c)
    mast(c, 47)
    panel(c, 26, 38, 44, 60, STEEL)
    tower(c, 0, false)
    tower(c, 68, true)
    screen(c, 30, 43, 36, 15, 0.32)
    c:box(INK, 36, 61, 24, 20)
    c:box(WHITE, 37, 62, 22, 18)
    c:stamp(R, { R = RED[2] }, 44, 66)
    lights(c, 33, 84, 6, 1)
    vents(c, 31, 90, 34, 2)
    base(c)
  end)
end

-- What takes to it the power of the ELECTRODE: thick red cables on the floor.
local function cables()
  return Picture.draw(CELL * 4, CELL, function(c)
    for line = 0, 2 do
      local y = 1 + line * 5
      c:box(INK, 0, y, CELL * 4, 5)
      c:box(RED[2], 0, y + 1, CELL * 4, 2)
      c:box(RED[3], 0, y + 3, CELL * 4, 1)
      for x = 2 + line * 3, CELL * 4 - 4, 10 do
        c:box(RED[1], x, y + 1, 4, 1)
        c:box(INK, x + 6, y, 1, 5)
      end
    end
  end)
end

-- A desk two cells wide, with a computer, or with papers alone.
local function desk(hasComputer)
  return Picture.draw(CELL * 2, CELL * 2, function(c)
    c:box(INK, 0, 9, 32, 22)
    c:box(WHITE, 1, 10, 30, 12)
    c:box(STEEL[1], 1, 13, 30, 9)
    c:box(STEEL[2], 1, 21, 30, 1)
    c:box(INK, 1, 22, 30, 1)
    c:box(STEEL[3], 1, 23, 30, 7)
    c:box(STEEL[4], 1, 28, 30, 2)
    for _, x in ipairs({ 3, 18 }) do
      c:box(INK, x, 24, 11, 5)
      c:box(STEEL[2], x + 1, 25, 9, 3)
      c:box(INK, x + 4, 26, 3, 1)
    end
    c:box(STEEL[4], 3, 12, 9, 8)
    c:box(WHITE, 3, 11, 8, 8)
    for y = 13, 17, 2 do c:box(STEEL[3], 4, y, 6, 1) end
    if hasComputer then
      c:box(INK, 14, 1, 15, 14)
      c:box(STEEL[2], 15, 2, 13, 12)
      c:box(STEEL[1], 15, 2, 13, 1)
      c:box(INK, 16, 4, 11, 8)
      c:box(GLASS[2], 17, 5, 9, 6)
      c:box(GLASS[3], 18, 6, 5, 1)
      c:box(GLASS[3], 18, 8, 7, 1)
      c:box(INK, 13, 16, 17, 5)
      c:box(STEEL[2], 14, 17, 15, 3)
      c:box(STEEL[4], 15, 18, 13, 1)
    else
      c:box(STEEL[4], 16, 13, 10, 7)
      c:box(LIGHTS[4], 15, 12, 10, 7)
      c:box(WHITE, 17, 14, 6, 1)
      c:box(RED[2], 27, 14, 3, 4)
    end
  end)
end

local TREADS = { { 231, 206, 255 }, { 189, 156, 222 }, { 140, 107, 181 }, { 82, 66, 115 } }

-- Steps in the floor, up into the light or down into the dark.
local function steps(isUp)
  return Picture.draw(CELL, CELL, function(c)
    c:box(INK, 0, 0, CELL, CELL)
    c:box(STEEL[2], 1, 1, CELL - 2, CELL - 2)
    c:box(INK, 2, 2, CELL - 4, CELL - 3)
    for i = 0, 3 do
      local inset = isUp and 0 or i
      c:box(TREADS[isUp and 4 - i or i + 1], 2 + inset, 2 + i * 3, CELL - 4 - inset * 2, 3)
      c:box(INK, 2 + inset, 4 + i * 3, CELL - 4 - inset * 2, 1)
    end
  end)
end

-- A plate that sends who steps on it somewhere else.
local function warpPlate()
  return Picture.draw(CELL, CELL, function(c)
    c:box(INK, 1, 1, 14, 14)
    c:box(STEEL[2], 2, 2, 12, 12)
    c:box(STEEL[1], 2, 2, 12, 1)
    c:box(STEEL[4], 4, 4, 8, 8)
    c:box(RED[2], 5, 5, 6, 6)
    c:box(RED[1], 5, 5, 6, 1)
    c:box(WHITE, 7, 7, 2, 2)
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
  local machine = { "" }
  for line = 2, 7 do machine[line] = "######" end
  pieces.transmitter = { draw = RocketMachine.transmitter, high = 7, solid = machine }
  pieces.signalCables = { draw = cables, high = 1, flat = true }
  pieces.rocketDesk = { draw = function() return desk(true) end, high = 2, solid = { "..", "##" } }
  pieces.paperDesk = { draw = function() return desk(false) end, high = 2, solid = { "..", "##" } }
  pieces.rocketUp = { draw = function() return steps(true) end, high = 1, flat = true }
  pieces.rocketDown = { draw = function() return steps(false) end, high = 1, flat = true }
  pieces.warpPlate = { draw = warpPlate, high = 1, flat = true }
  pieces.catStatue = { draw = RocketMachine.cat, high = 2, solid = { ".", "#" } }
  return pieces
end

return RocketMachine
