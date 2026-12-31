-- The doors under Goldenrod City: the shutters of the switch room, the iron
-- door, the ways that have none, and the lift.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")

local UndergroundPieces = {}

local CELL = 16
local INK, WHITE, DARK, BLACK = { 57, 57, 82 }, { 255, 255, 255 }, { 33, 33, 57 }, { 0, 0, 0 }
local STEEL = { { 222, 222, 231 }, { 181, 181, 198 }, { 140, 140, 165 }, { 99, 99, 132 }, { 74, 74, 99 } }
local YELLOW, RED = { { 255, 231, 115 }, { 222, 173, 41 } }, { 222, 66, 74 }

local function slats(c, x, y, w, h)
  for line = 0, h - 1 do
    local tone = line % 5 == 0 and STEEL[1] or line % 5 == 3 and STEEL[4] or line % 5 == 4 and INK or STEEL[2]
    c:box(tone, x, y + line, w, 1)
  end
end

-- Lines of warning, aslant.
local function stripes(c, x, y, w, h)
  for line = 0, h - 1 do
    for column = 0, w - 1 do
      c:dot((column + line) % 8 < 4 and YELLOW[1] or DARK, x + column, y + line)
    end
  end
end

-- A shutter in a wall, two cells by two, seen from the front, below the black
-- top of the wall that is over the row behind it.
local function frontShutter()
  return Picture.draw(CELL * 2, CELL * 3, function(c)
    c:box(BLACK, 0, 8, 32, 8)
    c:box(INK, 0, 16, 32, 32)
    c:box(STEEL[3], 1, 17, 30, 5)
    c:box(STEEL[1], 1, 17, 30, 1)
    slats(c, 2, 22, 28, 20)
    c:box(STEEL[4], 1, 22, 1, 25)
    c:box(STEEL[4], 30, 22, 1, 25)
    stripes(c, 2, 42, 28, 4)
    c:box(INK, 2, 41, 28, 1)
    c:box(INK, 1, 46, 30, 1)
  end)
end

-- One across a corridor, seen from its side, over the two cells it closes.
local function acrossShutter()
  return Picture.draw(CELL, CELL * 3, function(c)
    c:box(INK, 2, 8, 12, 39)
    c:box(STEEL[2], 3, 9, 10, 22)
    c:box(STEEL[1], 3, 9, 3, 22)
    c:box(STEEL[4], 11, 9, 2, 22)
    c:box(INK, 3, 31, 10, 1)
    slats(c, 3, 32, 10, 11)
    stripes(c, 3, 43, 10, 3)
  end)
end

-- An iron door in the wall, with a lock.
local function ironDoor()
  return Picture.draw(CELL, CELL * 2, function(c)
    c:box(INK, 0, 3, 16, 29)
    c:box(STEEL[3], 1, 4, 14, 28)
    c:box(STEEL[1], 1, 4, 14, 1)
    c:box(STEEL[2], 2, 6, 12, 25)
    c:box(STEEL[4], 3, 8, 10, 9)
    c:box(STEEL[3], 4, 9, 8, 7)
    c:box(STEEL[4], 3, 25, 10, 5)
    c:box(YELLOW[2], 11, 19, 2, 4)
    c:box(DARK, 11, 21, 2, 1)
  end)
end

-- The same way once it is open, or one that never had a door.
local function darkWay()
  return Picture.draw(CELL, CELL * 2, function(c)
    c:box(INK, 0, 3, 16, 29)
    c:box(STEEL[2], 1, 4, 14, 28)
    c:box(DARK, 2, 6, 12, 26)
    c:box(STEEL[5], 2, 27, 12, 5)
    c:box(STEEL[4], 2, 30, 12, 2)
  end)
end

-- What says that nobody may pass.
local function board()
  return Picture.draw(CELL, CELL, function(c)
    c:box(INK, 0, 2, 16, 10)
    c:box(WHITE, 1, 3, 14, 8)
    c:box(RED, 1, 3, 14, 2)
    c:box(STEEL[3], 3, 6, 10, 1)
    c:box(STEEL[3], 3, 8, 8, 1)
  end)
end

-- The two leaves of a lift, with the lamps of its floors.
local function liftDoor()
  return Picture.draw(CELL * 2, CELL * 2, function(c)
    c:box(INK, 0, 1, 32, 31)
    c:box(STEEL[3], 1, 2, 30, 29)
    c:box(STEEL[1], 1, 2, 30, 1)
    c:box(INK, 9, 3, 14, 5)
    for i = 0, 3 do c:box(i == 0 and YELLOW[1] or STEEL[5], 11 + i * 3, 4, 2, 3) end
    c:box(INK, 3, 9, 26, 22)
    for _, x in ipairs({ 4, 17 }) do
      c:box(STEEL[2], x, 10, 11, 21)
      c:box(STEEL[1], x, 10, 2, 21)
      c:box(STEEL[4], x + 10, 10, 1, 21)
      c:box(STEEL[3], x + 3, 13, 5, 13)
    end
  end)
end

function UndergroundPieces.add(pieces)
  pieces.frontShutter = { draw = frontShutter, high = 3, solid = { "..", "##", "##" } }
  pieces.acrossShutter = { draw = acrossShutter, high = 3, solid = { ".", "#", "#" } }
  pieces.ironDoor = { draw = ironDoor, high = 2, solid = { "#", "#" }, flat = true }
  pieces.darkWay = { draw = darkWay, high = 2, flat = true }
  pieces.noEntry = { draw = board, high = 1, flat = true }
  pieces.liftDoor = { draw = liftDoor, high = 2, flat = true }
  return pieces
end

return UndergroundPieces
