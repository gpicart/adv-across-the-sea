-- The sliding door of TEAM ROCKET's hideout, as high as its walls and two
-- cells wide: a gate (src/RoomGates.lua) that fills the gap of a wall, with
-- the black top of that wall over the row behind it.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")

local HideoutDoor = {}

local WIDE, HIGH, BEHIND = 32, 48, 8
local INK, BLACK, WHITE, DUST = { 82, 82, 107 }, { 0, 0, 0 }, { 255, 255, 255 }, { 181, 181, 165 }
local TEAL, STEEL = { 107, 165, 173 }, { 198, 206, 214 }
local LILAC = { { 222, 214, 239 }, { 181, 173, 206 }, { 132, 123, 165 } }
local RED = { { 255, 173, 140 }, { 231, 132, 99 }, { 189, 82, 66 }, { 132, 49, 57 } }
local GREEN = { 115, 239, 148 }

-- The top of the wall, which goes on over the door.
local function wall(c)
  local top = BEHIND * 2
  c:box(BLACK, 0, BEHIND, WIDE, BEHIND)
  c:box(DUST, 0, top, WIDE, 1)
  c:box(WHITE, 0, top + 1, WIDE, 4)
  c:box(STEEL, 0, top + 5, WIDE, 27)
  c:box(TEAL, 0, top + 6, WIDE, 3)
end

local function lintel(c)
  c:box(INK, 0, 25, WIDE, 7)
  c:box(LILAC[2], 1, 26, WIDE - 2, 5)
  c:box(LILAC[1], 1, 26, WIDE - 2, 1)
  c:box(LILAC[3], 1, 30, WIDE - 2, 1)
  c:box(INK, 11, 26, 10, 4)
  c:box(RED[2], 12, 27, 3, 2)
  c:box(GREEN, 17, 27, 3, 2)
end

-- One of the two leaves, `left` its first column: its light is on the left.
local function leaf(c, left)
  c:box(RED[2], left, 32, 10, 15)
  c:box(RED[1], left, 32, 1, 15)
  c:box(RED[3], left + 9, 32, 1, 15)
  c:box(RED[3], left, 32, 10, 1)
  c:box(RED[3], left + 2, 42, 6, 1)
  c:box(RED[3], left, 45, 10, 2)
end

local function door()
  return Picture.draw(WIDE, HIGH, function(c)
    wall(c)
    lintel(c)
    c:box(INK, 1, 32, WIDE - 2, 16)
    for _, x in ipairs({ 2, 27 }) do
      c:box(RED[3], x, 32, 3, 15)
      c:box(RED[2], x, 32, 1, 15)
      c:box(RED[4], x, 44, 3, 3)
    end
    c:box(WHITE, 28, 36, 1, 4)
    leaf(c, 6)
    leaf(c, 16)
    c:box(INK, 15, 32, 1, 15)
  end)
end

function HideoutDoor.add(pieces)
  pieces.hideoutDoor = { draw = door, high = 3, solid = { "..", "##", "##" } }
  return pieces
end

return HideoutDoor
