-- Dolls and cushions are people of the map, and a map keeps fourteen for them.
-- Those that are more are seen too: each is one of the engine's own passing
-- people, made on coming in and gone when it is put away.
local MoreDolls = {}
MoreDolls.__index = MoreDolls

local OWNER = "adv_across_the_sea:dolls"
local STILL = 8 -- how they move
local HOLDS = { "HOLDS_SMALL_DECORATION", "HOLDS_LARGE_DECORATION" }

-- `engine`: Decorations, Map, Objects, Runtime and SecretBase.
function MoreDolls.new(engine) return setmetatable({ engine = engine, seen = {} }, MoreDolls) end

function MoreDolls:clear()
  for _, doll in ipairs(self.seen) do self.engine.Objects.removeRuntimeObject(doll.id, OWNER) end
  self.seen = {}
end

function MoreDolls:add(decoration, x, y)
  local id, problem = self.engine.Objects.addRuntimeObject(self.engine.Map.current, { x = x, y = y, elevation = 3,
    graphicsId = self.engine.Decorations.info(decoration).tiles[1], movementType = STILL, rangeX = 0, rangeY = 0 },
    OWNER)
  if not id then error("no place for a doll: " .. tostring(problem)) end
  self.seen[#self.seen + 1] = { id = id, x = x, y = y }
end

function MoreDolls:removeAt(x, y)
  for i, doll in ipairs(self.seen) do
    if doll.x == x and doll.y == y then
      self.engine.Objects.removeRuntimeObject(doll.id, OWNER)
      return table.remove(self.seen, i)
    end
  end
end

-- Those of the room the player is in, `{ decoration, x, y }`, that the engine
-- shows: the ones on something that holds them.
function MoreDolls:shown(grid)
  local session = self.engine.Runtime.getSession()
  local decor, base, out = self.engine.Decorations, self.engine.SecretBase, {}
  local list = decor.context(session, true)
  local items, pos = list.items, list.pos
  if base.curMapIsSecretBase(session) then
    local own = base.base(session, self.whose())
    items, pos = own.decorations, own.decorationPositions
  end
  for i, id in ipairs(items) do
    if id ~= 0 and decor.isSprite(id) then
      local x, y = decor.decodePos(pos[i])
      local behavior = grid.behavior(x, y)
      if decor.isBeh(behavior, HOLDS[1]) or decor.isBeh(behavior, HOLDS[2]) then out[#out + 1] = { id, x, y } end
    end
  end
  return out
end

function MoreDolls:wrapShowing()
  local base = self.engine.SecretBase
  local init, hide, set = base.initDecorationSprites, base.hideDecorationSprites, base.setDecoration
  function base.initDecorationSprites(counter, session, grid, ...)
    self:clear()
    grid = grid or base.fieldGrid()
    local count, spawned = init(counter, session, grid, ...)
    local shown = self:shown(grid)
    for i = #spawned + 1, #shown do self:add(unpack(shown[i])) end
    return count, spawned
  end
  function base.hideDecorationSprites(...)
    self:clear()
    return hide(...)
  end
  function base.setDecoration(id, x, y, ...)
    local who = set(id, x, y, ...)
    if not who then self:add(id, x, y) end
    return who
  end
end

-- Whether the map has the people for dolls: a base, the bedroom or a house.
function MoreDolls:isForDolls(session)
  local first, last = self.engine.SecretBase.decorationFlagRange(session)
  local count = 0
  for _, who in ipairs(self.engine.Objects._defs or {}) do
    local flag = tonumber(who.flag or who.flagId) or 0
    if flag >= first and flag <= last then count = count + 1 end
  end
  return count == last - first + 1
end

-- A saved game that goes on in a base has its people where the save says, some
-- of them out of place and none past the fourteen: they are shown again.
function MoreDolls:wrapGoingOn()
  local base = self.engine.SecretBase
  local onMapLoad = base.onMapLoad
  function base.onMapLoad(session, map, how, ...)
    local result = onMapLoad(session, map, how, ...)
    if result and how == "continue" and self:isForDolls(session) then
      base.hideDecorationSprites(session)
      base.initDecorationSprites(0, session)
    end
    return result
  end
end

-- One of the fourteen is taken from the map by its flag; these have none.
function MoreDolls:wrapPutAway()
  local decor = self.engine.Decorations
  local iterate = decor.putAwayIteration
  function decor.putAwayIteration(list, marked, i)
    local mark = marked[i + 1]
    local place = mark and list.pos[mark.idx]
    local result = iterate(list, marked, i)
    if mark and not mark.flagId and list.items[mark.idx] == 0 then self:removeAt(decor.decodePos(place)) end
    return result
  end
end

-- `whose()`: the number of the SECRET BASE the player is in.  Before
-- src/HomeDecor.lua, which tells the engine what stands in a house.
function MoreDolls:install(whose)
  self.whose = whose
  self:wrapShowing()
  self:wrapGoingOn()
  self:wrapPutAway()
end

return MoreDolls
