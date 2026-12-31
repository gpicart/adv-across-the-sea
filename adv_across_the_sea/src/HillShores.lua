-- Rocks on the bank: a hill between two pieces of land, at the edge of the sea,
-- stands on that land, so the bank goes on under it as under a tree.  Any other
-- hill comes down into the water.
local HillShores = {}

local WIDEST = 4 -- cells: a wider one is a cliff

local NOT_LAND = { hill = true, sea = true, sand = true }

-- Whether there is grass, or what grows on it, in a cell beside a hill.
function HillShores.isLand(grid, x, y)
  return not NOT_LAND[grid:ground(x, y)] and grid:letter(x, y) ~= "V"
end

-- The first cell from `x` on, each time `step` further, that is not a hill.
local function past(grid, x, y, step)
  local at = x
  while grid:ground(at, y) == "hill" and math.abs(at - x) <= WIDEST do at = at + step end
  return at
end

-- Whether the hill of a cell stands on the bank.
function HillShores.isOnBank(grid, x, y)
  if grid:ground(x, y) ~= "hill" then return false end
  local left, right = past(grid, x, y, -1), past(grid, x, y, 1)
  return right - left - 1 <= WIDEST and HillShores.isLand(grid, left, y) and HillShores.isLand(grid, right, y)
end

-- Whether the sea sees no edge of its own at a cell with a hill.
function HillShores.isOpen(grid, x, y)
  return grid:ground(x, y) == "hill" and not HillShores.isOnBank(grid, x, y)
end

return HillShores
