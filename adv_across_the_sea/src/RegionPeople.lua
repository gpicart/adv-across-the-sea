-- The people and objects that stand on a region's maps, with their numbers
-- moved to where Emerald keeps the region's.
local RegionPeople = {}

RegionPeople.VAR_SPRITE = 240 -- from here on the picture is read from a variable
local WANDER = "MOVEMENT_TYPE_WANDER_AROUND"

-- The two games number the ways of moving differently; the names agree.
-- One FireRed has and Emerald lacks walks about at the usual pace.
function RegionPeople.movementMap(from, to)
  local out = {}
  for id, name in pairs(from.movement.byId["MOVEMENT_TYPE_"]) do
    out[id] = to:id("movement", name) or to:id("movement", WANDER)
  end
  return out
end

local function copy(row)
  local out = {}
  for key, value in pairs(row) do out[key] = value end
  return out
end

local function moved(number, by)
  number = tonumber(number)
  return number and number > 0 and number + by or number
end

local function movedSprite(region, id)
  id = tonumber(id)
  if not id or id >= RegionPeople.VAR_SPRITE then return id end
  return id + region.sprites
end

-- One person.  What they say and do arrives with the region's scripts:
-- until then talking to them does nothing, and no trainer looks out for the
-- player.
function RegionPeople.adapt(region, movements, person)
  local out = copy(person)
  out.region = region.id
  out.graphicsId = movedSprite(region, person.graphicsId)
  out.graphics = movedSprite(region, person.graphics)
  out.flag = moved(person.flag, region.flags)
  out.movementType = movements[person.movementType] or person.movementType
  out.scriptKey, out.scriptPtr, out.trainerType = nil, nil, 0
  return out
end

-- The map's events as Emerald's script bundle holds them.  Signs, places
-- that start a scene and the maps' own scripts are empty until then too.
function RegionPeople.events(region, movements, events)
  local objects = {}
  for i, person in ipairs(events.objects or {}) do
    objects[i] = RegionPeople.adapt(region, movements, person)
  end
  return { objects = objects, bgEvents = {}, coordEvents = {}, mapScripts = {} }
end

-- Adds the events of every map in `maps` to the bundle.
function RegionPeople.install(region, movements, events, maps, bundle)
  for id in pairs(maps) do
    if events[id] then bundle.events[id] = RegionPeople.events(region, movements, events[id]) end
  end
end

-- The picture a person is drawn with.  Emerald's rule turns a number it does
-- not know into its own stand-in, so a region's person is worked out here.
function RegionPeople.wrapSprites(region, space)
  local resolve = space.resolveObjectGraphicsId
  function space.resolveObjectGraphicsId(person, neighbor)
    if not person or person.region ~= region.id then return resolve(person, neighbor) end
    local id = tonumber(person.graphicsId)
    if not id or id < RegionPeople.VAR_SPRITE or id >= region.sprites then return id end
    local own = resolve(person, neighbor)
    if own and own > region.lastSprite then own = region.badSprite end
    return own and own + region.sprites
  end
end

return RegionPeople
