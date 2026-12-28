-- A game saved on a map that has changed since, as when a town gets two more
-- rows: the player may be inside a building, with no way out.  When a game is
-- loaded, whoever is in something solid and can't leave it goes to the
-- nearest cell from where one gets off the map.  Nobody else is moved.
local FreeGround = {}
FreeGround.__index = FreeGround

local WAYS = { { "down", 0, 1 }, { "up", 0, -1 }, { "left", -1, 0 }, { "right", 1, 0 } }

-- `steps` says where one gets to from a cell (src/WayOut.lua).
function FreeGround.new(engine, steps) return setmetatable({ engine = engine, steps = steps }, FreeGround) end

local function key(x, y) return x .. "," .. y end

function FreeGround:isSolid(x, y)
  local collision = self.engine.Collision
  return not collision.isWalkable(x, y) and not collision.isWater(x, y)
end

-- Whether another map goes on after the edge on that side.
function FreeGround:goesOn(side)
  local connections = self.engine.Connections
  for _, other in ipairs(connections.each(self.engine.Collision._mapDef)) do
    if other.dir == connections.cardinal(side) then return true end
  end
  return false
end

-- Whether one leaves the map from this cell: to the next map, or by a door in
-- it or beside it.
function FreeGround:isWayOut(x, y)
  local collision = self.engine.Collision
  if collision.warpAt(x, y) then return true end
  for _, way in ipairs(WAYS) do
    local nx, ny = x + way[2], y + way[3]
    if collision.warpAt(nx, ny) or not collision.inBounds(nx, ny) and self:goesOn(way[1]) then return true end
  end
  return false
end

-- Whether from `start` ({ x, y, height }) one gets off the map.  The cells
-- seen are noted in `seen`.
function FreeGround:leaves(start, seen)
  local queue, at = { start }, 1
  seen[key(start.x, start.y)] = true
  while queue[at] do
    local cell = queue[at]
    at = at + 1
    if self:isWayOut(cell.x, cell.y) then return true end
    for _, way in ipairs(WAYS) do
      local x, y = cell.x + way[2], cell.y + way[3]
      if not seen[key(x, y)] and self.steps:canEnter(cell, x, y, way[1]) then
        seen[key(x, y)] = true
        queue[#queue + 1] = self.steps:nextCell(cell, x, y)
      end
    end
  end
  return false
end

-- Whether the player is in something solid, and no step takes them to where
-- one leaves the map.
function FreeGround:isShutIn()
  local engine, player = self.engine, self.engine.Player
  local cell = { x = player.cellX, y = player.cellY, height = player.currentElevation or 0 }
  if not engine.Collision.inBounds(cell.x, cell.y) then return true end
  if not self:isSolid(cell.x, cell.y) then return false end
  local seen = { [key(cell.x, cell.y)] = true }
  for _, way in ipairs(WAYS) do
    local x, y = cell.x + way[2], cell.y + way[3]
    if not seen[key(x, y)] and engine.Collision.canEnter(engine.Runtime._game, x, y, { fromX = cell.x, fromY = cell.y,
      dir = way[1], elevation = cell.height }) and self:leaves(self.steps:nextCell(cell, x, y), seen) then
      return false
    end
  end
  return true
end

function FreeGround:isFree(x, y)
  local collision = self.engine.Collision
  return collision.isWalkable(x, y) and not collision.isWater(x, y) and not collision.warpAt(x, y)
    and not self.engine.Objects.blocks(x, y)
end

-- The free cells of the map, the nearest to x, y first; of two as near, the
-- lower one, which is before a building and not behind it.
function FreeGround:freeCells(x, y)
  local layout, out = self.engine.Collision._mapDef.midLayout, {}
  for row = 0, layout.height - 1 do
    for column = 0, layout.width - 1 do
      if self:isFree(column, row) then
        out[#out + 1] = { x = column, y = row, far = math.abs(column - x) + math.abs(row - y) }
      end
    end
  end
  table.sort(out, function(a, b)
    if a.far ~= b.far then return a.far < b.far end
    if a.y ~= b.y then return a.y > b.y end
    return a.x < b.x
  end)
  return out
end

function FreeGround:nearest()
  local collision, player, seen = self.engine.Collision, self.engine.Player, {}
  for _, cell in ipairs(self:freeCells(player.cellX, player.cellY)) do
    local height = collision.elevationAt(cell.x, cell.y) or 0
    cell.height = height == 15 and 0 or height
    if not seen[key(cell.x, cell.y)] and self:leaves(cell, seen) then return cell end
  end
end

function FreeGround:settle()
  local engine = self.engine
  local layout = engine.Collision._mapDef and engine.Collision._mapDef.midLayout
  if not layout or not self:isShutIn() then return end
  local cell, session = self:nearest(), engine.Runtime.getSession()
  if not cell then return end
  engine.Player.reset(cell.x, cell.y, engine.Player.facing)
  session.x, session.y = cell.x, cell.y
  engine.Player.syncSavePosition(engine.Runtime._game)
end

-- The engine tells it once the map is there, before its first frame.
function FreeGround:install(events)
  events:on("save.loaded", function() self:settle() end)
end

return FreeGround
