-- What hangs on the walls of Olivine City's lighthouse, and the things of its
-- keepers that stand in the corners.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local T = require(folder .. "LighthouseTones")
local Tones = require(folder .. "StudioTones")

local LighthouseDecor = {}

local CELL = 16
local INK, WHITE, LIME, BLUE, RED, GOLD = T.INK, T.WHITE, T.LIME, T.BLUE, T.RED, T.GOLD
local WOOD, ROPE, IRON, PAPER = T.WOOD, T.ROPE, T.IRON, T.PAPER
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

local HUNG = { lifeRing = { lifeRing, 1 }, seaChart = { seaChart, 2 }, wallLantern = { lantern, 1 } }
local STANDING = { keepersBarrel = barrel, keepersCrate = crate, telescope = telescope }

-- `pieces`: those of src/Furniture.lua.
function LighthouseDecor.add(pieces)
  for name, row in pairs(HUNG) do pieces[name] = hung(row[1], row[2]) end
  for name, draw in pairs(STANDING) do pieces[name] = standing(draw) end
  return pieces
end

return LighthouseDecor
