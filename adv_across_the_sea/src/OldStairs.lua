-- The ways of Johto's old houses that are not their front door: the stairs
-- between two floors, seen from their side, and a door at the right.
local folder = (...):gsub("[^.]+$", "")
local Joinery = require(folder .. "Joinery")
local Picture = require(folder .. "Picture")

local OldStairs = {}

local INK, CHEST, BEAM, STONE = Joinery.INK, Joinery.CHEST, Joinery.BEAM, Joinery.STONE
local DARK = { { 82, 57, 66 }, { 49, 41, 57 } }

-- A rail that goes up to the right from (x, y), and what holds it.
local function rail(c, x, y, wide)
  for i = 0, wide - 1 do
    local top = y - math.floor(i * 2 / 3)
    if i % 9 == 4 then c:box(BEAM[3], x + i, top, 2, 9) end
    c:box(INK, x + i, top - 1, 1, 4)
    c:box(BEAM[1], x + i, top, 1, 1)
    c:box(BEAM[2], x + i, top + 1, 1, 1)
  end
end

local function newel(c, x, y, high)
  c:box(INK, x, y, 5, high)
  c:box(BEAM[1], x + 1, y + 1, 3, 2)
  c:box(BEAM[2], x + 1, y + 3, 2, high - 4)
  c:box(BEAM[3], x + 3, y + 3, 1, high - 4)
end

-- The steps from the bottom, each with its edge in the light, and the wood of
-- their side under them.
local STEP, RISE = 6, 4
local function flight(c, x, y)
  for i = 0, 5 do
    local left, top = x + i * STEP, y - i * RISE
    c:box(INK, left, top - 1, STEP, 42 - top)
    c:box(CHEST[1], left + 1, top, STEP - 1, 13)
    c:box(Joinery.GLOSS, left + 1, top, 1, 13)
    c:box(CHEST[2], left + STEP - 1, top, 1, 13)
    c:box(CHEST[3], left, top + 15, STEP, 26 - top)
    c:box(CHEST[2], left, top + 15, STEP, 1)
  end
end

-- Up to the right; one takes them from the middle of its first column.
function OldStairs.up()
  return Picture.draw(48, 48, function(c)
    c:box(Joinery.SHADOW, 17, 42, 31, 2)
    rail(c, 16, 14, 32)
    newel(c, 12, 9, 14)
    flight(c, 15, 22)
    c:box(INK, 15, 41, 33, 1)
    newel(c, 12, 29, 14)
  end)
end

-- Down to the left, into the floor; one takes them from the last column.
function OldStairs.down()
  return Picture.draw(48, 48, function(c)
    c:box(INK, 1, 13, 34, 27)
    c:box(DARK[2], 2, 14, 32, 25)
    for i = 0, 5 do
      local x, y = 28 - i * 5, 17 + i * 4
      if y < 38 then
        c:box(CHEST[i < 2 and 1 or i < 4 and 2 or 3], x, y, 6, 2)
        c:box(CHEST[i < 2 and 3 or 4], x, y + 2, 6, math.min(4, 38 - y - 2))
      end
    end
    c:box(DARK[1], 2, 14, 3, 25)
    c:box(INK, 0, 9, 4, 33)
    c:box(BEAM[1], 1, 10, 1, 30)
    c:box(BEAM[2], 2, 10, 1, 30)
    c:box(INK, 0, 34, 35, 4)
    c:box(BEAM[1], 1, 35, 33, 1)
    c:box(BEAM[2], 1, 36, 33, 1)
    for x = 5, 30, 6 do
      c:box(INK, x, 38, 3, 5)
      c:box(BEAM[2], x + 1, 38, 1, 4)
    end
    newel(c, 31, 30, 13)
    newel(c, 0, 30, 13)
  end)
end

-- The low ground before a door at the right.
function OldStairs.side()
  return Picture.draw(16, 24, function(c)
    c:box(INK, 1, 0, 15, 22)
    c:box(BEAM[1], 2, 1, 2, 20)
    c:box(BEAM[3], 4, 1, 1, 20)
    c:box(STONE[2], 5, 1, 11, 20)
    c:box(STONE[4], 5, 1, 11, 2)
    c:box(STONE[3], 5, 11, 11, 1)
    c:box(STONE[1], 7, 5, 3, 1)
    c:box(STONE[1], 11, 15, 3, 1)
    c:box(BEAM[1], 14, 1, 2, 20)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function OldStairs.add(pieces)
  pieces.homeStairsUp = { draw = OldStairs.up, high = 3, flat = true, solid = { "###", ".##", "..." } }
  pieces.homeStairsDown = { draw = OldStairs.down, high = 3, flat = true, solid = { "###", "##.", "##." } }
  pieces.sideEntrance = { draw = OldStairs.side, high = 2, flat = true }
  return pieces
end

return OldStairs
