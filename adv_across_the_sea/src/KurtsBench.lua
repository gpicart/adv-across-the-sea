-- Where KURT works (src/KurtsWorkshop.lua): the long bench under his tools,
-- and the table where an APRICORN becomes a BALL, step by step.
local folder = (...):gsub("[^.]+$", "")
local Crafts = require(folder .. "KurtsCrafts")
local Tones = require(folder .. "KurtsTones")

local KurtsBench = {}

local INK, WOOD, STEEL, HOT, STRAW = Tones.INK, Tones.WOOD, Tones.STEEL, Tones.HOT, Tones.STRAW

-- A top of thick boards seen from above, and its front.
local function top(c, x, y, w, h)
  c:box(INK, x, y, w, h + 5)
  c:box(WOOD[2], x + 1, y + 1, w - 2, h - 1)
  c:box(WOOD[1], x + 1, y + 1, w - 2, 1)
  for line = y + 5, y + h - 2, 5 do
    c:box(WOOD[3], x + 1, line, w - 2, 1)
    c:box(WOOD[2], x + (line * 7) % (w - 12), line, 9, 1)
  end
  c:box(WOOD[3], x + 1, y + h, w - 2, 4)
  c:box(WOOD[1], x + 1, y + h, w - 2, 1)
  c:box(WOOD[4], x + 1, y + h + 3, w - 2, 1)
end

local function drawer(c, x, y, w)
  c:box(INK, x, y, w, 8)
  c:box(WOOD[3], x + 1, y + 1, w - 2, 6)
  c:box(WOOD[2], x + 1, y + 1, w - 2, 1)
  c:box(STEEL[1], x + math.floor(w / 2) - 1, y + 3, 3, 1)
  c:box(INK, x + math.floor(w / 2) - 1, y + 4, 3, 1)
end

local HAMMER = { "oooooo.", "osssgo.", "oooooo.", "..oWo..", "..oWo..", "..oWo..", "..oWo..", "..oWo..", "..ooo.." }
local MALLET = { "oooooo.", "oLWWDo.", "oLWWDo.", "oooooo.", "..oWo..", "..oWo..", "..oWo..", "..oWo..", "..ooo.." }
local SAW = { ".ooooo.", ".oWDWo.", ".ooooo.", ".oSSso.", ".osSsoo", ".oSSso.", ".osSsoo", ".oSSo..", ".oso..." }
local CHISEL = { ".ooo.", ".oWo.", ".oWo.", ".oDo.", ".oso.", ".oSo.", ".oSo.", ".oso.", "..o.." }
local TONGS = { "oso.oso", "oso.oso", ".osoSo.", "..ooo..", ".osoSo.", "oso.oso", "oso.oso", "oso.oso", ".o...o." }
local LETTERS = { o = INK, s = STEEL[2], S = STEEL[1], g = STEEL[3], W = WOOD[2], L = WOOD[1], D = WOOD[4] }

-- His tools on their rack, from x on.
function KurtsBench.tools(c, x, y)
  c:box(INK, x, y, 43, 4)
  c:box(WOOD[3], x + 1, y + 1, 41, 2)
  c:box(WOOD[1], x + 1, y + 1, 41, 1)
  local at = x + 2
  for _, tool in ipairs({ HAMMER, MALLET, SAW, CHISEL, CHISEL, TONGS }) do
    c:stamp(tool, LETTERS, at, y + 3)
    at = at + #tool[1] + (tool == CHISEL and -1 or 0)
  end
end

local LAMP = { "..ooo..", ".oYYYo.", "oYLLLYo", "oYLLLYo", "oYLLLYo", ".oYYYo.", "..ooo..", ".oDDDo.", ".ooooo." }
local VICE = { "oooooooo", "osSSssgo", "ooooooooo", ".osggo...", ".oooooooo" }

local function papers(c, x, y)
  c:box(INK, x, y, 15, 9)
  c:box(Tones.PAPER[1], x + 1, y + 1, 13, 7)
  for i = 0, 2 do c:box(Tones.PAPER[3], x + 9, y + 2 + i * 2, 4, 1) end
  for i, row in ipairs({ ".bbb.", "b...b", "bbbbb", "b...b", ".bbb." }) do
    for column = 1, 5 do
      if row:sub(column, column) == "b" then c:dot({ 74, 107, 181 }, x + 1 + column, y + 1 + i) end
    end
  end
end

-- The long bench against the wall.
function KurtsBench.bench(c, x, y, w)
  c:box(INK, x + 1, y + 12, w - 2, 13)
  c:box(WOOD[5], x + 2, y + 13, w - 4, 11)
  for i = 0, 3 do drawer(c, x + 3 + i * 17, y + 16, 16) end
  top(c, x, y, w, 11)
  papers(c, x + 3, y + 1)
  c:stamp(VICE, LETTERS, x + 30, y + 6)
  Crafts.ball(c, 6, x + 28, y - 4)
  Crafts.openBall(c, 2, x + 48, y + 1)
  c:stamp(LAMP, { o = INK, Y = HOT[2], L = HOT[1], D = WOOD[4] }, x + w - 7, y - 3)
end

local ARROW = { "o..", "oo.", "ooo", "oo.", "o.." }
local BRUSH = { "......oo", ".....oWo", "....oWo.", "...oWo..", ".osso...", "oRRo....", "oRo.....", ".o......" }

local function pot(c, tones, x, y)
  c:box(INK, x, y + 1, 7, 6)
  c:box(INK, x + 1, y, 5, 8)
  c:box(tones.d, x + 1, y + 1, 5, 2)
  c:box(tones.m, x + 2, y + 1, 3, 1)
  c:box(Tones.PAPER[1], x + 1, y + 3, 4, 4)
  c:box(Tones.PAPER[3], x + 5, y + 3, 1, 3)
end

-- What is left of the shells he has carved.
local function shavings(c, x, y, count)
  for i = 0, count - 1 do
    local dx, dy = (i * 17) % 43, (i * 7) % 9
    c:box(STRAW[i % 2 == 0 and 1 or 2], x + dx, y + dy, 2, 1)
    c:box(STRAW[3], x + dx + 2, y + dy + 1, 1, 1)
  end
end

-- The table in the middle of the room, 48 pixels wide.
function KurtsBench.table(c, x, y)
  for _, leg in ipairs({ 2, 41 }) do
    c:box(INK, x + leg, y + 26, 5, 9)
    c:box(WOOD[4], x + leg + 1, y + 26, 3, 8)
  end
  top(c, x, y, 48, 24)
  c:box(Tones.CLOTH[3], x + 2, y + 11, 44, 11)
  c:box(Tones.CLOTH[1], x + 3, y + 12, 42, 9)
  c:box(Tones.CLOTH[2], x + 3, y + 19, 42, 2)
  Crafts.apricorn(c, 1, x + 3, y + 12)
  c:stamp(ARROW, { o = Tones.PAPER[1] }, x + 13, y + 14)
  Crafts.half(c, 1, x + 17, y + 13)
  c:stamp(ARROW, { o = Tones.PAPER[1] }, x + 27, y + 14)
  Crafts.ball(c, 1, x + 32, y + 10)
  pot(c, { m = { 239, 66, 58 }, d = { 181, 33, 41 } }, x + 4, y + 2)
  pot(c, { m = { 247, 206, 58 }, d = { 206, 140, 33 } }, x + 12, y + 2)
  pot(c, { m = { 66, 123, 239 }, d = { 41, 74, 173 } }, x + 20, y + 2)
  c:stamp(BRUSH, { o = INK, W = WOOD[2], s = STEEL[2], R = { 239, 66, 58 } }, x + 31, y + 1)
end

KurtsBench.shavings = shavings

return KurtsBench
