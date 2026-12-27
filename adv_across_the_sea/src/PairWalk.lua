-- The way of a trainer to the player's side: the shortest one that a person
-- on foot, or in the water, can walk.
local PairWalk = {}

PairWalk.STEPS = 12 -- at most

local WAYS = { { "down", 0, 1 }, { "up", 0, -1 }, { "left", -1, 0 }, { "right", 1, 0 } }

local function key(x, y) return x .. "," .. y end

local function isBeside(cell, player)
  return math.abs(cell.x - player.x) + math.abs(cell.y - player.y) == 1
end

local function stepsTo(cell)
  local steps = {}
  while cell.from do
    table.insert(steps, 1, { kind = "step", dir = cell.dir })
    cell = cell.from
  end
  return steps
end

-- The steps from `start` to a cell beside `player` that is not `taken`, or
-- nil.  `canStep(x, y, from, dir)`: whether one may go there.  All three are
-- cells, { x, y }.
function PairWalk.find(start, player, taken, canStep)
  local queue, seen = { { x = start.x, y = start.y, count = 0 } }, { [key(start.x, start.y)] = true }
  seen[key(player.x, player.y)], seen[key(taken.x, taken.y)] = true, true
  local at = 1
  while queue[at] do
    local cell = queue[at]
    at = at + 1
    if isBeside(cell, player) then return stepsTo(cell) end
    for _, way in ipairs(cell.count < PairWalk.STEPS and WAYS or {}) do
      local x, y = cell.x + way[2], cell.y + way[3]
      if not seen[key(x, y)] and canStep(x, y, cell, way[1]) then
        seen[key(x, y)] = true
        queue[#queue + 1] = { x = x, y = y, count = cell.count + 1, from = cell, dir = way[1] }
      end
    end
  end
  return nil
end

return PairWalk
