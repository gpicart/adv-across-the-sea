-- Pushes a boulder to where the story wants it, a hole too.  adv-dex's bot
-- would walk over the hole on its way round the boulder; this one does not.
local S = require("tools.journey.helper")
local U = require("tests.drivers.util")
local Boulder = {}

local WAYS = { { "up", 0, -1 }, { "down", 0, 1 }, { "left", -1, 0 }, { "right", 1, 0 } }

local function doorsOf(game)
  local out = {}
  for _, warp in ipairs(game.data.maps[S.mapNow()].warps or {}) do out[warp.x .. "," .. warp.y] = true end
  return out
end

-- The floor as if the boulder were not there.
local function floorOf(game, boulder)
  local Collision = require("src.core.game3.collision")
  local x0, y0 = boulder.cellX, boulder.cellY
  return function(x, y, way)
    local tx, ty = x + way[2], y + way[3]
    if Collision.ledgeLanding(game, x, y, way[1]) then return false end
    local ok, why = Collision.canEnter(game, tx, ty, { fromX = x, fromY = y, dir = way[1],
      elevation = Collision.elevationAt(x, y) })
    return ok or why == "entity" and tx == x0 and ty == y0
  end
end

-- What one step leaves, `pushed` if the boulder rolls and the player stays.
local function step(at, way, goal, doors, isFree)
  local x, y = at.x + way[2], at.y + way[3]
  if doors[x .. "," .. y] or not isFree(at.x, at.y, way) then return end
  if x ~= at.bx or y ~= at.by then return { bx = at.bx, by = at.by, x = x, y = y, before = at } end
  local bx, by = x + way[2], y + way[3]
  local isGoal = bx == goal[1] and by == goal[2]
  if doors[bx .. "," .. by] and not isGoal or not isFree(x, y, way) then return end
  return { bx = bx, by = by, x = at.x, y = at.y, before = at, pushed = way[1] }
end

local function pushes(at)
  local out = {}
  while at do
    if at.pushed then table.insert(out, 1, { at.x, at.y, at.pushed }) end
    at = at.before
  end
  return out
end

-- The pushes, { x, y, <way> } from where the player stands, or nothing.
local function solve(first, goal, doors, isFree)
  local queue, seen = { first }, {}
  for _, at in ipairs(queue) do
    if at.bx == goal[1] and at.by == goal[2] then return pushes(at) end
    for _, way in ipairs(WAYS) do
      local after = step(at, way, goal, doors, isFree)
      local key = after and table.concat({ after.bx, after.by, after.x, after.y }, ",")
      if after and not seen[key] then
        seen[key], queue[#queue + 1] = true, after
      end
    end
  end
end

-- Tried again when a wild POKéMON comes in between.
local function pushOnce(game, boulder, push, doors)
  local x0, y0 = boulder.cellX, boulder.cellY
  for _ = 1, 4 do
    S.goTo(game, { push[1], push[2] }, { avoid = doors, settle = { limit = 30000 } })
    S.face(game, push[3])
    U.hold(game, push[3], 20)
    U.wait(40)
    S.settle(game, { limit = 30000 })
    if boulder.cellX ~= x0 or boulder.cellY ~= y0 or not boulder.visible then return true end
  end
  return false
end

-- With the player beside it and STRENGTH in use; false when there is no way.
function Boulder.push(game, id, x, y)
  local boulder, player, doors = S.object(id), require("src.core.game3.player"), doorsOf(game)
  local first = { bx = boulder.cellX, by = boulder.cellY, x = player.cellX, y = player.cellY }
  local path = solve(first, { x, y }, doors, floorOf(game, boulder))
  for _, push in ipairs(path or {}) do
    if not pushOnce(game, boulder, push, doors) then return false end
  end
  return path ~= nil
end

return Boulder
