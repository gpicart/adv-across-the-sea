-- The people, signs and places of a region's maps, with their names and
-- numbers where Emerald keeps the region's.
local RegionScripts = require((...):gsub("[^.]+$", "") .. "RegionScripts")

local RegionPeople = {}

RegionPeople.VAR_SPRITE = 240 -- from here on the picture is read from a variable

local function movedSprite(region, id)
  id = tonumber(id)
  if not id or id >= RegionPeople.VAR_SPRITE then return id end
  return id + region.sprites
end

local function adaptPerson(region, numbers, person)
  person.region = region.id
  person.graphicsId = movedSprite(region, person.graphicsId)
  person.graphics = movedSprite(region, person.graphics)
  person.movementType = numbers:movement(person.movementType)
  -- 1 and 3 are trainers; a boulder over a hole has here the flag of the one
  -- that is then seen on the floor below (pokefirered/src/event_object_movement.c:2546).
  person.trainerType = numbers:flag(person.trainerType)
end

-- A map's events as Emerald's script bundle holds them.
function RegionPeople.events(region, numbers, events)
  local out = RegionScripts.events(region, numbers, events)
  for _, person in ipairs(out.objects or {}) do adaptPerson(region, numbers, person) end
  out.music = numbers:song(events.music)
  return out
end

-- Adds the events of every map in `maps` to the bundle.
function RegionPeople.install(region, numbers, events, maps, bundle)
  for id in pairs(maps) do
    if events[id] then bundle.events[id] = RegionPeople.events(region, numbers, events[id]) end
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
