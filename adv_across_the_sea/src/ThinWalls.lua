-- What is drawn by us of the walls inside a plan (src/PlanWalls.lua), that
-- are one cell thick: black from above with white edges, as those of Kanto's
-- hideouts.  Their faces, two rows high, are those of the walls around.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local PlanWalls = require(folder .. "PlanWalls")

local ThinWalls = {}

local CELL, EDGE = 16, 5 -- pixels
local BEHIND = 8 -- how much a wall covers of the row of floor behind it
local BLACK, INK, WHITE = { 0, 0, 0 }, { 82, 82, 107 }, { 255, 255, 255 }

-- A piece of wall seen from above, with an edge at each side that is not
-- joined to more of it: from the dark line beside the floor inwards.
local function above(c, left, top, high, open, edge)
  c:box(BLACK, left, top, CELL, high)
  if open.left then
    c:box(edge, left, top, EDGE, high)
    c:box(INK, left, top, 1, high)
  end
  if open.right then
    c:box(edge, left + CELL - EDGE, top, EDGE, high)
    c:box(INK, left + CELL - 1, top, 1, high)
  end
end

local function each(plan, draw)
  return Picture.draw(#plan[1] * CELL, #plan * CELL, function(c)
    for y = 0, #plan - 1 do
      for x = 0, #plan[1] - 1 do draw(c, x, y) end
    end
  end)
end

-- The tops of the walls of a plan, as one picture of its size.  One that
-- comes out of the wall of the room goes up to the top of it, two rows more.
-- `edge`: its tone, if it is not white.
function ThinWalls.tops(plan, edge)
  return each(plan, function(c, x, y)
    if PlanWalls.inner(plan, x, y) ~= "top" then return end
    local open = { left = PlanWalls.inner(plan, x - 1, y) ~= "top", right = PlanWalls.inner(plan, x + 1, y) ~= "top" }
    local rows = PlanWalls.isInside(plan, x, y - 1) and 0 or 2
    above(c, x * CELL, (y - rows) * CELL, (rows + 1) * CELL, open, edge or WHITE)
  end)
end

-- What the walls cover of the floor behind them, and of who walks there.
-- `isWall(x, y)`: whether a wall begins at a cell.
function ThinWalls.behind(plan, isWall, edge)
  local function covers(x, y)
    return PlanWalls.isInside(plan, x, y - 1) and not PlanWalls.inner(plan, x, y - 1) and isWall(x, y)
  end
  return each(plan, function(c, x, y)
    if not covers(x, y) then return end
    local isTop = PlanWalls.inner(plan, x, y) == "top"
    local open = { left = isTop and not isWall(x - 1, y), right = isTop and not isWall(x + 1, y) }
    above(c, x * CELL, y * CELL - BEHIND, BEHIND, open, edge or WHITE)
  end)
end

return ThinWalls
