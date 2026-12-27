-- The way of a trainer to the player's side, or out of the map: the shortest
-- one that a person on foot, or in the water, can walk.
local PairWalk = {}

PairWalk.STEPS = 16 -- at most, to the player
local WAY_OUT = 40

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

-- The steps from `start` to the first cell that `isThere`, or nil; `most` at
-- most, and none on the cells of `taken`.  `canStep(x, y, from, dir)`: whether
-- one may go there.
local function search(start, isThere, taken, canStep, most)
  local queue, seen = { { x = start.x, y = start.y, count = 0 } }, { [key(start.x, start.y)] = true }
  for _, cell in ipairs(taken) do seen[key(cell.x, cell.y)] = true end
  local at = 1
  while queue[at] do
    local cell = queue[at]
    at = at + 1
    if isThere(cell) then return stepsTo(cell) end
    for _, way in ipairs(cell.count < most and WAYS or {}) do
      local x, y = cell.x + way[2], cell.y + way[3]
      if not seen[key(x, y)] and canStep(x, y, cell, way[1]) then
        seen[key(x, y)] = true
        queue[#queue + 1] = { x = x, y = y, count = cell.count + 1, from = cell, dir = way[1] }
      end
    end
  end
  return nil
end

-- To a cell beside `player` that is not `taken`.  All are cells, { x, y }.
function PairWalk.find(start, player, taken, canStep)
  return search(start, function(cell) return isBeside(cell, player) end, { player, taken }, canStep, PairWalk.STEPS)
end

-- To the cell `goal`, not through the player.
function PairWalk.to(start, goal, player, canStep)
  return search(start, function(cell) return cell.x == goal.x and cell.y == goal.y end, { player }, canStep, WAY_OUT)
end

return PairWalk
