-- The people, signs, doors and scenes of a place of ours, as the engine keeps
-- them.  In the place's file:
--
--   people  { who, x, y, facing, talk = <steps> }: `who` is one of
--           src/JohtoCast.lua or a name of FireRed's (OBJ_EVENT_GFX_...).
--           `name` tells two of the same apart, `hidden` is the flag they are
--           not seen with, and `restless` looks around
--   signs   { x, y, <text or steps> }
--   scenes  { cells = { { x, y }, ... }, var, is, steps }: what happens when a
--           cell is stepped on while a variable has a value; without cells,
--           when the map is entered
--
-- src/OwnScripts.lua says what the steps are.
local folder = (...):gsub("[^.]+$", "")
local Doorways = require(folder .. "Doorways")

local OwnEvents = {}

local LAND = 3
local STAND = { up = 7, down = 8, left = 9, right = 10 } -- MOVEMENT_TYPE_FACE_
local LOOK_AROUND = 1

-- `sprite(who)`: their picture's number and the region it is read for.
local function person(index, row, sprite, flags, key)
  local graphics, region = sprite(row[1])
  return {
    localId = index, index = index, x = row[2], y = row[3], elevation = LAND, graphicsId = graphics,
    graphics = graphics, region = region, flag = row.hidden and assert(flags[row.hidden], row.hidden) or 0,
    scriptKey = key, movementType = row.restless and LOOK_AROUND or STAND[row[4]], movement = "STAY",
    range = row[4]:upper(), rangeX = 0, rangeY = 0, kind = 0, trainerType = 0, trainerRange = 0, sight = 0,
  }
end

local function numbers(place)
  local out = {}
  for i, row in ipairs(place.people or {}) do out[row.name or row[1]] = i end
  return out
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

-- `writer`: src/OwnScripts.lua.
function OwnEvents.of(region, place, writer, sprite)
  local start, ids, names = region.id .. ":" .. place.id .. ":", numbers(place), writer.names
  local out = { objects = {}, bgEvents = {}, coordEvents = {}, warps = Doorways.warps(place),
    mapScripts = { onFrame = {}, onWarpIntoMap = {}, onDiveWarp = {} } }
  for i, row in ipairs(place.people or {}) do
    local key = row.talk and writer:talk(start .. "person" .. i, ids, row.talk)
    out.objects[i] = person(i, row, sprite, names.flags, key)
  end
  for i, sign in ipairs(place.signs or {}) do
    out.bgEvents[i] = { x = sign[1], y = sign[2], elevation = 0, kind = 0, type = "sign",
      scriptKey = writer:sign(start .. "sign" .. i, ids, sign[3]) }
  end
  for i, scene in ipairs(place.scenes or {}) do
    local key = writer:scene(start .. "scene" .. i, ids, scene.steps)
    addScene(out, scene, key, assert(names.vars[scene.var], scene.var))
  end
  return out
end

return OwnEvents
