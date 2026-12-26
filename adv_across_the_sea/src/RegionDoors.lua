-- The doors that open on a region's maps.  The engine keeps one list, the
-- game's own; on a region's map it is given the region's.
local RegionDoors = {}

-- The region's list with its tag on every name: a door called the same in
-- two games is two doors, and its picture is read from the right import.
function RegionDoors.adapt(region, manifest)
  local doors, byBlock = {}, {}
  for name, door in pairs(manifest.doors) do
    local out = {}
    for key, value in pairs(door) do out[key] = value end
    out.file = region.tag .. door.file
    doors[region.tag .. name] = out
  end
  for block, door in pairs(manifest.by_mid) do
    local out = {}
    for key, value in pairs(door) do out[key] = value end
    out.tile = region.tag .. door.tile
    byBlock[block] = out
  end
  return { doors = doors, by_mid = byBlock }
end

-- `ownsMap(id)`; `currentMap()` is the one being walked, which the engine
-- looks at before the one it is asked about.  `manifest` is the region's list,
-- or a function that gives that of a map.
function RegionDoors.install(engineDoors, manifest, ownsMap, currentMap)
  local find, draw = engineDoors.getDoorEntryAt, engineDoors.draw
  local function listOf(mapId) return type(manifest) == "function" and manifest(mapId) or manifest end
  -- `work` with the region's list in place of the game's.
  local function withList(mapId, work, ...)
    local list, loaded = engineDoors._manifest, engineDoors._manifestLoaded
    engineDoors._manifest, engineDoors._manifestLoaded = listOf(mapId), true
    local ok, a, b = pcall(work, ...)
    engineDoors._manifest, engineDoors._manifestLoaded = list, loaded
    if not ok then error(a, 0) end
    return a, b
  end
  function engineDoors.getDoorEntryAt(mapId, x, y)
    local walked = currentMap() or mapId
    if ownsMap(walked) then return withList(walked, find, mapId, x, y) end
    return find(mapId, x, y)
  end
  function engineDoors.draw(...)
    local anim = engineDoors._activeAnim
    if anim and ownsMap(anim.mapId) then return withList(anim.mapId, draw, ...) end
    return draw(...)
  end
end

return RegionDoors
