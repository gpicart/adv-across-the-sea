-- Puts the houses that the player can buy (src/Homes.lua) in the game: their
-- rooms, what is said in them, and the buildings in their cities.
local folder = (...):gsub("[^.]+$", "")
local CeladonHouse = require(folder .. "CeladonHouse")
local ClerkPlacing = require(folder .. "ClerkPlacing")
local ClerkShop = require(folder .. "ClerkShop")
local DecorCounter = require(folder .. "DecorCounter")
local DecoratedRoom = require(folder .. "DecoratedRoom")
local HirePage = require(folder .. "HirePage")
local HomeClerks = require(folder .. "HomeClerks")
local HomeDecor = require(folder .. "HomeDecor")
local HomeGarden = require(folder .. "HomeGarden")
local HomeLook = require(folder .. "HomeLook")
local HomePen = require(folder .. "HomePen")
local HomePc = require(folder .. "HomePc")
local HomeWorks = require(folder .. "HomeWorks")
local LentClerks = require(folder .. "LentClerks")
local OwnCalendar = require(folder .. "OwnCalendar")
local OwnEvents = require(folder .. "OwnEvents")
local OwnImport = require(folder .. "OwnImport")
local OwnMaps = require(folder .. "OwnMaps")
local OwnScripts = require(folder .. "OwnScripts")
local OwnVisits = require(folder .. "OwnVisits")
local PiecePreview = require(folder .. "PiecePreview")
local PieceSheet = require(folder .. "PieceSheet")
local PenArt = require(folder .. "PenArt")
local PenPage = require(folder .. "PenPage")
local PenVisitors = require(folder .. "PenVisitors")
local RegionBadges = require(folder .. "RegionBadges")
local RegionCache = require(folder .. "RegionCache")
local RegionWarps = require(folder .. "RegionWarps")
local RoomPcs = require(folder .. "RoomPcs")

local OwnHomes = {}
OwnHomes.__index = OwnHomes

-- Nobody is drawn for them.
local NOBODY = { exists = function() return false end, read = function() end }

-- `kanto`: its row, for its people and its city; `save`: the mod's own values;
-- `find(id)`: another mod; `now()`: { year, yday, hour }.
function OwnHomes.new(region, engine, kanto, save, find, now)
  local self = setmetatable({ region = region, engine = engine, kanto = kanto, save = save, find = find,
    now = now, flags = {}, vars = {}, names = engine.Constants.of(engine.GameVersion.get()) }, OwnHomes)
  for name, id in pairs(region.story.flags) do self.flags[name] = region.flags + id end
  for name, id in pairs(region.story.vars) do self.vars[name] = region.vars + id end
  return self
end

function OwnHomes:isSet(name)
  return self.engine.Flags.getFlag(self.engine.Space.getStore(), nil, self.flags[name]) == true
end

-- As a script's own step does: the people of the map come and go with it.
function OwnHomes:setFlag(name, isOn, adapters)
  local flag = self.flags[name]
  self.engine.Flags.setFlag(self.engine.Space.getStore(), nil, flag, isOn)
  if adapters.onFlagChanged then adapters.onFlagChanged(flag, isOn) end
end

-- What the player has done in Kanto.
function OwnHomes:progress()
  local numbers, store = self.kanto.numbers, self.engine.Space.getStore()
  local won = numbers:flag(numbers.from.flags.byName.FLAG_SYS_GAME_CLEAR)
  return { badges = self.badges:countOf(self.kanto, store),
    league = self.engine.Flags.getFlag(store, nil, won) == true }
end

-- The pens of the yards: who comes to them and how they look.
function OwnHomes:openPens()
  local engine = self.engine
  self.pen = HomePen.new(engine, { places = self.region.places, save = self.save, now = self.now,
    species = self.names.species.byName, page = PenPage.new(engine),
    progress = function() return self:progress() end, isSet = function(name) return self:isSet(name) end,
    setFlag = function(...) self:setFlag(...) end })
  PenArt.install(engine, PenVisitors.MOST, function(spot) return self.pen:speciesAt(spot) end, love.timer.getTime)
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
  self:staff()
  HomePc.install(engine, function() return self.decor:here() ~= nil end, {
    { id = "decorate", label = "DECORATE", open = function(...) self.decor:open(...) end },
    { id = "hire", label = "HIRE", open = function(...) self.hiring:open(...) end },
  })
  PiecePreview.new(engine, pieces, function()
    local room = self.decor:here()
    return room and room.pair
  end):install()
end

-- The clerks: how they are put in a room, and the page that hires them.
function OwnHomes:staff()
  local engine, list = self.engine, HomeClerks.LIST
  self.clerks = HomeClerks.new(engine, self.region.places, self.flags, self.save, LentClerks.new(engine, self.find))
  HomeLook.install(engine, function(who) return self:sprite(who) end)
  local placing = ClerkPlacing.new(engine, self.clerks, list, function(who) return (self:sprite(who)) end)
  placing:install()
  self.hiring = HirePage.new(engine, self.clerks, placing,
    HomeWorks.new(engine, self.region.places, self.flags, self.names.items.byName))
  self.badges = RegionBadges.new(engine, { self.kanto })
  self.decor.words = placing.words
  self.decor.shown = function()
    ClerkShop.fill(engine.Marts, self.badges:countOf(self.kanto, engine.Space.getStore()), self.names.items.byName)
    HomeLook.dress(engine)
    self.clerks:showAll()
  end
end

-- `things` and `tiles` are as in src/OwnImport.lua.
function OwnHomes:install(things, tiles)
  local region, engine = self.region, self.engine
  self.import = OwnImport.new(region, things, tiles, NOBODY)
  RegionCache.install(engine.Dataset.cache(), region, self.import)
  RegionWarps.install(region, RegionWarps.written(region), engine.MapCatalog)
  RoomPcs.install(engine, region.places)
  DecorCounter.install(engine.ShopSkin)
  DecorCounter.raise(engine.Objects)
  self.garden = HomeGarden.new(engine, region.places, function(name) return self:isSet(name) end, self.save)
  self.garden:install()
  self:openPens()
  self:decorate(PieceSheet.new(engine, engine.Dataset.cache()))
  CeladonHouse.lock(engine.Collision, function() return self:isSet(CeladonHouse.SOLD) end)
end

-- What a step can name (src/OwnScripts.lua).
function OwnHomes:words()
  local names, counter = self.names, DecorCounter.add(self.engine, self.region.lists)
  counter.marts[ClerkShop.MART] = ClerkShop.add(self.engine.Marts)
  return { flags = self.flags, vars = self.vars, marts = counter.marts, lists = counter.lists,
    items = names.items.byName, songs = names.songs.byName, specials = names.specials.byName,
    decorations = names.decorations.byName,
    own = OwnCalendar.install(self.region, self.engine, { self.garden, self.pen }) }
end

-- Of Kanto's; what it does not have, as a doll, is Emerald's.
function OwnHomes:sprite(who)
  local own = HomeLook.numberOf(who) or PenArt.numberOf(who)
  if own then return own end
  local region, numbers = self.kanto.region, self.kanto.numbers.from.event_objects.byName
  if numbers[who] then return numbers[who] + region.sprites, region.id end
  return assert(self.names.event_objects.byName[who], who)
end

function OwnHomes:writeEvents(bundle)
  local out = { scripts = {}, texts = {} }
  local writer, sprite = OwnScripts.new(self:words(), out), function(who) return self:sprite(who) end
  for _, place in ipairs(self.region.places) do
    bundle.events[place.id] = OwnEvents.of(self.region, place, writer, sprite)
    if place.decor then HomeDecor.addDolls(bundle.events[place.id], self.names) end
    if place.yard then HomeGarden.bringScript(bundle.events, place.id) end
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
  local visited = {}
  for _, visit in ipairs(self.region.visits) do visited[visit.id] = maps[visit.id] end
  engine.Space.attachEventsToMaps(visited, bundle)
end

return OwnHomes
