-- What the player hangs on a wall of a home as a poster, and is no decoration
-- (src/HomeThings.lua): where it fits, and what would cover it.
local WallThings = {}

local WALL = "SECRET_BASE_NORTH_WALL"

local function isFree(grid, x, y) return (grid.objectAt(x, y) or 0) == 0 end -- the player is 0

-- On a free piece of the wall that can be reached from below.
function WallThings.fits(engine, grid, x, y)
  return engine.Decorations.isBeh(grid.behavior(x, y), WALL) and grid.metatile(x, y) == grid.original(x, y)
    and isFree(grid, x, y) and engine.Collision.isWalkable(x, y + 1) and isFree(grid, x, y + 1)
end

-- Which piece of a decoration put at `place` a cell would have: its column,
-- from 0, and its line, from 0 at the top; the column is nil when it is not in
-- any of them.
function WallThings.pieceOver(decor, place, id, x, y)
  local wide, high = decor.dims(id)
  local column = x - place.x
  if column < 0 or column >= wide then return end
  return column, high - 1 - (place.y - y), high
end

function WallThings.isOver(decor, place, id, x, y)
  local column, line, high = WallThings.pieceOver(decor, place, id, x, y)
  return column ~= nil and line >= 0 and line < high
end

return WallThings
