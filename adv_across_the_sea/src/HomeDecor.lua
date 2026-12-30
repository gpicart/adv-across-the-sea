-- The player's houses are decorated as a SECRET BASE is: with Emerald's own
-- screen, rules and decorations.  The engine asks three things only of a base
-- and of the player's bedroom, and here they are answered for a house too:
-- what stands in it, what of the player's stands somewhere, and that it is
-- drawn on coming in.  What a house has is kept in this mod's part of the
-- save, as the game keeps that of a base: Emerald's numbers and their places.
local HomeDecor = {}
HomeDecor.__index = HomeDecor

local KEY = "homeDecor"
local SPRITES = 14 -- people a map keeps for dolls and cushions
local ON_STEP = "SECRET_BASE" -- balloons, notes and the rest that is stepped on
local OFF = "SecretBase_EventScript_PCCancel"

-- `rooms`: a src/DecoratedRoom.lua by map; `save`: the mod's own values.
-- `engine`: Behaviors, Ctx, DecorBox, DecorScreen, Decorations, Field, Map, SecretBase
-- and Tiles.
function HomeDecor.new(engine, rooms, save)
  return setmetatable({ engine = engine, rooms = rooms, save = save }, HomeDecor)
end

-- Whether that map is one of the houses of `region` that can be decorated.
function HomeDecor.decorates(region, mapId)
  for _, place in ipairs(region.places) do
    if place.id == mapId then return place.decor ~= nil end
  end
  return false
end

function HomeDecor:here() return self.rooms[self.engine.Map.current] end

-- What stands in a house, as the engine wants it: `items` and `pos`, which it
-- changes in place.
function HomeDecor:list(mapId)
  local all = self.save:get(KEY)
  if not all then
    all = {}
    self.save:set(KEY, all)
  end
  all[mapId] = all[mapId] or { items = {}, pos = {} }
  local own, size = all[mapId], self.engine.Decorations.MAX_SECRET_BASE
  for i = 1, size do own.items[i], own.pos[i] = own.items[i] or 0, own.pos[i] or 0 end
  return { items = own.items, pos = own.pos, size = size, isPlayerRoom = false }
end

-- Several changes, and then the pictures once.
function HomeDecor:together(work, ...)
  local room, was = self:here(), self.isBusy
  self.isBusy = true
  local result = work(...)
  self.isBusy = was
  if room and not was then room:refresh() end
  return result
end

-- A block of a base put in a house is the house's own with that on it.
function HomeDecor:wrapBlocks()
  local field, first = self.engine.Field, self.engine.Decorations.PRIMARY
  local put = field.setMetatile
  function field.setMetatile(x, y, block, ...)
    local room = self:here()
    if not room or type(block) ~= "number" then return put(x, y, block, ...) end
    if block >= first then
      block = room:put(x, y, block - first)
      if not self.isBusy then room:refresh() end
    else
      room:clear(x, y)
    end
    return put(x, y, block, ...)
  end
  local base = self.engine.SecretBase
  local fieldGrid = base.fieldGrid
  function base.fieldGrid()
    local grid, room = fieldGrid(), self:here()
    local metatile = grid.metatile
    function grid.metatile(x, y)
      local tile = room and room:tileAt(x, y)
      return tile and tile + first or metatile(x, y)
    end
    return grid
  end
end

function HomeDecor:countSprites(list)
  local count = 0
  for _, decor in ipairs(list.items) do
    if decor ~= 0 and self.engine.Decorations.isSprite(decor) then count = count + 1 end
  end
  return count
end

-- A base has its dolls and cushions on desks and mats only: in a house they
-- can be on the floor too, where nobody is and the way is not to be kept free.
function HomeDecor:fitsOnFloor(grid, place, id)
  for x = place.x, place.x + self.engine.Decorations.dims(id) - 1 do
    if not self.engine.Decorations.isBeh(grid.behavior(x, place.y), "NORMAL")
      or grid.objectAt(x, place.y) ~= nil then return false end
  end
  return true
end

-- The engine shows those that are on something alone: here, all.
function HomeDecor:wrapDolls()
  local base, decor, behaviors = self.engine.SecretBase, self.engine.Decorations, self.engine.Behaviors
  local init = base.initDecorationSprites
  function base.initDecorationSprites(counter, session, grid, ...)
    if self:here() then
      grid = grid or base.fieldGrid()
      local behavior = grid.behavior
      function grid.behavior(x, y)
        local found = behavior(x, y)
        return decor.isBeh(found, "NORMAL") and behaviors.id("HOLDS_LARGE_DECORATION") or found
      end
    end
    return init(counter, session, grid, ...)
  end
end

function HomeDecor:wrapRules()
  local decor = self.engine.Decorations
  local context, showOnMap, canPlace = decor.context, decor.showOnMap, decor.canPlace
  function decor.context(...)
    local room = self:here()
    return room and self:list(room.place.id) or context(...)
  end
  function decor.showOnMap(...) return self:together(showOnMap, ...) end
  function decor.canPlace(grid, place, id)
    local room = self:here()
    if not room or not decor.isSprite(id) then return canPlace(grid, place, id) end
    if self:countSprites(self:list(room.place.id)) >= SPRITES then return false end
    return canPlace(grid, place, id) or self:fitsOnFloor(grid, place, id)
  end
  self:wrapInUse(context)
end

-- Which places of the box of a kind are not in it: a piece is in the base, the
-- bedroom or one of the houses.
function HomeDecor:wrapInUse(context)
  local decor, box = self.engine.Decorations, self.engine.DecorBox
  local inUse = decor.inUse
  local function claim(items, first, second, id)
    for i = 1, #items do
      if items[i] == id and not first[i] and not second[i] then
        first[i] = true
        return
      end
    end
  end
  function decor.inUse(session, kind)
    local wrapped = decor.context
    decor.context = context
    local inBase, inRoom = inUse(session, kind)
    decor.context = wrapped
    local items = box.inventories(session)[kind]
    for mapId in pairs(self.rooms) do
      for _, id in ipairs(self:list(mapId).items) do
        if id ~= 0 then claim(items, inBase, inRoom, id) end
      end
    end
    return inBase, inRoom
  end
end

-- Everything where it was left; then `shown`, if there is one.
function HomeDecor:show(session)
  local decor, base, room = self.engine.Decorations, self.engine.SecretBase, self:here()
  room:empty()
  local list = self:list(room.place.id)
  self:together(function()
    local grid = base.fieldGrid()
    for i, id in ipairs(list.items) do
      if id ~= 0 and not decor.isSprite(id) then
        local x, y = decor.decodePos(list.pos[i])
        decor.showOnMap(grid, x, y, id)
      end
    end
  end)
  base.hideDecorationSprites(session)
  base.initDecorationSprites(0, session)
  self.engine.Ctx.setStepCallback(self.engine.Ctx.STEP_CB[ON_STEP], room.place.id)
  if self.shown then self.shown() end
end

function HomeDecor:wrapEntrance()
  local base = self.engine.SecretBase
  local onMapLoad = base.onMapLoad
  function base.onMapLoad(session, ...)
    local result = onMapLoad(session, ...)
    if self:here() then self:show(session) end
    return result
  end
end

-- Who a doll or a cushion is until one is put down, after the people of a
-- map's `events`.  `names`: Emerald's constants.
function HomeDecor.addDolls(events, names)
  local flag, look = names.flags.byName.FLAG_DECORATION_1, names.event_objects.byName.OBJ_EVENT_GFX_VAR_0
  for i = 0, SPRITES - 1 do
    local index = #events.objects + 1
    events.objects[index] = { localId = index, index = index, x = i, y = 0, elevation = 3, flag = flag + i,
      graphics = look + i, graphicsId = look + i, movement = "STAY", movementType = 8, range = "DOWN", rangeX = 0,
      rangeY = 0, kind = 0, trainerType = 0, trainerRange = 0, sight = 0 }
  end
end

-- Emerald's screen, with its `words` if there are others; `done()` when it is
-- left.
function HomeDecor:open(session, done)
  self.done = done
  self.engine.DecorScreen.open({ session = session, recordSecretBaseVisit = false, text = self.words })
end

-- Where a base would turn off its PC, a house goes back to its own.
function HomeDecor:wrapExit()
  local base = self.engine.SecretBase
  local startScript = base.startScript
  function base.startScript(name, ...)
    if name ~= OFF or not self:here() or not self.done then return startScript(name, ...) end
    local done = self.done
    self.done = nil
    done()
    return true
  end
end

-- The windows go with the hour, also with the player inside.
function HomeDecor:wrapPictures()
  local tiles, byPair = self.engine.Tiles, {}
  for _, room in pairs(self.rooms) do byPair[room.pair] = room end
  for _, name in ipairs({ "get", "prefetch" }) do
    local ask = tiles[name]
    tiles[name] = function(pair, ...)
      if byPair[pair] then byPair[pair]:watch() end
      return ask(pair, ...)
    end
  end
end

function HomeDecor:install()
  self:wrapPictures()
  self:wrapBlocks()
  self:wrapRules()
  self:wrapDolls()
  self:wrapEntrance()
  self:wrapExit()
end

return HomeDecor
