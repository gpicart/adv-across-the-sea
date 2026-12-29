-- Puts the houses that the player can buy (src/Homes.lua) in the game: their
-- rooms, what is said in them, and the buildings in their cities.
local folder = (...):gsub("[^.]+$", "")
local CeladonHouse = require(folder .. "CeladonHouse")
local OwnEvents = require(folder .. "OwnEvents")
local OwnImport = require(folder .. "OwnImport")
local OwnMaps = require(folder .. "OwnMaps")
local OwnScripts = require(folder .. "OwnScripts")
local OwnVisits = require(folder .. "OwnVisits")
local RegionCache = require(folder .. "RegionCache")
local RegionWarps = require(folder .. "RegionWarps")
local RoomPcs = require(folder .. "RoomPcs")

local OwnHomes = {}
OwnHomes.__index = OwnHomes

-- Nobody is drawn for them.
local NOBODY = { exists = function() return false end, read = function() end }

-- `kanto`: its row, for its people and its city.
function OwnHomes.new(region, engine, kanto)
  local self = setmetatable({ region = region, engine = engine, kanto = kanto, flags = {}, vars = {},
    names = engine.Constants.of(engine.GameVersion.get()) }, OwnHomes)
  for name, id in pairs(region.story.flags) do self.flags[name] = region.flags + id end
  for name, id in pairs(region.story.vars) do self.vars[name] = region.vars + id end
  return self
end

function OwnHomes:isSet(name)
  return self.engine.Flags.getFlag(self.engine.Space.getStore(), nil, self.flags[name]) == true
end

-- `things` and `tiles` are as in src/OwnImport.lua.
function OwnHomes:install(things, tiles)
  local region, engine = self.region, self.engine
  self.import = OwnImport.new(region, things, tiles, NOBODY)
  RegionCache.install(engine.Dataset.cache(), region, self.import)
  RegionWarps.install(region, RegionWarps.written(region), engine.MapCatalog)
  RoomPcs.install(engine, region.places)
  CeladonHouse.lock(engine.Collision, function() return self:isSet(CeladonHouse.SOLD) end)
end

-- What a step can name (src/OwnScripts.lua).
function OwnHomes:words()
  local names = self.names
  return { flags = self.flags, vars = self.vars, items = names.items.byName, songs = names.songs.byName,
    specials = names.specials.byName }
end

function OwnHomes:sprite(who)
  local region, numbers = self.kanto.region, self.kanto.numbers.from.event_objects.byName
  return assert(numbers[who], who) + region.sprites, region.id
end

function OwnHomes:writeEvents(bundle)
  local out = { scripts = {}, texts = {} }
  local writer, sprite = OwnScripts.new(self:words(), out), function(who) return self:sprite(who) end
  for _, place in ipairs(self.region.places) do
    bundle.events[place.id] = OwnEvents.of(self.region, place, writer, sprite)
  end
  OwnVisits.add(self.region, bundle.events, writer, sprite)
  for name, rows in pairs(out.scripts) do rawset(bundle.scripts, name, rows) end
  for name, words in pairs(out.texts) do bundle.text[name] = self.engine.TextIR.fromAscii(words) end
end

-- When the game is ready; `maps`: the game's.
function OwnHomes:addAll(maps)
  local engine = self.engine
  local bundle = engine.Space.ensureBundle(nil)
  self:writeEvents(bundle)
  OwnMaps.install(self.region, self.import, engine, self.names.songs.byName, maps, bundle, function() end)
  CeladonHouse.build(maps)
  engine.Space.attachEventsToMaps({ [CeladonHouse.MAP] = maps[CeladonHouse.MAP] }, bundle)
end

return OwnHomes
