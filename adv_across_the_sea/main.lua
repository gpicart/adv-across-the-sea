-- A Tale Across the Sea: Kanto inside Emerald (docs/dev/plan.md).
--
-- Emerald is the game that runs.  Each region of src/Regions.lua is read
-- from the player's own import of its game (src/RegionImport.lua) and added
-- to Emerald's data when the game is ready, before the title screen:
--
--   * its files, found through Emerald's own cache (src/RegionCache.lua);
--   * its maps, built by the engine's own code (src/RegionMaps.lua,
--     src/AsGame.lua);
--   * the people on them (src/RegionPeople.lua);
--   * doors that open and tiles that move (src/RegionDoors.lua,
--     src/RegionTiles.lua).
--
-- Other mods: `mod.find("adv_across_the_sea").exports.regionOf(mapId)` is
-- "kanto", or nil on Emerald's own maps.

local MODULES = {
  "Regions", "RegionImport", "AsGame", "RegionCache", "RegionMaps", "RegionPeople", "RegionDoors",
  "RegionTiles",
}

-- The mod's own modules by name; `src` is the folder as `require` takes it.
local function loadModules(src)
  local m = {}
  for _, name in ipairs(MODULES) do m[name] = require(src .. name) end
  return m
end

-- The engine's modules the steps below use.
local function loadEngine()
  local RomImporter = require("src.import.RomImporter")
  return {
    CacheFs = require("src.import.CacheFs"),
    GameVersion = require("src.core.GameVersion"),
    Versions = require("src.import.gba.versions"),
    Dataset = require("src.core.game3.dataset"),
    Constants = require("src.core.game3.constants"),
    Doors = require("src.core.game3.doors"),
    Interactions = require("src.core.game3.scripting.interaction_scripts"),
    Map = require("src.core.game3.map"),
    OwSprites = require("src.core.game3.ow_sprites"),
    Profile = require("src.core.game3.profile"),
    Space = require("src.core.game3.scripting.space"),
    Tiles = require("src.core.game3.tileset_native"),
    TileAnimation = require("src.core.game3.tileset_anim"),
    isReady = RomImporter.isReady,
  }
end

local function findImport(m, engine, region)
  local import = m.RegionImport.find(region, engine)
  if import then return import end
  error(("%s needs your own %s ROM: import it in the launcher, then start again"):format(
    region.name, region.gamesText), 0)
end

local function ownsMap(m, region)
  return function(mapId) return type(mapId) == "string" and m.RegionCache.ownsMap(region, mapId) end
end

-- What is changed once, whatever number of games are started.
local function installSeams(m, engine, region, import)
  local owns = ownsMap(m, region)
  m.RegionCache.install(engine.Dataset.cache(), region, import)
  m.RegionPeople.wrapSprites(region, engine.Space)
  m.RegionTiles.install(engine.TileAnimation, engine.Map, owns)
  m.RegionDoors.install(engine.Doors, m.RegionDoors.adapt(region, import:table("doors/manifest.lua")), owns,
    function() return engine.Map.current end)
end

-- What is added to the game's data.
local function addRegion(m, engine, region, import, game)
  local Dataset, bundle = engine.Dataset, engine.Space.ensureBundle(nil)
  local cache = Dataset.cache()
  local maps = m.RegionMaps.install(region, function()
    return m.AsGame.run(engine, import.game, function() return Dataset.buildMaps() end)
  end, game.data.maps, function(own) Dataset.attachMidLayouts(own, cache) end)
  local movements = m.RegionPeople.movementMap(engine.Constants.of(import.game),
    engine.Constants.of(engine.GameVersion.get()))
  m.RegionPeople.install(region, movements, import:table("scripts/events.lua"), maps, bundle)
  engine.Space.attachEventsToMaps(maps, bundle)
  m.RegionMaps.addBehaviors(region, import, engine.Interactions)
  m.RegionMaps.addPrefixes(region, engine.Profile.active().map.prefixes)
end

-- The engine gives its tiles and sprites a cache of their own when it loads;
-- they are given the one that has the regions.
local function useSharedCache(engine)
  local cache = engine.Dataset.cache()
  engine.Tiles.install(cache)
  engine.OwSprites.install(cache)
end

return function(mod)
  local m = loadModules(mod.path:gsub("[/\\]", ".") .. ".src.")
  local engine = loadEngine()
  local regions = {}
  for i, region in ipairs(m.Regions) do
    regions[i] = { region = region, import = findImport(m, engine, region) }
  end
  for _, row in ipairs(regions) do installSeams(m, engine, row.region, row.import) end
  mod.events:on("game.ready", function(event)
    for _, row in ipairs(regions) do addRegion(m, engine, row.region, row.import, event.game) end
    useSharedCache(engine)
  end)
  mod.exports = mod.exports or {}
  mod.exports.regionOf = function(mapId)
    for _, region in ipairs(m.Regions) do
      if ownsMap(m, region)(mapId) then return region.id end
    end
  end
end
