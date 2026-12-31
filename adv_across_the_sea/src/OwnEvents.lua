-- The people, signs, doors and scenes of a place of ours, as the engine keeps
-- them.  In the place's file:
--
--   people  { who, x, y, facing, talk = <steps> }: `who` is one of
--           src/JohtoCast.lua, a name of FireRed's (OBJ_EVENT_GFX_...) or
--           `fruitTree` (src/FruitTrees.lua).
--           `floats` is for who is in the water without being a swimmer,
--           `name` tells two of the same apart, `hidden` is the flag they are
--           not seen with, `restless` looks around and `wanders` walks about.
--           `raised` is how many pixels over the floor, on some furniture
--           (src/DecorCounter.lua), and `lowered` how many it hangs under
--           its cell; what `isFlat` is walked on.
--           `tree` is the number of a bed of earth in the save, one of those
--           that Hoenn has (src/HomeGarden.lua).
--           `trainer` is their battle in the region's story, which begins when
--           they see the player `sight` cells away, and `talk` what they say
--           afterwards, after the steps of `won`; `before`, the steps before
--           the battle, for who has no `sight`; `found` is the item in a ball;
--           `same` = { map, number } does what that person of the region across
--           the sea does
--           A tree, a rock or a boulder with none of these does what those
--           of the region across the sea do
--   buried  { x, y, item, hidden = <flag> }: what only an ITEMFINDER tells
--   signs   { x, y, <text or steps> }, only for who looks to its `facing`, "left"
--           or "right", if it has one; or `same` = { map, number }, as a person
--   scenes  { cells = { { x, y }, ... }, var, is, steps }: what happens when a
--           cell is stepped on while a variable has a value; without cells,
--           when the map is entered
--   arrives steps that nobody sees, done before the people of the map are put
--   gates   what closes its ways for a time (src/RoomGates.lua)
--   later   { flag, { { x, y }, ... } }: cells of a cave whose things and door
--           are there only once the flag is set; before, they are its floor
--   scripts { <name> = <steps> }: those that something else starts, by the key
--           "<region>:<place>:<name>"
--
-- src/OwnScripts.lua says what the steps are.
local folder = (...):gsub("[^.]+$", "")
local Doorways = require(folder .. "Doorways")
local FruitTrees = require(folder .. "FruitTrees")
local MapGrid = require(folder .. "MapGrid")
local MapBlocks = require(folder .. "MapBlocks")
local MapThings = require(folder .. "MapThings")
local RoomBlocks = require(folder .. "RoomBlocks")
local RoomGates = require(folder .. "RoomGates")

local OwnEvents = {}

local WATER, OVER_ALL = 1, 13
local STAND = { up = 7, down = 8, left = 9, right = 10 } -- MOVEMENT_TYPE_FACE_
local LOOK_AROUND, WANDER, BERRY_TREE = 1, 2, 12
local TRAINER, HIDDEN_ITEM = 1, 7

local function movement(row)
  return row.tree and BERRY_TREE or row.restless and LOOK_AROUND or row.wanders and WANDER or STAND[row[4]]
end

-- Who is in the water is as low as who comes to them on a POKéMON; what stands
-- on furniture is not cut by the top of it.
local function level(place, row)
  if row.raised then return OVER_ALL end
  return (row.floats or row[1]:find("_WATER$")) and WATER or MapGrid.heightAt(place, row[2], row[3])
end

-- `sprite(who)`: their picture's number and the region it is read for.
local function person(place, index, row, sprite, flags, key)
  local graphics, region = sprite(row[1])
  return {
    localId = index, index = index, x = row[2], y = row[3], elevation = level(place, row), graphicsId = graphics,
    graphics = graphics, region = region, flag = row.hidden and assert(flags[row.hidden], row.hidden) or 0,
    scriptKey = key, movementType = movement(row), movement = "STAY",
    range = row[4]:upper(), rangeX = row.wanders and 1 or 0, rangeY = row.wanders and 1 or 0, kind = 0,
    trainerType = row.trainer and TRAINER or 0, trainerRange = row.sight or 0,
    sight = row.sight or 0, raised = row.raised or row.lowered and -row.lowered,
    isFlat = row.isFlat, berryTreeId = row.tree,
  }
end

-- Their numbers by name; `first`: how many were on the map already.
local function numbers(place, first)
  local out = {}
  for i, row in ipairs(place.people or {}) do out[row.name or row[1]] = first + i end
  return out
end

-- The key of what somebody says or does.
local function scriptOf(writer, key, ids, row)
  if row.trainer then
    return writer:trainer(key, ids, writer.names.fightOf(row.trainer), row.talk, row.won, row.before)
  end
  if row.same then return writer.names.scriptOf(row.same[1], row.same[2]) end
  if row.found then return writer:ball(key, row.found) end
  if row.talk then return writer:talk(key, ids, row.talk) end
  local obstacle = writer.names.obstacle -- a story without trees to cut has none
  return obstacle and obstacle(row[1])
end

local function signOf(writer, key, ids, sign)
  if sign.same then return writer.names.signOf(sign.same[1], sign.same[2]) end
  return writer:sign(key, ids, sign[3])
end

local function buried(place, row, names)
  local flag = assert(names.flags[row.hidden], row.hidden)
  return { type = "hidden_item", x = row[1], y = row[2], elevation = MapGrid.heightAt(place, row[1], row[2]),
    kind = HIDDEN_ITEM, flag = flag, hiddenItemId = flag, item = assert(names.items[row[3]], row[3]), quantity = 1,
    underfoot = false }
end

local function addScene(out, scene, key, var)
  if not scene.cells then
    table.insert(out.mapScripts.onFrame, { var = var, value = scene.is, script = key })
  end
  for _, cell in ipairs(scene.cells or {}) do
    table.insert(out.coordEvents, { x = cell[1], y = cell[2], elevation = 0, var = var, value = scene.is,
      scriptKey = key })
  end
end

-- What closes the ways of a room, or is in a cave only later, put as soon as
-- its map is there.
local function gates(place, writer, start)
  if not (place.gates or place.later) then return end
  local blocks = place.room and RoomBlocks.new(place) or MapBlocks.new(MapGrid.new(place), MapThings)
  return writer:gates(start .. "load", start .. RoomGates.SCRIPT, RoomGates.steps(blocks))
end

local SEEN_FROM = { right = 3, left = 4 } -- BG_EVENT_PLAYER_FACING_

-- `writer`: src/OwnScripts.lua; `before`: the people who are there already.
function OwnEvents.of(region, place, writer, sprite, before)
  before = before or {}
  local start, ids, names = region.id .. ":" .. place.id .. ":", numbers(place, #before), writer.names
  local out = { objects = { unpack(before) }, bgEvents = {}, coordEvents = {}, warps = Doorways.warps(place),
    mapScripts = { onLoad = gates(place, writer, start),
      onTransition = place.arrives and writer:quiet(start .. "arrives", ids, place.arrives),
      onFrame = {}, onWarpIntoMap = {}, onDiveWarp = {} } }
  for i, row in ipairs(place.people or {}) do
    local index = #before + i
    local who = person(place, index, row, sprite, names.flags, scriptOf(writer, start .. "person" .. i, ids, row))
    out.objects[index] = row[1] == FruitTrees.WHO and FruitTrees.plant(who, row, names.vars) or who
  end
  for i, sign in ipairs(place.signs or {}) do
    out.bgEvents[i] = { x = sign[1], y = sign[2], elevation = 0, kind = SEEN_FROM[sign.facing] or 0,
      type = "sign",
      scriptKey = signOf(writer, start .. "sign" .. i, ids, sign) }
  end
  for _, row in ipairs(place.buried or {}) do table.insert(out.bgEvents, buried(place, row, names)) end
  for i, scene in ipairs(place.scenes or {}) do
    local key = writer:scene(start .. "scene" .. i, ids, scene.steps)
    addScene(out, scene, key, assert(names.vars[scene.var], scene.var))
  end
  for name, steps in pairs(place.scripts or {}) do writer:scene(start .. name, ids, steps) end
  return out
end

return OwnEvents
