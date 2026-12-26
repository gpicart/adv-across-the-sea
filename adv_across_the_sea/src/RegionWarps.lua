-- Going from place to place by number: a script names a map by its group and
-- its place in it, and a Pokemon Center by its number.
local RegionWarps = {}

local GROUPS, MAPS = 99, 255

-- Every map of the region by group and number, asked to the engine while it
-- plays the region's game (src/AsGame.lua).
function RegionWarps.read(mapIdFor)
  local out = {}
  for group = 0, GROUPS do
    for number = 0, MAPS do
      local id = mapIdFor(group, number)
      if id then
        out[group] = out[group] or {}
        out[group][number] = id
      end
    end
  end
  return out
end

-- The maps its own game calls `names`, asked the same way.
function RegionWarps.named(catalog, names)
  local out = {}
  for _, name in ipairs(names) do out[#out + 1] = catalog.pretToEngine(name) end
  return out
end

-- The maps of a region written here are all in one group, in their order.
function RegionWarps.numberOf(region, mapId)
  for number, place in ipairs(region.places) do
    if place.id == mapId then return number end
  end
  error("no place is called " .. tostring(mapId))
end

function RegionWarps.written(region)
  local group = {}
  for number, place in ipairs(region.places) do group[number] = place.id end
  return { [0] = group }
end

function RegionWarps.install(region, maps, catalog)
  local own = catalog.mapIdFor
  function catalog.mapIdFor(group, number, ...)
    local row = maps[(tonumber(group) or 0) - region.mapGroups]
    if row then return row[tonumber(number)] end
    return own(group, number, ...)
  end
end

-- Where the player wakes up after losing.
function RegionWarps.installHeals(heals, healLocations)
  local own = healLocations.get
  function healLocations.get(id)
    local place = heals[tonumber(id)]
    if not place then return own(id) end
    return { map = place.map, x = place.x, y = place.y, healerLocalId = place.healerLocalId }
  end
end

-- The places of the region's import, by the numbers its scripts give.
function RegionWarps.heals(numbers, whiteout)
  local out = {}
  for key, row in pairs(whiteout) do out[numbers:heal(row.id or key)] = row end
  return out
end

-- Where Fly lands in each of the region's places, by the place's name.
function RegionWarps.installFly(places, field)
  local own = field.flyDestination
  function field.flyDestination(section)
    return own(section) or places[section]
  end
end

return RegionWarps
