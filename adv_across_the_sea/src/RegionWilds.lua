-- The Pokemon that live in a region: the engine looks them up by the map's
-- name, and a cave's floor by its tileset.
local RegionWilds = {}

function RegionWilds.install(region, tables, encounterTypes, encounters, ownsMap)
  encounters.ensureLoaded()
  for mapId, wild in pairs(tables) do
    if ownsMap(mapId) then encounters._tables[mapId] = wild end
  end
  local types = encounters._encounterTypes or {}
  for pair, row in pairs(encounterTypes) do types[region.tag .. pair] = row end
  encounters.installEncounterTypes(types)
end

return RegionWilds
