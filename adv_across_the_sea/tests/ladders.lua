-- For the suite and the driver of Johto's ladders (ladders_test.lua): those
-- that go up in a cave, and from which cells one gets on them.
local Ladders = {}

Ladders.UP = { ladderUp = true, coldUp = true, burnedLadder = true }
-- By the step that is taken into its foot, where one takes it.
Ladders.SIDES = { up = { 0, 1 }, right = { -1, 0 }, left = { 1, 0 }, down = { 0, -1 } }

local function doorAt(place, x, y)
  for _, door in ipairs(place.doors or {}) do
    if door[1] == x and door[2] == y and door[3] == "ladder" then return door end
  end
end

-- `visit(x, y, door)` for each of a place, by its foot; `door` is nil where
-- its foot leads nowhere.
function Ladders.each(place, visit)
  for _, row in ipairs(place.things or {}) do
    if Ladders.UP[row[1]] then visit(row[2], row[3], doorAt(place, row[2], row[3])) end
  end
end

return Ladders
