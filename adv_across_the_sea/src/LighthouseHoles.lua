-- The holes in the floors of Olivine City's lighthouse, where the boards gave
-- in.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local T = require(folder .. "LighthouseTones")

local LighthouseHoles = {}

local CELL = 16

-- Boards that broke, seen from above: `EDGE` says how far each one still
-- goes, from the upper side and from the lower one.
local EDGE = { { 3, 2 }, { 5, 3 }, { 2, 4 }, { 4, 2 }, { 3, 5 }, { 6, 3 }, { 3, 2 }, { 4, 4 } }
local FROM, TO = 3, 27 -- not up to the wall
local function hole()
  return Picture.draw(CELL * 2, CELL, function(c)
    for x = FROM, TO do
      local edge = EDGE[math.floor(x / 4) + 1]
      local first, last = edge[1] + x % 2, CELL - 1 - edge[2]
      local isEnd = x % 4 == 0 or x == FROM or x == TO
      c:box(T.WOOD[4], x, first - 2, 1, last - first + 4)
      c:box(T.WOOD[1], x, first - 2, 1, 1)
      c:box(isEnd and T.DARK[2] or T.DARK[3], x, first, 1, last - first + 1)
      c:box(T.DARK[2], x, last - 2, 1, 2)
    end
  end)
end

-- `pieces`: those of src/Furniture.lua.
function LighthouseHoles.add(pieces)
  pieces.brokenBoards = { draw = hole, high = 1, flat = true }
  return pieces
end

return LighthouseHoles
