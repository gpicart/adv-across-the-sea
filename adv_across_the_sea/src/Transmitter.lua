-- The great transmitter that drives POKéMON wild, in TEAM ROCKET's hideout,
-- and the cables that take to it the power of the ELECTRODE.  While it works
-- nothing on it is still: the power comes along the cables and climbs its
-- tubes, its waves run, its lamps blink, and the signal leaves by its rings.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")

local Transmitter = { FRAMES = 16 }

local FRAMES = Transmitter.FRAMES
local INK, WHITE = { 41, 41, 66 }, { 247, 247, 255 }
local STEEL = { { 222, 222, 239 }, { 181, 181, 206 }, { 140, 140, 173 }, { 99, 99, 132 }, { 74, 74, 107 } }
local RED = { { 255, 148, 132 }, { 222, 66, 74 }, { 148, 33, 57 }, { 90, 24, 49 } }
local GLASS = { { 24, 49, 57 }, { 41, 82, 82 }, { 115, 255, 181 }, { 57, 156, 115 } }
local POWER = { { 255, 255, 206 }, { 255, 222, 74 }, { 239, 148, 49 } }
local LAMPS = { { 115, 239, 148 }, { 255, 222, 74 }, { 255, 115, 99 }, { 115, 206, 255 } }
local OUT = { 74, 74, 107 } -- a lamp that is not lit
local WIDE, HIGH = 96, 128
local CELL = 16
local TOWER, TOWERS_TOP, FLOOR = 26, 12, 113 -- how wide, and from where to where
local CABLES = { 16, 64, 112 } -- the rows of cells where they come in
local CABLE_TOP, CABLE_HIGH = 2, 8 -- inside of its cell

-- A cabinet of steel seen from the front and a little from above.
local function cabinet(c, x, y, w, h)
  c:box(INK, x, y, w, h)
  c:box(STEEL[1], x + 1, y + 1, w - 2, 5)
  c:box(WHITE, x + 1, y + 1, w - 2, 1)
  c:box(STEEL[4], x + 1, y + 6, w - 2, 1)
  c:box(STEEL[2], x + 1, y + 7, w - 2, h - 8)
  c:box(STEEL[1], x + 1, y + 7, 1, h - 8)
  c:box(STEEL[3], x + w - 3, y + 7, 2, h - 8)
end

-- What is sunk into it, with the light on the lower rim.
local function hollow(c, x, y, w, h, inside)
  c:box(STEEL[3], x - 1, y - 1, w + 2, h + 2)
  c:box(STEEL[1], x - 1, y + h, w + 2, 1)
  c:box(INK, x, y, w, h)
  c:box(inside, x + 1, y + 1, w - 2, h - 2)
end

-- A screen; `wave`: its `period` in pixels, and how many `times` that it runs
-- in all the frames.
local function screen(c, x, y, w, h, wave, frame)
  hollow(c, x, y, w, h, GLASS[1])
  for line = y + 4, y + h - 3, 4 do c:box(GLASS[2], x + 1, line, w - 2, 1) end
  for column = x + 5, x + w - 3, 6 do c:box(GLASS[2], column, y + 1, 1, h - 2) end
  local middle, tall, last = y + math.floor(h / 2), h / 2 - 3, nil
  for column = 0, w - 3 do
    local turn = 2 * math.pi * (column / wave.period + (frame or 0) * wave.times / FRAMES)
    local at = frame and middle + math.floor(math.sin(turn) * tall + 0.5) or middle
    local from, to = math.min(last or at, at), math.max(last or at, at)
    c:box(frame and GLASS[3] or GLASS[4], x + 1 + column, from, 1, to - from + 1)
    last = at
  end
end

-- A row of lamps, lit by turns; `first`: which begins.
local function lamps(c, x, y, count, first, frame)
  for i = 0, count - 1 do
    local isLit = frame and (math.floor(frame / 4) + i + first) % 4 ~= 0
    local left = x + i * 5
    c:box(INK, left, y, 4, 4)
    c:box(isLit and LAMPS[(i + first) % 4 + 1] or OUT, left + 1, y + 1, 2, 2)
    if isLit then c:box(WHITE, left + 1, y + 1, 1, 1) end
  end
end

local function vents(c, x, y, w, count)
  for i = 0, count - 1 do
    c:box(STEEL[5], x, y + i * 3, w, 1)
    c:box(STEEL[1], x, y + i * 3 + 1, w, 1)
  end
end

-- A tube of glass where the power climbs, in waves.
local function tube(c, x, y, h, frame)
  hollow(c, x, y, 12, h, frame and RED[3] or RED[4])
  for line = 0, h - 3 do
    local along = frame and (line + frame) % 16 or 99
    local tone = along < 3 and POWER[1] or along < 6 and POWER[2] or along < 9 and POWER[3]
      or along < 12 and RED[2]
    if tone then c:box(tone, x + 2, y + 1 + line, 8, 1) end
  end
  c:box(frame and RED[1] or RED[3], x + 2, y + 1, 1, h - 2)
  for _, line in ipairs({ y, y + math.floor(h / 2) - 1, y + h - 3 }) do
    c:box(INK, x - 1, line, 14, 3)
    c:box(STEEL[2], x, line + 1, 12, 1)
  end
end

-- Where a cable comes into a tower, on its left or its right edge.
local function socket(c, x, y, frame)
  c:box(INK, x, y - 2, 6, CABLE_HIGH + 4)
  c:box(STEEL[3], x + 1, y - 1, 4, CABLE_HIGH + 2)
  c:box(STEEL[1], x + 1, y - 1, 4, 1)
  c:box(STEEL[5], x + 1, y + CABLE_HIGH, 4, 1)
  local isFed = frame and frame % 8 < 3
  c:box(isFed and POWER[1] or frame and RED[2] or RED[4], x + 2, y + 2, 2, CABLE_HIGH - 4)
end

local function tower(c, x, sockets, frame)
  cabinet(c, x, TOWERS_TOP, TOWER, FLOOR - TOWERS_TOP)
  c:box(RED[2], x + 1, TOWERS_TOP + 8, TOWER - 2, 3)
  c:box(RED[1], x + 1, TOWERS_TOP + 8, TOWER - 2, 1)
  c:box(RED[3], x + 1, TOWERS_TOP + 11, TOWER - 2, 1)
  screen(c, x + 5, 30, 16, 14, { period = 8, times = 1 }, frame)
  tube(c, x + 7, 50, 36, frame)
  lamps(c, x + 3, 92, 4, x == 0 and 0 or 2, frame)
  vents(c, x + 4, 100, 18, 4)
  for _, y in ipairs(CABLES) do
    if y + CELL < HIGH then socket(c, sockets, y + CABLE_TOP, frame) end
  end
end

-- The antenna: the signal climbs by its rings to its tip.
local function antenna(c, frame)
  c:box(INK, 44, 6, 8, 38)
  c:box(STEEL[2], 45, 7, 6, 37)
  c:box(STEEL[1], 46, 7, 1, 37)
  c:box(STEEL[3], 49, 7, 2, 37)
  for i, half in ipairs({ 7, 12, 17 }) do
    local isLit = frame and math.floor(frame / 2) % 4 == 3 - i
    local tones = isLit and POWER or frame and RED or { RED[2], RED[3], RED[4] }
    local x, y = 48 - half, 4 + i * 8
    c:box(INK, x + 1, y, half * 2 - 2, 6)
    c:box(INK, x, y + 1, half * 2, 4)
    c:box(tones[2], x + 1, y + 1, half * 2 - 2, 4)
    c:box(tones[1], x + 2, y + 1, half * 2 - 4, 1)
    c:box(tones[3], x + 2, y + 4, half * 2 - 4, 1)
  end
  local isLit = frame and math.floor(frame / 2) % 4 == 3
  c:box(INK, 45, 0, 6, 8)
  c:box(INK, 44, 1, 8, 6)
  c:box(isLit and POWER[2] or frame and RED[2] or RED[3], 45, 1, 6, 6)
  c:box(isLit and POWER[1] or RED[1], 46, 2, 2, 2)
end

local R = { "RRRRRRR..", "RRRRRRRR.", "RRR..RRR.", "RRR..RRR.", "RRRRRRRR.", "RRRRRRR..", "RRR.RRR..", "RRR..RRR.",
  "RRR...RRR" }

-- How high each bar of a meter is, by the frame.
local function meter(c, x, y, first, frame)
  hollow(c, x, y, 10, 18, GLASS[1])
  for bar = 0, 1 do
    local turn = 2 * math.pi * (frame or 0) / FRAMES * (bar + 1) + first + bar * 2
    local high = frame and math.floor(3.5 + 2.4 * math.sin(turn)) or 0
    for i = 0, 4 do
      local tone = i < high and (i > 3 and LAMPS[3] or i > 2 and LAMPS[2] or GLASS[3]) or GLASS[2]
      c:box(tone, x + 2 + bar * 3, y + 14 - i * 3, 2, 2)
    end
  end
end

local function centre(c, frame)
  cabinet(c, 25, 40, 46, FLOOR - 40)
  screen(c, 30, 52, 36, 18, { period = 16, times = 1 }, frame)
  meter(c, 28, 76, 0, frame)
  meter(c, 58, 76, 3, frame)
  hollow(c, 40, 76, 16, 18, INK)
  c:stamp(R, { R = frame and RED[2] or RED[3] }, 44, 80)
  lamps(c, 34, 99, 6, 1, frame)
  vents(c, 32, 106, 32, 2)
end

-- What it stands on.
local function base(c, frame)
  c:box(INK, 0, FLOOR - 1, WIDE, HIGH - FLOOR + 1)
  c:box(STEEL[3], 1, FLOOR, WIDE - 2, 4)
  c:box(STEEL[2], 1, FLOOR, WIDE - 2, 1)
  c:box(STEEL[4], 1, FLOOR + 5, WIDE - 2, 8)
  c:box(STEEL[5], 1, FLOOR + 11, WIDE - 2, 3)
  for x = 12, WIDE - 18, 12 do
    c:box(INK, x, FLOOR + 6, 8, 4)
    c:box(STEEL[5], x + 1, FLOOR + 7, 6, 2)
  end
  for _, x in ipairs({ 0, WIDE - 6 }) do socket(c, x, CABLES[3] + CABLE_TOP, frame) end
end

-- `frame`: from 0, or none if it is off.
function Transmitter.draw(frame)
  return Picture.draw(WIDE, HIGH, function(c)
    antenna(c, frame)
    centre(c, frame)
    tower(c, 0, 0, frame)
    tower(c, WIDE - TOWER, WIDE - 6, frame)
    base(c, frame)
  end)
end

-- Four cells of cable, with a clamp on each; `isLeft`: the machine is on its
-- right, and so goes the power.
function Transmitter.cable(frame, isLeft)
  local wide = CELL * 4
  return Picture.draw(wide, CELL, function(c)
    c:box(INK, 0, CABLE_TOP, wide, CABLE_HIGH)
    for x = 0, wide - 1 do
      local along = ((isLeft and -x or x) + (frame or 0) * 4) % 32
      local tones = not frame and { RED[2], RED[3], RED[4] } or along < 7 and POWER or RED
      c:box(tones[1], x, CABLE_TOP + 1, 1, 1)
      c:box(tones[2], x, CABLE_TOP + 2, 1, 3)
      c:box(tones[3], x, CABLE_TOP + 5, 1, 2)
    end
    for x = 6, wide, CELL do
      c:box(INK, x, CABLE_TOP - 1, 5, CABLE_HIGH + 2)
      c:box(STEEL[2], x + 1, CABLE_TOP, 3, CABLE_HIGH)
      c:box(STEEL[1], x + 1, CABLE_TOP, 3, 2)
      c:box(STEEL[4], x + 1, CABLE_TOP + CABLE_HIGH - 2, 3, 2)
    end
  end)
end

local function cable(isLeft, isOn)
  return { draw = function(frame) return Transmitter.cable(isOn and (frame or 0) or nil, isLeft) end, high = 1,
    flat = true, solid = { "...." }, frames = isOn and FRAMES or nil }
end

-- `pieces`: those of src/Furniture.lua.
function Transmitter.add(pieces)
  local solid = { "......" }
  for line = 2, 8 do solid[line] = "######" end
  pieces.transmitter = { draw = function(frame) return Transmitter.draw(frame or 0) end, high = 8, solid = solid,
    frames = FRAMES }
  pieces.transmitterOff = { draw = function() return Transmitter.draw() end, high = 8, solid = solid }
  pieces.leftCable, pieces.rightCable = cable(true, true), cable(false, true)
  pieces.leftCableOff, pieces.rightCableOff = cable(true, false), cable(false, false)
  return pieces
end

return Transmitter
