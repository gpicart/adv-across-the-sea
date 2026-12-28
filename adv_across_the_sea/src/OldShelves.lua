-- The tall furniture of Johto's old houses, against the wall: a chest that is
-- a stair, a bookcase of rolls and tied books, and a cupboard for the china.
local folder = (...):gsub("[^.]+$", "")
local Joinery = require(folder .. "Joinery")
local Picture = require(folder .. "Picture")

local OldShelves = {}

local INK, CHEST, IRON, PAPER = Joinery.INK, Joinery.CHEST, Joinery.IRON, Joinery.PAPER
local FOOT = 41 -- the line where they stand
local HOLLOW = { { 99, 66, 74 }, { 74, 49, 66 } }

-- Corners of black iron, as the good ones have.
local function irons(c, x, y, w, h)
  for _, corner in ipairs({ { x, y }, { x + w - 3, y }, { x, y + h - 2 }, { x + w - 3, y + h - 2 } }) do
    c:box(IRON[2], corner[1], corner[2], 3, 2)
    c:dot(IRON[1], corner[1], corner[2])
  end
end

local function body(c, x, top, w, deep)
  Joinery.crate(c, CHEST, x, top, w, deep, FOOT - top - deep - 3)
  Joinery.shadow(c, x, FOOT - 4, w, 4)
  c:box(INK, x, FOOT - 1, w, 1)
end

-- Something that is kept on top.
local JAR = { "..kkk..", ".kaabk.", "..kkk..", ".kabbk.", "kaabbck", "kabbbck", "kabbcck", ".kkkkk." }
local LUCKY = { -- a MEOWTH of china that calls for luck
  ".k....k.....", "kwk..kwk.kk.", "kwwggwwkkwwk", "kwwggwwwkwwk", "kwkwwkwwkwwk", "kwwppwwbkwbk", ".kwwwwbkwwk.",
  "krrggrrkwbk.", "kwwggwwwbk..", "kwwwwwwbbk..", "kwkwwkwbk...", ".kkkkkkk...." }
OldShelves.JAR, OldShelves.LUCKY, OldShelves.HOLLOW = JAR, LUCKY, HOLLOW
local LUCKY_INKS = { k = INK, w = { 255, 247, 222 }, g = Joinery.GOLD[2], p = Joinery.RED[1], r = Joinery.RED[2],
  b = { 222, 189, 156 } }

function OldShelves.jar(c, tones, x, y)
  c:stamp(JAR, { k = INK, a = tones[1], b = tones[2], c = tones[3] }, x, y)
end

-- A chest whose drawers go up as a stair, three steps of them.
function OldShelves.stairs()
  return Picture.draw(48, 48, function(c)
    for i, top in ipairs({ 24, 14, 4 }) do
      local x = (i - 1) * 15 + 1
      body(c, x, top, 16, 6)
      for row = 1, i do
        local y = FOOT - row * 10 + (row == 1 and -1 or -1)
        if y > top + 6 then
          Joinery.drawer(c, CHEST, x + 2, y, 12, 9)
        end
      end
    end
    OldShelves.jar(c, Joinery.INDIGO, 6, 20)
    c:stamp(LUCKY, LUCKY_INKS, 18, 5)
  end)
end

local SPINES = { Joinery.INDIGO, Joinery.RED, Joinery.LEAF, Joinery.GOLD, Joinery.PLUM }

-- Books that lie one on another, `n` of them, tied with a thread.
local function pile(c, x, floor, n, first)
  for i = 1, n do
    local tones, y = SPINES[(first + i) % #SPINES + 1], floor - i * 2
    local w = 8 - (first + i) % 2
    c:box(tones[2], x, y, w, 1)
    c:box(tones[3], x, y + 1, w, 1)
    c:box(PAPER[1], x + w - 2, y, 2, 1)
    c:box(tones[1], x + 1, y, 2, 1)
  end
end

-- Rolls of paper, each with its ribbon.
local function rolls(c, x, floor)
  for i = 1, 3 do
    local left, y = x + (i == 2 and 1 or 0), floor - i * 3
    c:box(PAPER[1], left, y, 7, 1)
    c:box(PAPER[3], left, y + 1, 7, 1)
    c:box(SPINES[i][2], left + 3, y, 1, 2)
  end
end

local function hollow(c, x, y, w, h)
  c:box(HOLLOW[2], x, y, w, h)
  c:box(INK, x, y, w, 1)
  c:box(HOLLOW[1], x + 1, y + h - 2, w - 1, 2)
end

function OldShelves.books()
  return Picture.draw(32, 48, function(c)
    body(c, 1, 3, 30, 8)
    for row, y in ipairs({ 14, 26 }) do
      hollow(c, 3, y, 26, 11)
      c:box(CHEST[1], 2, y + 11, 27, 1)
      pile(c, 4, y + 10, 4 - row % 2, row)
      if row == 1 then rolls(c, 13, y + 10) else pile(c, 13, y + 10, 4, 3) end
      if row == 1 then pile(c, 21, y + 10, 3, 4) else rolls(c, 21, y + 10) end
      c:box(HOLLOW[1], 12, y + 1, 1, 10)
    end
    irons(c, 2, 13, 28, 27)
    pile(c, 5, 9, 2, 1)
    c:box(INK, 4, 9, 10, 1)
  end)
end

local BOWLS = { "aaaaab", "acacab", ".aaab.", "..ab.." }
local PLATE = { ".aab.", "accab", "acaab", ".abb." }
local FLASK = { ".ab.", ".ab.", "aaab", "accb", "aabb" }

local function cups(c, y, isLow)
  local china = Joinery.CHINA
  local blue = { a = china[1], b = china[2], c = china[3] }
  local red = { a = Joinery.CLAY[1], b = Joinery.CLAY[2], c = Joinery.RED[2] }
  c:stamp(BOWLS, isLow and red or blue, 5, y - 4)
  if not isLow then c:stamp(BOWLS, blue, 5, y - 7) end
  c:stamp(isLow and FLASK or PLATE, blue, 18, y - (isLow and 5 or 4))
  c:stamp(isLow and FLASK or PLATE, red, 23, y - (isLow and 5 or 4))
end

-- Lattice doors, through which the china is seen, over drawers.
function OldShelves.china()
  return Picture.draw(32, 48, function(c)
    body(c, 1, 3, 30, 8)
    hollow(c, 3, 13, 26, 15)
    c:box(CHEST[4], 3, 21, 26, 1)
    cups(c, 21)
    cups(c, 28, true)
    c:box(CHEST[1], 15, 13, 1, 15)
    c:box(CHEST[3], 16, 13, 1, 15)
    c:box(CHEST[1], 2, 28, 28, 1)
    Joinery.drawer(c, CHEST, 3, 30, 13, 9)
    Joinery.drawer(c, CHEST, 16, 30, 13, 9)
    OldShelves.jar(c, Joinery.CLAY, 5, 1)
    c:box(INK, 18, 3, 9, 6)
    Joinery.face(c, Joinery.RED, 19, 4, 7, 4)
    c:box(Joinery.GOLD[1], 22, 4, 1, 4)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function OldShelves.add(pieces)
  pieces.stairChest = { draw = OldShelves.stairs, high = 3, flat = true }
  pieces.oldBooks = { draw = OldShelves.books, high = 3, flat = true }
  pieces.chinaCupboard = { draw = OldShelves.china, high = 3, flat = true }
  return pieces
end

return OldShelves
