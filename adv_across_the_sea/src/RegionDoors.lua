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

-- How far to move a door that does not fill its cell (src/OwnDoors.lua).  The
-- engine draws one higher than a cell from the cell above it on.
local CELL = 16
local function shift(door)
  if not (door and door.left) then return 0, 0 end
  return door.left, door.down + (door.frame_height > CELL and CELL or 0)
end

-- `ownsMap(id)`; `currentMap()` is the one being walked, which the engine
-- looks at before the one it is asked about.  `manifest` is the region's list,
-- or a function that gives that of a map.
function RegionDoors.install(engineDoors, manifest, ownsMap, currentMap)
  local find, draw = engineDoors.getDoorEntryAt, engineDoors.draw
  local function listOf(mapId) return type(manifest) == "function" and manifest(mapId) or manifest end
  -- The list each door was found in: while it opens the engine says that it is
  -- on the map behind it.
  local lists = {}
  -- `work` with a list of the region's in place of the game's.
  local function withList(own, work, ...)
    local list, loaded = engineDoors._manifest, engineDoors._manifestLoaded
    engineDoors._manifest, engineDoors._manifestLoaded = own, true
    local ok, a, b = pcall(work, ...)
    engineDoors._manifest, engineDoors._manifestLoaded = list, loaded
    if not ok then error(a, 0) end
    return a, b
  end
  function engineDoors.getDoorEntryAt(mapId, x, y)
    local walked = currentMap() or mapId
    if not ownsMap(walked) then
      local entry, door = find(mapId, x, y)
      if entry then lists[entry.tile] = nil end -- it is another region's now
      return entry, door
    end
    local own = listOf(walked)
    local entry, door = withList(own, find, mapId, x, y)
    if entry then lists[entry.tile] = own end
    return entry, door
  end
  function engineDoors.draw(cameraX, cameraY, ...)
    local anim = engineDoors._activeAnim
    local own = anim and lists[anim.tile]
    if not own then return draw(cameraX, cameraY, ...) end
    local left, down = shift(own.doors[anim.tile])
    return withList(own, draw, (cameraX or 0) - left, (cameraY or 0) - down, ...)
  end
end

return RegionDoors
