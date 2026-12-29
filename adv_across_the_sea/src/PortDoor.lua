-- The door of Olivine City's port, seen from the hall: two panes that slide
-- aside, as those of its windows, below a board with an anchor.  One comes in
-- from the quay, so that is what is behind them.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")

local PortDoor = {}

local CELL = 16
local WHITE, INK, SLATE = { 255, 255, 255 }, { 49, 49, 82 }, { 82, 82, 107 }
local STEEL = { { 239, 239, 247 }, { 206, 206, 222 }, { 156, 156, 181 }, { 115, 115, 148 } }
local GLASS = { { 206, 239, 255 }, { 156, 214, 255 }, { 115, 181, 230 }, { 82, 148, 197 } }
local BLUE = { { 115, 173, 239 }, { 57, 99, 173 }, { 41, 66, 132 } }
local QUAY = { { 239, 230, 206 }, { 222, 206, 173 }, { 189, 173, 148 } }
local SEA = { { 156, 214, 255 }, { 74, 140, 214 }, { 57, 107, 189 } }

local WIDE = CELL * 3
local LEAF = { x = 10, y = 12, w = 14, h = 19 } -- the left one; the other follows it

local ANCHOR = {
  "...o...",
  "..o.o..",
  "...o...",
  ".ooooo.",
  "...o...",
  "o..o..o",
  "oo.o.oo",
  ".ooooo.",
}

-- The board over the door, as the one on the roof outside.
local function board(c)
  c:box(INK, 7, 1, 34, 10)
  c:box(BLUE[2], 8, 2, 32, 8)
  c:box(BLUE[1], 8, 2, 32, 1)
  c:box(BLUE[3], 8, 9, 32, 1)
  for _, x in ipairs({ 10, 14, 30, 34 }) do -- waves
    c:box(BLUE[1], x + 1, 5, 2, 1)
    c:box(BLUE[1], x, 6, 1, 1)
    c:box(BLUE[1], x + 3, 6, 1, 1)
  end
  for line, row in ipairs(ANCHOR) do
    for i = 1, #row do
      if row:sub(i, i) == "o" then c:dot(WHITE, 20 + i, line + 1) end
    end
  end
end

-- The frame: a post at each side and the rail the panes hang from.
local function frame(c)
  c:box(INK, 5, 10, 38, 22)
  c:box(STEEL[1], 6, 11, 36, 20)
  c:box(WHITE, 6, 11, 1, 20)
  c:box(STEEL[3], 41, 11, 1, 20)
  c:box(STEEL[3], 8, 11, 1, 20)
  c:box(STEEL[4], 9, 11, 30, 20)
  c:box(INK, 9, 11, 30, 1)
end

-- A pane in its steel, its handle where the two meet.
local function leaf(c, x, isLeft)
  local y, w, h = LEAF.y, LEAF.w, LEAF.h
  c:box(SLATE, x, y, w, h)
  c:box(STEEL[1], x + 1, y, w - 2, h - 1)
  c:box(STEEL[3], x + w - 2, y, 1, h - 1)
  c:box(GLASS[4], x + 2, y + 2, w - 4, 11)
  c:box(GLASS[3], x + 3, y + 3, w - 5, 10)
  c:box(GLASS[2], x + 3, y + 9, w - 5, 4)
  for line = 0, 6 do
    c:box(WHITE, x + 9 - line, y + 3 + line, 2, 1)
    if line < 5 then c:box(GLASS[1], x + 11 - line, y + 5 + line, 1, 1) end
  end
  c:box(STEEL[2], x + 2, y + 14, w - 4, 3)
  c:box(STEEL[4], x + 2, y + 13, w - 4, 1)
  c:box(SLATE, isLeft and x + w - 3 or x + 2, y + 6, 1, 5)
end

-- What is outside: the sky, the sea and the stones of the quay.
local function quay()
  local w, h = LEAF.w * 2, LEAF.h
  return Picture.draw(w, h, function(c)
    c:box(SEA[1], 0, 0, w, 4)
    c:box(WHITE, 4, 2, 7, 1)
    c:box(WHITE, 17, 1, 6, 1)
    c:box(SEA[3], 0, 4, w, 1)
    c:box(SEA[2], 0, 5, w, 4)
    for _, at in ipairs({ { 3, 6 }, { 12, 7 }, { 21, 6 } }) do c:box(SEA[1], at[1], at[2], 4, 1) end
    c:box(QUAY[3], 0, 9, w, 1)
    c:box(QUAY[1], 0, 10, w, h - 10)
    c:box(QUAY[2], 0, 14, w, 1)
    for x = 5, w - 1, 9 do
      c:box(QUAY[2], x, 10, 1, 4)
      c:box(QUAY[2], x + 4, 15, 1, 4)
    end
  end)
end

function PortDoor.draw()
  return Picture.draw(WIDE, CELL * 2, function(c)
    frame(c)
    board(c)
    leaf(c, LEAF.x, true)
    leaf(c, LEAF.x + LEAF.w, false)
    c:door("glass", LEAF.x, LEAF.y, LEAF.w * 2, LEAF.h, quay())
  end)
end

-- `pieces`: those of src/Furniture.lua.
function PortDoor.add(pieces)
  pieces.portDoor = { draw = PortDoor.draw, high = 2, flat = true, opens = true }
  return pieces
end

return PortDoor
