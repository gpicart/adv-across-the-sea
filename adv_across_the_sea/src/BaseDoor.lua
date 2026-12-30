-- The YARD DOOR of a SECRET BASE: a frame on its wall that the player puts
-- where they like, as a poster (src/ClerkPlacing.lua), and walks into.  It
-- leads to the yard, and the mat of the yard back to it.  Nothing can be hung
-- over it, nor stand before it.
local folder = (...):gsub("[^.]+$", "")
local WallThings = require(folder .. "WallThings")

local BaseDoor = {}
BaseDoor.__index = BaseDoor

local STOPS = "SECRET_BASE_IMPASSABLE"

-- `engine`: Collision, Decorations, Map, Runtime and Warp; `bases`:
-- src/HoennBases.lua; `clerks`: src/HomeClerks.lua, that keeps its place;
-- `yard`: { id, mat }, the place.
function BaseDoor.new(engine, bases, clerks, yard)
  return setmetatable({ engine = engine, bases = bases, clerks = clerks, yard = yard }, BaseDoor)
end

-- Its cell in the base the player is in; the way in is from the one below.
function BaseDoor:cell()
  if self.bases:isHere() then return self.clerks:spot("door") end
end

function BaseDoor:isAt(x, y)
  local own, line = self:cell()
  return own ~= nil and own == x and line == y
end

function BaseDoor:isMat(x, y)
  local mat = self.yard.mat
  return self.engine.Map.current == self.yard.id and y == mat.y and (x == mat.x or x == mat.x + 1)
end

function BaseDoor:warp(game, map, x, y, way, from)
  local runtime = self.engine.Runtime
  self.engine.Warp.request(runtime._mod, game or runtime._game, map, x, y, way,
    { fade = true, door = false, doorX = from.x, doorY = from.y })
  return true
end

function BaseDoor:goOut(game, x, y)
  local mat = self.yard.mat
  return self:warp(game, self.yard.id, mat.x, mat.y, "up", { x = x, y = y })
end

-- Nobody should be in the yard with no door, but whoever is can go.
function BaseDoor:goOutdoors(game, x, y)
  local out = self.engine.Runtime.getSession().dynamicWarp
  if not (out and out.map) then return false end
  return self:warp(game, out.map, out.x, out.y, "down", { x = x, y = y })
end

function BaseDoor:goBack(game, x, y)
  local map = self.bases:mapId()
  local door = map and self.clerks:placeIn(self.bases.HOME, "door", map)
  if not door then return self:goOutdoors(game, x, y) end
  self.bases:keepPc()
  return self:warp(game, map, door.x, door.y + 1, "down", { x = x, y = y })
end

function BaseDoor:wrapWalking()
  local collision = self.engine.Collision
  local canEnter, tryWarpAt, isArrowWarp = collision.canEnter, collision.tryWarpAt, collision.isArrowWarp
  function collision.canEnter(game, x, y, opts, ...)
    if opts and opts.dir == "up" and opts.fromX == x and self:isAt(x, y) then return true end
    return canEnter(game, x, y, opts, ...)
  end
  function collision.isArrowWarp(game, x, y, dir)
    if dir == "down" and self:isMat(x, y) then return { x = x, y = y } end
    return isArrowWarp(game, x, y, dir)
  end
  function collision.tryWarpAt(game, x, y, facing, opts)
    if self:isAt(x, y) then return self:goOut(game, x, y) end
    if opts and opts.arrow and self:isMat(x, y) then return self:goBack(game, x, y) end
    return tryWarpAt(game, x, y, facing, opts)
  end
end

-- A mat can lie before it; anything that stops who walks cannot.
local function isInTheWay(decor, thing, tile)
  if thing.permission ~= decor.PERM.PASS_FLOOR then return true end
  return decor.isBeh(decor.tileBehavior(tile), STOPS)
end

-- Whether a decoration put there would cover the door or its way in.
function BaseDoor:isCovered(place, id)
  local x, y = self:cell()
  if not x then return false end
  local decor = self.engine.Decorations
  local column, line, high = WallThings.pieceOver(decor, place, id, x, y)
  if not column then return false end
  if line >= 0 and line < high then return true end
  if line ~= -1 then return false end
  local thing = decor.info(id)
  return isInTheWay(decor, thing, thing.tiles[column + 1] or 0)
end

-- After src/ClerkPlacing.lua, so that no clerk stands before it either.
-- `isDoor(id)`: whether what is in hand is the door itself.
function BaseDoor:wrapRules(isDoor)
  local decor = self.engine.Decorations
  local canPlace = decor.canPlace
  function decor.canPlace(grid, place, id)
    if isDoor(id) then return WallThings.fits(self.engine, grid, place.x, place.y) end
    return not self:isCovered(place, id) and canPlace(grid, place, id)
  end
end

function BaseDoor:install(isDoor)
  self:wrapWalking()
  self:wrapRules(isDoor)
end

return BaseDoor
