-- The maps of a region that is read from no game, added to Emerald's.
local folder = (...):gsub("[^.]+$", "")
local CopiedCells = require(folder .. "CopiedCells")
local Doorways = require(folder .. "Doorways")
local HostLayout = require(folder .. "HostLayout")
local OwnEscapes = require(folder .. "OwnEscapes")
local OwnPlaces = require(folder .. "OwnPlaces")
local WestDoor = require(folder .. "WestDoor")

local OwnMaps = {}

local INSIDE = 8 -- constants/map_types.h

-- The sign with its name, which comes down when it is entered.
local function named(def, place)
  def.placeName = OwnPlaces.signOf(place)
  def.showMapName = def.placeName and 1 or 0
  return def
end

-- The map as Emerald keeps it.  Its blocks are worked out when it is walked,
-- as the engine does with its own (dataset.lua, LazyDef).
function OwnMaps.define(region, place, blocks, engine, songs, section)
  local inside = place.mapType == INSIDE
  local def = engine.Dataset.newMapDef(place.id, {
    width = blocks.grid.width, height = blocks.grid.height, warps = Doorways.warps(place),
    mapType = place.mapType, pair = region.tag .. place.id, connections = place.connections,
    allowRunning = inside and 0 or 1, bikingAllowed = inside and 0 or 1,
    allowEscaping = OwnEscapes.isAllowed(place.id) and 1 or 0,
    weather = place.weather, cave = place.dark and 1 or 0, music = songs[place.song],
    regionMapSectionId = section,
  })
  def.region = region.id
  return setmetatable(named(def, place), { __index = function(own, key)
    if key ~= "midLayout" then return nil end
    local layout = engine.LayoutNative.fromDecoded(blocks:layout(), place.id, own.pair)
    rawset(own, key, layout)
    return layout
  end })
end

-- An inside that is one of another region's, with its tiles: a POKéMON CENTER
-- is the same everywhere.  With a `painted` of its own, only its tiles are the
-- other's (src/HostLayout.lua).  The song is, too, unless it has its own.
function OwnMaps.like(region, place, host, section, songs)
  local def = { midLayout = host.midLayout }
  for key, value in pairs(host) do def[key] = value end
  def.id, def.name, def.region, def.regionMapSectionId = place.id, place.id, region.id, section
  def.warps, def.connections = Doorways.warps(place), {}
  def.music = songs[place.song] or def.music
  return named(def, place)
end

-- What the blocks do, and how each one is drawn: none goes over the people in
-- a way of its own (include/global.fieldmap.h, METATILE_LAYER_TYPE_NORMAL).
local function addBlocks(interactions, pair, behaviors)
  interactions.behaviors[pair] = behaviors
  if not interactions.layers then return end
  local layers = {}
  for number in pairs(behaviors) do layers[number] = 0 end
  interactions.layers[pair] = layers
end

-- With a door to the west that the other region's does not have.
local function openWest(def, place, maps, engine)
  local new = engine.LayoutNative.fromDecoded
  def.midLayout = WestDoor.layout(def, assert(maps[WestDoor.FROM]), place.west, place.id, new)
  def.width = def.midLayout.width
end

-- `import` is src/OwnImport.lua; `songs` are Emerald's by name and `maps` the
-- game's.  `bundle` has the events of the region's maps already.
-- `sectionOf(id)` is the number of a map's place (src/PlaceChart.lua).
function OwnMaps.install(region, import, engine, songs, maps, bundle, sectionOf)
  local added = {}
  for _, place in ipairs(region.places) do
    local blocks, section = import.blocks[place.id], sectionOf(place.id)
    if place.like then
      added[place.id] = OwnMaps.like(region, place, assert(maps[place.like], place.like), section, songs)
      if place.copies then
        local def = added[place.id]
        def.midLayout = CopiedCells.layout(def.midLayout, place.copies, place.id, engine.LayoutNative.fromDecoded)
      end
      if place.painted then
        local def, painted = added[place.id], place.painted
        def.width, def.height = painted.width, painted.height
        def.midLayout = HostLayout.of(painted, place.id, def.pair, engine.LayoutNative.fromDecoded)
      end
      if place.west then openWest(added[place.id], place, maps, engine) end
    else
      added[place.id] = OwnMaps.define(region, place, blocks, engine, songs, section)
      addBlocks(engine.Interactions, region.tag .. place.id, blocks:behaviors())
    end
    maps[place.id] = added[place.id]
  end
  engine.Space.attachEventsToMaps(added, bundle)
end

return OwnMaps
