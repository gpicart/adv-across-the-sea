-- What hangs on the walls of Olivine City's lighthouse, and the things of its
-- keepers that stand in the corners.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local T = require(folder .. "LighthouseTones")
local Tones = require(folder .. "StudioTones")

local LighthouseDecor = {}

local CELL = 16
local INK, WHITE, LIME, BLUE, RED, GOLD = T.INK, T.WHITE, T.LIME, T.BLUE, T.RED, T.GOLD
local WOOD, ROPE, IRON, PAPER, SEA = T.WOOD, T.ROPE, T.IRON, T.PAPER, T.SEA
local PALE = LIME[4] -- the shade that a thing throws on the wall

local function ringAt(c, x, y, from, to, paint)
  for dy = -to, to do
    for dx = -to, to do
      local far = math.sqrt(dx * dx + dy * dy)
      if far <= to + 0.4 and far >= from then c:dot(paint(dx, dy, far), x + dx, y + dy) end
    end
  end
end

local function lifeRing(c)
  ringAt(c, 9, 14, 3, 7, function() return PALE end)
  ringAt(c, 8, 13, 2.6, 7, function(dx, dy, far)
    if far > 6.4 or far < 3.4 then return INK end
    if math.abs(dx) < 2 or math.abs(dy) < 2 then return (dx + dy > 0) and RED[3] or RED[2] end
    return dx + dy > 2 and LIME[3] or WHITE
  end)
  c:box(ROPE[3], 7, 4, 3, 1)
  c:box(GOLD[2], 8, 5, 1, 2)
end

local function frame(c, x, y, w, h)
  c:box(PALE, x + 2, y + 2, w, h)
  c:box(INK, x, y, w, h)
  c:box(WOOD[1], x + 1, y + 1, w - 2, h - 2)
  c:box(WOOD[3], x + 1, y + h - 2, w - 2, 1)
end

-- Johto's coast and the islands before it, with a route in red.
local LAND = {
  "..gggggggg......gg..", ".ggGGGGgg........g..", ".gGGgggg............", "..ggg.r.......gg....",
  "......r......gGGg...", "...gg..r......gg....", "...gg...rr..........", "..........r...g.....",
  "...........rr.gg....",
}
local function seaChart(c)
  frame(c, 3, 4, 26, 16)
  c:box(PAPER[1], 5, 6, 22, 11)
  c:box(T.SKY[4], 6, 7, 20, 9)
  for x = 10, 24, 5 do c:box(T.SKY[3], x, 7, 1, 9) end
  c:box(T.SKY[3], 6, 11, 20, 1)
  Tones.stamp(c, LAND, { g = { 126, 188, 122 }, G = { 96, 158, 108 }, r = RED[2] }, 6, 7)
end

-- A ship under sail, painted.
local SHIP = {
  "........w.....", ".....w..w.....", "....ww..ww....", "...www..www...", "...www..wwww..", "..wwww..wwww..",
  "..wwww..wwwww.", "......bb......", "bbbbbbbbbbbbb.", ".BBBBBBBBBBB..",
}
local function shipPicture(c)
  frame(c, 3, 4, 26, 16)
  c:box(GOLD[2], 4, 5, 24, 1)
  c:box(T.SKY[3], 5, 6, 22, 8)
  c:box(T.SKY[4], 5, 11, 22, 3)
  c:box(SEA[2], 5, 14, 22, 4)
  Tones.stamp(c, SHIP, { w = PAPER[1], b = WOOD[2], B = WOOD[4] }, 9, 6)
  c:box(SEA[3], 7, 16, 6, 1)
  c:box(SEA[3], 17, 17, 7, 1)
end

-- The wheel of a ship, on its board.
local function shipWheel(c)
  ringAt(c, 17, 14, 0, 7, function(_, _, far) return far > 5 and PALE or nil end)
  for i = 0, 7 do
    local turn = i * math.pi / 4
    for far = 2, 10 do
      local x, y = 16 + math.cos(turn) * far, 13 + math.sin(turn) * far
      c:dot(far > 7 and WOOD[4] or WOOD[2], math.floor(x + 0.5), math.floor(y + 0.5))
    end
  end
  ringAt(c, 16, 13, 4.6, 7, function(dx, dy, far)
    if far > 6.5 or far < 5 then return WOOD[4] end
    return dx + dy > 2 and WOOD[2] or WOOD[1]
  end)
  ringAt(c, 16, 13, 0, 2, function(dx, dy, far)
    return far > 1.6 and INK or dx + dy < 0 and GOLD[1] or GOLD[2]
  end)
end

-- Flags for signals, on a line from nail to nail.
local FLAGS = { { RED[2], WHITE }, { BLUE[3], GOLD[1] }, { WHITE, BLUE[3] }, { GOLD[2], RED[2] } }
local function flags(c)
  for x = 1, 30 do
    local sag = math.floor(3 * math.sin((x - 1) / 29 * math.pi) + 0.5)
    c:dot(ROPE[3], x, 7 + sag)
  end
  for i, tones in ipairs(FLAGS) do
    local x = i * 7 - 4
    local y = 8 + math.floor(3 * math.sin((x + 2) / 29 * math.pi) + 0.5)
    c:box(PALE, x + 1, y + 1, 6, 7)
    c:box(INK, x - 1, y - 1, 7, 8)
    c:box(tones[1], x, y, 5, 6)
    if i % 2 == 1 then c:box(tones[2], x, y + 2, 5, 2) else c:box(tones[2], x + 1, y + 2, 3, 2) end
  end
end

local function dial(c, face, hands)
  ringAt(c, 9, 14, 0, 6, function() return PALE end)
  ringAt(c, 8, 13, 0, 6, function(dx, dy, far)
    if far > 5.6 then return INK end
    if far > 4 then return dx + dy > 1 and GOLD[3] or dx + dy < -3 and GOLD[1] or GOLD[2] end
    return face
  end)
  for _, dot in ipairs(hands) do c:dot(dot[3] or INK, dot[1], dot[2]) end
end

local function shipClock(c)
  dial(c, WHITE, { { 8, 13 }, { 8, 12 }, { 8, 11 }, { 9, 13 }, { 10, 14 } })
end

local function barometer(c)
  dial(c, PAPER[1], { { 8, 13 }, { 9, 12, RED[2] }, { 10, 11, RED[2] }, { 6, 11, BLUE[3] }, { 5, 13, BLUE[3] }, { 6,
  15 },
    { 10, 15 } })
  c:box(INK, 6, 4, 5, 3)
  c:box(GOLD[2], 7, 4, 3, 2)
end

-- A lantern of brass on its hook, always lit.
local function lantern(c)
  c:box(IRON[3], 7, 4, 4, 1)
  c:box(IRON[3], 7, 5, 1, 2)
  c:box(INK, 5, 7, 7, 12)
  c:box(GOLD[2], 6, 8, 5, 2)
  c:box(GOLD[1], 6, 10, 5, 6)
  c:box(WHITE, 7, 11, 3, 4)
  c:box(GOLD[3], 6, 16, 5, 2)
  c:box(GOLD[2], 6, 16, 5, 1)
end

-- Turns of rope on a peg.
local function hungRope(c)
  for y = 5, 20 do
    for x = 2, 15 do
      local function far(dx, dy) return math.sqrt(((x + dx - 8) / 5.6) ^ 2 + ((y + dy - 12.5) / 7.6) ^ 2) end
      local at = far(0, 0)
      if at > 1 and far(-1, -1) <= 1 then c:dot(PALE, x, y) end
      if at <= 1 and at > 0.42 then
        local isEdge = at > 0.86 or at < 0.52
        c:dot(isEdge and WOOD[3] or (x + y) % 3 == 0 and ROPE[3] or x + y < 20 and ROPE[1] or ROPE[2], x, y)
      end
    end
  end
  c:box(WOOD[3], 5, 14, 7, 4)
  c:box(ROPE[1], 6, 15, 5, 1)
  c:box(ROPE[2], 6, 16, 5, 1)
  c:box(INK, 6, 4, 5, 4)
  c:box(GOLD[1], 7, 5, 2, 2)
  c:box(GOLD[2], 9, 5, 1, 2)
end

-- `draw` on a wall, `wide` cells.
local function hung(draw, wide)
  return { draw = function() return Picture.draw(wide * CELL, CELL * 2, draw) end, high = 2, flat = true }
end

local function barrel(c)
  c:box(Picture.SHADOW, 15, 14, 1, 14)
  c:box(Picture.SHADOW, 3, 30, 12, 1)
  for line = 0, 20 do
    local bulge = (line > 2 and line < 18) and 1 or 0
    local x, w = 2 - bulge, 12 + bulge * 2
    c:box(INK, x, 9 + line, w, 1)
    local isHoop = line == 5 or line == 6 or line == 15 or line == 16
    for i = 1, w - 2 do
      local tone = i < 3 and 1 or i < w - 5 and 2 or 3
      if (i + bulge) % 4 == 0 and not isHoop then tone = math.min(4, tone + 1) end
      c:dot(isHoop and IRON[tone] or WOOD[tone], x + i, 9 + line)
    end
  end
  Tones.disc(c, { WOOD[1], WOOD[1], WOOD[2] }, 8, 10, 5, 2, INK)
  c:box(INK, 3, 29, 10, 1)
end

-- Rope on the floor, coil over coil, with its end.
local function coil(c)
  c:box(Picture.SHADOW, 3, 30, 13, 1)
  for turn = 0, 3 do
    Tones.disc(c, { ROPE[1], ROPE[2], ROPE[3] }, 8, 26 - turn * 3, 7, 4, T.WOOD[4])
  end
  Tones.disc(c, { WOOD[4], T.DARK[2] }, 8, 17, 3, 1, T.WOOD[4])
  for x = 2, 13, 3 do
    for turn = 0, 2 do c:dot(ROPE[3], x + turn, 22 + turn * 3) end
  end
end

-- Oil for the hinges and the gears of the lens.
local function oilCans(c)
  c:box(Picture.SHADOW, 3, 30, 13, 1)
  Tones.box(c, BLUE, 0, 15, 9, 15)
  c:box(INK, 2, 11, 5, 4)
  c:box(IRON[1], 3, 12, 3, 3)
  c:box(LIME[1], 2, 20, 5, 5)
  c:box(GOLD[2], 3, 21, 3, 3)
  Tones.box(c, RED, 8, 19, 8, 11)
  c:box(INK, 10, 16, 4, 3)
  c:box(IRON[1], 11, 17, 2, 2)
  c:box(LIME[1], 10, 23, 4, 3)
end

-- On three legs, towards the sea.
local function telescope(c)
  c:box(Picture.SHADOW, 2, 30, 13, 1)
  for i = 0, 12 do
    c:box(WOOD[3], 7 - math.floor(i / 3), 18 + i, 2, 1)
    c:box(WOOD[4], 8 + math.floor(i / 3), 18 + i, 2, 1)
  end
  c:box(WOOD[1], 8, 18, 1, 12)
  for i = 0, 13 do
    local x, y, r = 2 + i * 0.8, 17 - i, i < 4 and 1 or i < 9 and 2 or 3
    c:box(INK, x - 1, y - 1, r + 4, 3)
  end
  for i = 0, 13 do
    local x, y, r = 2 + i * 0.8, 17 - i, i < 4 and 1 or i < 9 and 2 or 3
    local isRing = i == 4 or i == 9 or i == 13
    c:box(isRing and LIME[1] or GOLD[1], x, y, 1, 1)
    c:box(isRing and LIME[3] or GOLD[2], x + 1, y, r, 1)
    c:box(GOLD[3], x + r + 1, y, 1, 1)
  end
end

local function crate(c)
  c:box(Picture.SHADOW, 3, 30, 13, 1)
  c:box(INK, 0, 11, 16, 19)
  c:box(WOOD[1], 1, 12, 14, 5)
  c:box(WOOD[2], 1, 16, 14, 1)
  c:box(WOOD[2], 1, 18, 14, 11)
  for _, y in ipairs({ 21, 25 }) do c:box(WOOD[4], 1, y, 14, 1) end
  for _, x in ipairs({ 1, 13 }) do
    c:box(WOOD[1], x, 18, 2, 11)
    c:dot(INK, x, 19)
    c:dot(INK, x, 27)
  end
  for i = 0, 8 do c:box(WOOD[i % 4 == 1 and 3 or 1], 3 + i, 19 + i, 2, 1) end
  c:box(PAPER[1], 5, 13, 6, 2)
  c:box(BLUE[3], 6, 13, 2, 1)
end

-- What stands on a cell, and reaches a little into the one above.
local function standing(draw)
  return { draw = function() return Picture.draw(CELL, CELL * 2, draw) end, high = 2, solid = { ".", "#" } }
end

-- The rose of the winds on the tiles of the hall, four cells wide.
local function rose(c)
  for y = 0, 63 do
    for x = 0, 63 do
      local dx, dy = x + 0.5 - 32, y + 0.5 - 32
      local far, ax, ay = math.sqrt(dx * dx + dy * dy), math.abs(dx), math.abs(dy)
      local long, wide = math.max(ax, ay), math.min(ax, ay)
      local slant, off = (ax + ay) * 0.707, math.abs(ax - ay) * 0.707
      local tone = far > 25 and BLUE[3] or far > 21.5 and LIME[1] or far > 20.5 and BLUE[2] or T.SKY[4]
      if off <= (15 - slant) * 0.34 then tone = dx > dy and GOLD[3] or GOLD[2] end
      if wide <= (20 - long) * 0.27 then tone = (dx > 0) == (dy > 0) == (ax > ay) and BLUE[4] or BLUE[2] end
      if far < 2.6 then tone = GOLD[1] end
      if far <= 26 then c:dot(tone, x, y) end
    end
  end
end

local HUNG = { lifeRing = { lifeRing, 1 }, seaChart = { seaChart, 2 }, shipPicture = { shipPicture, 2 },
  shipWheel = { shipWheel, 2 }, signalFlags = { flags, 2 }, shipClock = { shipClock, 1 }, barometer = { barometer, 1 },
  wallLantern = { lantern, 1 }, hungRope = { hungRope, 1 } }
local STANDING = { keepersBarrel = barrel, ropeCoil = coil, oilCans = oilCans, telescope = telescope,
  keepersCrate = crate }

-- `pieces`: those of src/Furniture.lua.
function LighthouseDecor.add(pieces)
  for name, row in pairs(HUNG) do pieces[name] = hung(row[1], row[2]) end
  for name, draw in pairs(STANDING) do pieces[name] = standing(draw) end
  pieces.windRose = { draw = function() return Picture.draw(CELL * 4, CELL * 4, rose) end, high = 4, flat = true }
  return pieces
end

return LighthouseDecor
