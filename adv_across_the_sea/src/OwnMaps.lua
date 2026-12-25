-- The maps of a region that is read from no game, added to Emerald's.
local OwnMaps = {}

-- Nobody and nothing on it yet.
local function events()
  return {
    objects = {}, bgEvents = {}, coordEvents = {}, warps = {},
    mapScripts = { onFrame = {}, onWarpIntoMap = {}, onDiveWarp = {} },
  }
end

-- The map as Emerald keeps it.  Its blocks are worked out when it is walked,
-- as the engine does with its own (dataset.lua, LazyDef).
function OwnMaps.define(region, place, blocks, engine, songs)
  local def = engine.Dataset.newMapDef(place.id, {
    width = blocks.grid.width, height = blocks.grid.height, kind = "town", environment = "TOWN",
    mapType = place.mapType, pair = region.tag .. place.id, connections = place.connections,
    allowRunning = 1, bikingAllowed = 1, allowEscaping = 0, showMapName = 0,
    music = songs[place.song],
  })
  def.region = region.id
  return setmetatable(def, { __index = function(own, key)
    if key ~= "midLayout" then return nil end
    local layout = engine.LayoutNative.fromDecoded(blocks:layout(), place.id, own.pair)
    rawset(own, key, layout)
    return layout
  end })
end

-- `import` is src/OwnImport.lua; `songs` are Emerald's by name
-- and `maps` the game's.
function OwnMaps.install(region, import, engine, songs, maps, bundle)
  local added = {}
  for _, place in ipairs(region.places) do
    local blocks = import.blocks[place.id]
    added[place.id] = OwnMaps.define(region, place, blocks, engine, songs)
    maps[place.id], bundle.events[place.id] = added[place.id], events()
    engine.Interactions.behaviors[region.tag .. place.id] = blocks:behaviors()
  end
  engine.Space.attachEventsToMaps(added, bundle)
end

return OwnMaps
