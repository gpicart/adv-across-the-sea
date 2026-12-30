-- An inside with more than one room, written with letters: "." is floor, ":"
-- a darker one, "x" floor under a thing and "#" a wall inside of the room,
-- seen from above unless there is floor below it (src/ThinWalls.lua); anything
-- else is outside.  Each wall is drawn as in Kanto's hideouts, by what is
-- around it: two rows of it above a floor, and its white edge at the sides.
-- So a "#" along a row needs another above it.  The row of floor behind a
-- wall, and a floor's lowest one in some styles, is only seen by half.
--
-- `style`, in src/Furniture.lua:
--
--   floor, shade        the floor, and what is next to a wall on its left or
--                       below one
--   last, lastShade     the lowest row
--   high, low           the two rows of a wall, and at its ends
--   left, right         the edges, by where they are: `top`, `side`, `last`,
--                       or beside a wall that ends there, `high` and `low`,
--                       or a floor that does, `foot`
local PlanWalls = {}
PlanWalls.__index = PlanWalls

function PlanWalls.new(plan, style) return setmetatable({ plan = plan, style = style }, PlanWalls) end

local WALKED, INSIDE = "[.:]", "[.:x#]"

local function letter(plan, x, y)
  local row = plan[y + 1]
  return x >= 0 and row and row:sub(x + 1, x + 1) or ""
end

-- Whether it is walked.
function PlanWalls.isFloor(plan, x, y) return letter(plan, x, y):find(WALKED) ~= nil end

-- Or has something on it.
function PlanWalls.isInside(plan, x, y) return letter(plan, x, y):find(INSIDE) ~= nil end

-- What a wall inside of the room is there: "low" and "high", the two rows of
-- its face, or "top" where it is seen from above.  Nil if there is none.
function PlanWalls.inner(plan, x, y)
  if letter(plan, x, y) ~= "#" then return nil end
  local function isLow(row)
    return letter(plan, x, row) == "#" and letter(plan, x, row + 1):find("[.:x]") ~= nil
  end
  return isLow(y) and "low" or isLow(y + 1) and "high" or "top"
end

-- What a cell is: "floor", "last", "low", "high", or nil for the dark.
function PlanWalls:kind(x, y)
  local plan = self.plan
  if PlanWalls.isInside(plan, x, y) then return PlanWalls.isInside(plan, x, y + 1) and "floor" or "last" end
  if PlanWalls.isInside(plan, x, y + 1) then return "low" end
  if PlanWalls.isInside(plan, x, y + 2) then return "high" end
end

function PlanWalls:floorBlock(x, y, kind)
  local style, left, above = self.style, self:kind(x - 1, y), self:kind(x, y - 1)
  local walled = left ~= "floor" and left ~= "last" or letter(self.plan, x - 1, y) == "#"
    or letter(self.plan, x, y - 1) == "#" or letter(self.plan, x, y) == ":"
  if kind == "last" then return walled and style.lastShade or style.last end
  return (walled or above == "low") and style.shade or style.floor
end

local EDGES = { high = "top", low = "side", floor = "side", last = "last" }

-- The dark cell between what is on its two sides.
function PlanWalls:edgeBlock(x, y)
  local style, left, right = self.style, self:kind(x - 1, y), self:kind(x + 1, y)
  if left and right then
    if left == "floor" then return style.right[right == "last" and "foot" or right] or style.right.side end
    return style.left[left == "last" and "foot" or left] or style.left.side
  end
  if right then return style.left[EDGES[right]] end
  if left then return style.right[EDGES[left]] end
end

-- The number of the block of a cell, nil where it is dark.
function PlanWalls:block(x, y)
  local kind, inner = self:kind(x, y), PlanWalls.inner(self.plan, x, y)
  if inner == "low" or inner == "high" then return self.style[inner] end
  if kind == "floor" or kind == "last" then return self:floorBlock(x, y, kind) end
  if kind then return self.style[kind] end
  return self:edgeBlock(x, y)
end

return PlanWalls
