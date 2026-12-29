-- Puts the houses that the player can buy (src/Homes.lua) in the game: their
-- rooms, what is said in them, and the buildings in their cities.
local folder = (...):gsub("[^.]+$", "")
local CeladonHouse = require(folder .. "CeladonHouse")
local DecoratedRoom = require(folder .. "DecoratedRoom")
local HomeDecor = require(folder .. "HomeDecor")
local HomePc = require(folder .. "HomePc")
local OwnEvents = require(folder .. "OwnEvents")
local OwnImport = require(folder .. "OwnImport")
local OwnMaps = require(folder .. "OwnMaps")
local OwnScripts = require(folder .. "OwnScripts")
local OwnVisits = require(folder .. "OwnVisits")
local PiecePreview = require(folder .. "PiecePreview")
local PieceSheet = require(folder .. "PieceSheet")
local RegionCache = require(folder .. "RegionCache")
local RegionWarps = require(folder .. "RegionWarps")
local RoomPcs = require(folder .. "RoomPcs")

local OwnHomes = {}
OwnHomes.__index = OwnHomes

-- Nobody is drawn for them.
local NOBODY = { exists = function() return false end, read = function() end }

-- `kanto`: its row, for its people and its city; `save`: the mod's own values.
function OwnHomes.new(region, engine, kanto, save)
  local self = setmetatable({ region = region, engine = engine, kanto = kanto, save = save, flags = {}, vars = {},
    names = engine.Constants.of(engine.GameVersion.get()) }, OwnHomes)
  for name, id in pairs(region.story.flags) do self.flags[name] = region.flags + id end
  for name, id in pairs(region.story.vars) do self.vars[name] = region.vars + id end
  return self
end

function OwnHomes:isSet(name)
  return self.engine.Flags.getFlag(self.engine.Space.getStore(), nil, self.flags[name]) == true
end

-- The rooms that can be decorated, by map.
function OwnHomes:decorated(pieces)
  local out, engine = {}, self.engine
  for _, place in ipairs(self.region.places) do
    if place.decor then
      out[place.id] = DecoratedRoom.new(place, self.import.blocks[place.id], self.region.tag .. place.id, pieces,
        engine, function() self.import:forget(place.id) end)
    end
  end
  return out
end

function OwnHomes:decorate(pieces)
  local engine = self.engine
  self.decor = HomeDecor.new(engine, self:decorated(pieces), self.save)
  self.decor:install()
  HomePc.install(engine, self.decor)
  PiecePreview.new(engine, pieces, function()
    local room = self.decor:here()
    return room and room.pair
  end):install()
end

-- `things` and `tiles` are as in src/OwnImport.lua.
function OwnHomes:install(things, tiles)
  local region, engine = self.region, self.engine
  self.import = OwnImport.new(region, things, tiles, NOBODY)
  RegionCache.install(engine.Dataset.cache(), region, self.import)
  RegionWarps.install(region, RegionWarps.written(region), engine.MapCatalog)
  RoomPcs.install(engine, region.places)
  self:decorate(PieceSheet.new(engine, engine.Dataset.cache()))
  CeladonHouse.lock(engine.Collision, function() return self:isSet(CeladonHouse.SOLD) end)
end

-- What a step can name (src/OwnScripts.lua).
function OwnHomes:words()
  local names = self.names
  return { flags = self.flags, vars = self.vars, items = names.items.byName, songs = names.songs.byName,
    specials = names.specials.byName, decorations = names.decorations.byName }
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
    if place.decor then HomeDecor.addDolls(bundle.events[place.id], self.names) end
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
