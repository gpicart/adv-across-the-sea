-- The desks, the chairs and the tables of the RADIO TOWER.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local T = require(folder .. "StudioTones")

local StudioDesks = {}

local INK, WHITE, CREAM, STEEL, MAPLE, WALNUT = T.INK, T.WHITE, T.CREAM, T.STEEL, T.MAPLE, T.WALNUT
local GLASS, GOLD, ROSE, TEAL, NIGHT, LAMPS = T.GLASS, T.GOLD, T.ROSE, T.TEAL, T.NIGHT, T.LAMPS

-- What is on them; (x, y) is always the upper left corner.

function StudioDesks.screen(c, x, y)
  T.shadow(c, x + 1, y + 12, 12, 2)
  c:box(INK, x + 4, y + 10, 6, 4)
  c:box(STEEL[3], x + 5, y + 10, 4, 3)
  T.round(c, STEEL, x, y, 14, 11)
  c:box(NIGHT[2], x + 2, y + 2, 10, 7)
  c:box(GLASS[4], x + 3, y + 3, 8, 5)
  for i, high in ipairs({ 2, 4, 3, 1, 3, 2 }) do c:box(GLASS[1], x + 2 + i, y + 8 - high, 1, high) end
  c:dot(LAMPS[3], x + 11, y + 9)
end

function StudioDesks.papers(c, x, y)
  c:box(CREAM[4], x + 2, y + 2, 8, 9)
  c:box(CREAM[2], x + 1, y + 1, 8, 9)
  c:box(WHITE, x, y, 8, 9)
  for line = 2, 6, 2 do c:box(STEEL[3], x + 1, y + line, line == 6 and 3 or 6, 1) end
end

local function phone(c, x, y)
  T.round(c, TEAL, x, y + 2, 11, 7)
  T.round(c, { TEAL[1], TEAL[1], TEAL[2] }, x - 1, y, 13, 4)
  for i = 0, 5 do c:dot(CREAM[1], x + 3 + i % 3 * 2, y + 5 + math.floor(i / 3) * 2) end
end

local function mug(c, x, y, tones)
  c:box(INK, x, y, 6, 7)
  c:box(INK, x + 6, y + 2, 2, 3)
  c:box(tones[2], x + 1, y + 1, 4, 5)
  c:box(tones[1], x + 1, y + 1, 1, 5)
  c:box(WALNUT[3], x + 1, y + 1, 4, 1)
end

-- Two reels that play a tape.
function StudioDesks.recorder(c, x, y)
  T.round(c, STEEL, x, y, 15, 11)
  for _, left in ipairs({ x + 2, x + 8 }) do
    c:box(NIGHT[1], left, y + 2, 5, 5)
    c:box(CREAM[1], left + 1, y + 3, 3, 3)
    c:dot(NIGHT[2], left + 2, y + 4)
  end
  c:box(NIGHT[2], x + 2, y + 8, 11, 1)
  c:dot(LAMPS[1], x + 3, y + 8)
end

local function books(c, x, y)
  for i, tones in ipairs({ ROSE, TEAL, GOLD }) do
    c:box(INK, x, y + 7 - i * 3, 10, 4)
    c:box(tones[2], x + 1 + i % 2, y + 8 - i * 3, 8 - i % 2, 2)
    c:box(CREAM[1], x + 8, y + 8 - i * 3, 1, 2)
  end
end

-- A desk seen from the side of who sits at it: `deep` lines of its top, and
-- its front with drawers and room for the legs.
local function desk(c, wide, tones, y, deep, high)
  T.shadow(c, 0, y, wide, deep + high + 3)
  c:box(INK, 1, y, wide - 2, 1)
  c:box(INK, 0, y + 1, wide, deep + high + 2)
  c:box(tones[2], 1, y + 1, wide - 2, deep)
  c:box(tones[1], 2, y + 1, wide - 4, 1)
  c:box(tones[3], 1, y + deep, wide - 2, 1)
  c:box(tones[4], 1, y + deep + 1, wide - 2, high)
end

local function drawers(c, tones, x, y, w, h)
  for i = 0, 1 do
    local top, high = y + i * math.floor(h / 2), math.floor(h / 2)
    c:box(tones[2], x, top, w, high - 1)
    c:box(tones[1], x, top, w, 1)
    c:box(tones[3], x + w - 1, top, 1, high - 1)
    c:box(INK, x + math.floor(w / 2) - 1, top + math.floor(high / 2), 3, 1)
  end
end

local ON_TOP = {
  paper = function(c)
    StudioDesks.papers(c, 3, 7)
    mug(c, 14, 8, ROSE)
    phone(c, 20, 8)
  end,
  screen = function(c)
    StudioDesks.papers(c, 3, 8)
    StudioDesks.screen(c, 15, 0)
  end,
  tape = function(c)
    StudioDesks.recorder(c, 2, 5)
    books(c, 20, 7)
  end,
}

local function officeDesk(kind)
  return Picture.draw(32, 32, function(c)
    desk(c, 32, MAPLE, 5, 14, 9)
    drawers(c, STEEL, 2, 21, 11, 8)
    c:box(STEEL[3], 28, 21, 2, 8)
    c:box(NIGHT[2], 14, 21, 14, 8)
    ON_TOP[kind](c)
  end)
end

-- The back of a chair on wheels, that turned to a desk.
local function chair(tones)
  return Picture.draw(16, 16, function(c)
    c:box(T.SOFT, 3, 14, 10, 1)
    c:box(INK, 7, 11, 2, 4)
    c:dot(INK, 3, 15) c:dot(INK, 12, 15) c:box(INK, 7, 15, 2, 1)
    T.round(c, tones, 2, 6, 12, 6)
    T.round(c, tones, 3, 0, 10, 8)
    c:box(tones[1], 5, 2, 5, 2)
    c:box(tones[3], 4, 6, 8, 1)
  end)
end

-- The long desk of the entrance, open below, for who works there: its arms go
-- down at both sides and its corners are round.
local LONG, HIGH, ARM, TOP = 160, 64, 15, 7

local function deskTop(c)
  T.round(c, MAPLE, 0, TOP, LONG, 19)
  T.round(c, MAPLE, 0, TOP + 4, ARM, 44)
  T.round(c, MAPLE, LONG - ARM, TOP + 4, ARM, 44)
  c:box(MAPLE[2], 1, TOP + 3, ARM - 2, 20)
  c:box(MAPLE[2], LONG - ARM + 1, TOP + 3, ARM - 2, 20)
  c:box(MAPLE[2], ARM - 3, TOP + 3, 6, 12)
  c:box(MAPLE[2], LONG - ARM - 3, TOP + 3, 6, 12)
  c:box(MAPLE[1], 1, TOP + 2, 1, 42)
  for _, x in ipairs({ 4, LONG - ARM + 4 }) do c:box(MAPLE[1], x, TOP + 24, 1, 18) end
  c:box(CREAM[1], 3, TOP + 2, LONG - 6, 2)
  c:box(GOLD[2], 3, TOP + 4, LONG - 6, 1)
end

local function deskFront(c)
  local y = TOP + 19
  c:box(NIGHT[2], ARM, y, LONG - ARM * 2, 6)
  c:box(INK, ARM, y + 5, LONG - ARM * 2, 1)
  for x = ARM + 2, LONG - ARM - 18, 26 do
    c:box(STEEL[2], x, y, 16, 4)
    c:box(STEEL[1], x, y, 16, 1)
    c:box(INK, x + 7, y + 2, 3, 1)
  end
  for _, x in ipairs({ 0, LONG - ARM }) do
    c:box(INK, x, TOP + 47, ARM, 9)
    c:box(CREAM[2], x + 1, TOP + 47, ARM - 2, 8)
    c:box(CREAM[1], x + 1, TOP + 47, 1, 8)
    c:box(CREAM[3], x + 1, TOP + 53, ARM - 2, 2)
  end
end

local function flowers(c, x, y)
  for i, spot in ipairs({ { 1, 3 }, { 5, 0 }, { 8, 3 }, { 4, 4 } }) do
    local tones = i % 2 == 0 and ROSE or { CREAM[1], ROSE[1], ROSE[2] }
    c:box(T.LEAF[3], x + spot[1] + 1, y + spot[2] + 3, 2, 5)
    T.disc(c, tones, x + spot[1] + 2, y + spot[2] + 2, 2, 2)
  end
  c:box(INK, x + 2, y + 8, 9, 7)
  c:box(GLASS[2], x + 3, y + 9, 7, 5)
  c:box(GLASS[1], x + 3, y + 9, 2, 5)
end

-- A little radio, the kind the house gives away.
local function radio(c, x, y)
  c:box(INK, x + 11, y - 5, 1, 5)
  T.round(c, ROSE, x, y, 15, 10)
  c:box(NIGHT[1], x + 2, y + 2, 6, 6)
  for i = 0, 2 do c:box(ROSE[1], x + 3, y + 3 + i * 2, 4, 1) end
  c:box(GLASS[1], x + 9, y + 3, 4, 2)
  c:dot(GOLD[1], x + 10, y + 7) c:dot(GOLD[1], x + 12, y + 7)
end

local function reception()
  return Picture.draw(LONG, HIGH, function(c)
    T.shadow(c, 0, TOP, LONG, 57)
    deskTop(c)
    deskFront(c)
    flowers(c, 2, 9)
    phone(c, 20, 14)
    StudioDesks.papers(c, 36, 13)
    StudioDesks.screen(c, 72, 5)
    StudioDesks.screen(c, 88, 5)
    StudioDesks.papers(c, 108, 13)
    mug(c, 121, 15, TEAL)
    radio(c, 142, 12)
    c:box(CREAM[3], 4, 38, 7, 9)
    c:box(WHITE, 3, 37, 7, 9)
    c:box(STEEL[3], 4, 39, 5, 1) c:box(STEEL[3], 4, 41, 4, 1)
  end)
end

-- The DIRECTOR's, of walnut, with an arm up on its left.
local function directorDesk()
  return Picture.draw(48, 48, function(c)
    T.shadow(c, 0, 4, 48, 42)
    T.round(c, WALNUT, 0, 3, 15, 38)
    T.round(c, WALNUT, 0, 22, 48, 17)
    c:box(WALNUT[2], 1, 21, 13, 8)
    c:box(WALNUT[1], 2, 5, 1, 22)
    c:box(INK, 0, 38, 48, 9)
    c:box(WALNUT[4], 1, 38, 46, 8)
    for x = 2, 34, 16 do
      c:box(WALNUT[3], x, 39, 13, 6)
      c:box(WALNUT[2], x, 39, 13, 1)
      c:box(GOLD[2], x + 5, 41, 3, 1)
    end
    StudioDesks.screen(c, 1, 0)
    StudioDesks.papers(c, 17, 25)
    c:box(INK, 27, 32, 12, 5) c:box(GOLD[2], 28, 33, 10, 3) c:box(GOLD[1], 28, 33, 10, 1)
    c:box(INK, 41, 26, 2, 7) c:box(INK, 38, 32, 8, 2) c:box(INK, 36, 20, 11, 6)
    c:box(T.LEAF[2], 37, 21, 9, 4) c:box(T.LEAF[1], 37, 21, 9, 1) c:box(GOLD[1], 38, 25, 7, 1)
  end)
end

local function roundTable()
  return Picture.draw(16, 16, function(c)
    c:box(INK, 6, 11, 4, 4)
    c:box(T.SOFT, 4, 14, 8, 1)
    T.disc(c, { CREAM[1], CREAM[1], CREAM[2], CREAM[3] }, 8, 6, 7, 5, INK)
    c:box(GLASS[3], 5, 4, 3, 2) c:box(ROSE[2], 9, 6, 3, 2)
  end)
end

local function solids(high, first, row)
  local out = {}
  for line = 1, high do out[line] = line < first and "" or row end
  return out
end

-- `pieces`: those of src/Furniture.lua.
function StudioDesks.add(pieces)
  pieces.longDesk = { draw = reception, high = 4, solid = { "", "cccccccccc", "#........#", "#........#" } }
  for kind in pairs(ON_TOP) do
    pieces[kind .. "Desk"] = { draw = function() return officeDesk(kind) end, high = 2, solid = solids(2, 2, "##") }
  end
  pieces.blueChair = { draw = function() return chair({ T.BLUE[3], T.BLUE[4], T.BLUE[5] }) end, high = 1, flat = true }
  pieces.roseChair = { draw = function() return chair(ROSE) end, high = 1, flat = true }
  pieces.wineChair = { draw = function() return chair(T.WINE) end, high = 1, flat = true }
  pieces.bossDesk = { draw = directorDesk, high = 3, solid = { "", "#..", "###" } }
  pieces.teaTable = { draw = roundTable, high = 1, solid = { "#" }, flat = true }
  return pieces
end

return StudioDesks
