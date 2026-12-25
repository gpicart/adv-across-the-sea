-- A region's maps: their size, exits, neighbours and tiles, read from its
-- own import by the engine's own code and added to Emerald's.
local RegionMaps = {}

-- The definitions as Emerald keeps them.  The song's number is the other
-- game's: no song until the region's music is in.
function RegionMaps.adapt(region, maps)
  local out = {}
  for id, def in pairs(maps) do
    def.pair = region.tag .. def.pair
    def.music = nil
    def.region = region.id
    out[id] = def
  end
  return out
end

-- What each block of the region's tilesets does when stepped on.  The
-- engine keeps the same numbering for every game.
function RegionMaps.addBehaviors(region, import, interactions)
  local pack = import:table("objects/pack.lua")
  for pair, behaviors in pairs(pack.behaviors) do
    interactions.behaviors[region.tag .. pair] = behaviors
  end
  if not interactions.layers then return end
  for pair, layers in pairs(pack.layers or {}) do
    interactions.layers[region.tag .. pair] = layers
  end
end

-- The engine tells a map of the game by how its id starts.
function RegionMaps.addPrefixes(region, prefixes)
  local known = {}
  for _, prefix in ipairs(prefixes) do known[prefix] = true end
  for _, prefix in ipairs(region.mapPrefixes) do
    if not known[prefix] then prefixes[#prefixes + 1] = prefix end
  end
end

-- Adds them to `into`, the game's maps.  `build` gives the region's own.
function RegionMaps.install(region, build, into, attachLayouts)
  local maps = RegionMaps.adapt(region, build())
  attachLayouts(maps)
  for id, def in pairs(maps) do into[id] = def end
  return maps
end

return RegionMaps
