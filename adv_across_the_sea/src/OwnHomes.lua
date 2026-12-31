-- Puts the houses that the player can buy (src/Homes.lua) in the game: their
-- rooms, what is said in them, and the buildings in their cities.
local folder = (...):gsub("[^.]+$", "")
local BaseArt = require(folder .. "BaseArt")
local BaseDoor = require(folder .. "BaseDoor")
local BasePc = require(folder .. "BasePc")
local CeladonHouse = require(folder .. "CeladonHouse")
local ClerkLessons = require(folder .. "ClerkLessons")
local ClerkPlacing = require(folder .. "ClerkPlacing")
local ClerkShop = require(folder .. "ClerkShop")
local ClerkTms = require(folder .. "ClerkTms")
local DecorCounter = require(folder .. "DecorCounter")
local DecoratedRoom = require(folder .. "DecoratedRoom")
local HouseSale = require(folder .. "HouseSale")
local HoennBases = require(folder .. "HoennBases")
local HirePage = require(folder .. "HirePage")
local HoneyPage = require(folder .. "HoneyPage")
local HomeBed = require(folder .. "HomeBed")
local HomeClerks = require(folder .. "HomeClerks")
local HomeDecor = require(folder .. "HomeDecor")
local HomeJukebox = require(folder .. "HomeJukebox")
local HomePages = require(folder .. "HomePages")
local HomeGarden = require(folder .. "HomeGarden")
local HomeLook = require(folder .. "HomeLook")
local HomePen = require(folder .. "HomePen")
local HomePc = require(folder .. "HomePc")
local HomeWorks = require(folder .. "HomeWorks")
local JukeboxPage = require(folder .. "JukeboxPage")
local LentClerks = require(folder .. "LentClerks")
local LessonPage = require(folder .. "LessonPage")
local MoreDolls = require(folder .. "MoreDolls")
local MoveCategory = require(folder .. "MoveCategory")
local NoDecorLimits = require(folder .. "NoDecorLimits")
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
local PutAwayCursor = require(folder .. "PutAwayCursor")
local RegionBadges = require(folder .. "RegionBadges")
local RegionCache = require(folder .. "RegionCache")
local RegionTutors = require(folder .. "RegionTutors")
local RegionWarps = require(folder .. "RegionWarps")
local ThingArt = require(folder .. "ThingArt")
local WinsPage = require(folder .. "WinsPage")

local HOENNS = "^EM_"

local OwnHomes = {}
OwnHomes.__index = OwnHomes

-- The first list of a base's PC, far from those of the boats
-- (src/VoyageScenes.lua).
local BASE_PC = 900
local TURNS = 5 -- of the lights of the JUKEBOX, frames a second
-- Nobody is drawn for them.
local NOBODY = { exists = function() return false end, read = function() end }

-- `world`: { kanto: its row, for its people and its city; johto: its progress
-- (src/PhoneProgress.lua), if it is open; save: the mod's own values;
-- find(id): another mod; now(): { year, yday, hour, part } }, the
-- last nil when it is always day; crystal: the numbers of Johto's own songs, or
-- nil; wins: src/WinLog.lua.
function OwnHomes.new(region, engine, world)
  local self = setmetatable({ region = region, engine = engine, kanto = world.kanto, johto = world.johto,
    save = world.save, find = world.find, now = world.now, crystal = world.crystal, wins = world.wins,
    flags = {}, vars = {}, names = engine.Constants.of(engine.GameVersion.get()) }, OwnHomes)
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

function OwnHomes:hoenn()
  local flags, store, badges = self.names.flags.byName, self.engine.Space.getStore(), 0
  local function has(name) return self.engine.Flags.getFlag(store, nil, assert(flags[name], name)) == true end
  for number = 1, RegionBadges.EACH do
    if has(("FLAG_BADGE%02d_GET"):format(number)) then badges = badges + 1 end
  end
  return { badges = badges, league = has("FLAG_SYS_GAME_CLEAR") }
end

-- What the player has done in the region of a map.
function OwnHomes:progress(mapId)
  local johto = self.johto
  if johto and johto.owns(mapId) then return { badges = johto.badges(), league = johto.isChampion() } end
  if mapId:find(HOENNS) then return self:hoenn() end
  local numbers, store = self.kanto.numbers, self.engine.Space.getStore()
  local won = numbers:flag(numbers.from.flags.byName.FLAG_SYS_GAME_CLEAR)
  return { badges = self.badges:countOf(self.kanto, store),
    league = self.engine.Flags.getFlag(store, nil, won) == true }
end

-- The badges of the region where the player has the most: what the TM clerk
-- and the MOVE TUTOR go by, who are the same in every home.  `regions`: the
-- rows of all of them (src/RegionRows.lua), from main.lua.
function OwnHomes:mostBadges()
  local most = 0
  for _, region in ipairs(self.regions:list()) do most = math.max(most, region.badges()) end
  return most
end

-- The lessons of the MOVE TUTOR, and their page.
function OwnHomes:openLessons()
  local categories = MoveCategory.new(function()
    local split = self.find("adv_split")
    return split and split.exports and split.exports.category and split.exports
  end)
  self.lessons = ClerkLessons.new(self.engine, self.find, RegionTutors, function(...) self.lessonPage:open(...) end)
  self.lessons:install()
  self.lessonPage = LessonPage.new(self.engine, self.lessons, function() return self:mostBadges() end, categories)
end

-- The pens of the yards: who comes to them and how they look.
function OwnHomes:openPens()
  local engine = self.engine
  self.pen = HomePen.new(engine, { places = self.region.places, save = self.save, now = self.now,
    species = self.names.species.byName, page = PenPage.new(engine), honeys = HoneyPage.new(engine),
    progress = function(mapId) return self:progress(mapId) end, isSet = function(name) return self:isSet(name) end,
    setFlag = function(...) self:setFlag(...) end })
  PenArt.install(engine, PenVisitors.MOST, function(spot) return self.pen:speciesAt(spot) end, love.timer.getTime)
end

-- When a map is entered.
function OwnHomes:entered()
  self.works:share()
  self.pen:pass()
end

-- The rooms that can be decorated, by map.
function OwnHomes:decorated(pieces)
  local out, engine = {}, self.engine
  for _, place in ipairs(self.region.places) do
    if place.decor then
      out[place.id] = DecoratedRoom.new(place, self.import.blocks[place.id], self.region.tag .. place.id, pieces,
        engine, function() self.import:forget(place.id) end, function() return self.now().part end)
    end
  end
  return out
end

function OwnHomes:decorate(pieces)
  local engine = self.engine
  self.bases = HoennBases.new(engine)
  NoDecorLimits.install(engine)
  PutAwayCursor.install(engine.DecorScreen)
  MoreDolls.new(engine):install(function() return self.bases:whose() end)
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
  local engine, list = self.engine, HomeClerks.listOf(HoennBases.HOME)
  self.clerks = HomeClerks.new(engine, self.region.places, self.flags, self.save, LentClerks.new(engine, self.find),
    self.bases)
  HomeLook.install(engine, function(who) return self:sprite(who) end)
  local placing = ClerkPlacing.new(engine, self.clerks, list, function(who) return (self:sprite(who)) end)
  placing:install()
  self.works = HomeWorks.new(engine, self.region.places, self.flags, self.names.items.byName,
    function() return self.bases:home() end)
  self.hiring = HirePage.new(engine, self.clerks, placing, self.works,
    function() return self.wins.hasWon(engine.Runtime.getSession()) end)
  self.badges = RegionBadges.new(engine, { self.kanto })
  self.decor.words = placing.words
  self.decor.shown = function() self:showStaff() end
  self:openBases(placing)
  self:openThings()
end

-- The poster and the JUKEBOX that any home can have.
function OwnHomes:openThings()
  local engine = self.engine
  self.jukebox = HomeJukebox.new(engine, { save = self.save, clerks = self.clerks, bases = self.bases,
    songs = self.names.songs.byName, hasJohto = self.johto ~= nil, crystal = self.crystal })
  self.jukebox:install(engine.AudioPolicy)
  self.pages = HomePages.new(engine, { homeWins = WinsPage.new(engine, self.wins),
    homeSongs = JukeboxPage.new(engine, self.jukebox) })
end

-- Which frame of the JUKEBOX is seen: the first one while it is not heard.
function OwnHomes:jukeboxFrame()
  if not self.jukebox:isHeard() then return 0 end
  return 1 + math.floor(love.timer.getTime() * TURNS) % (ThingArt.FRAMES - 1)
end

function OwnHomes:showStaff()
  local engine = self.engine
  ClerkShop.fill(engine.Marts, self:progress(engine.Map.current).badges, self.names.items.byName)
  ClerkTms.fill(engine.Marts, self:mostBadges(), ClerkTms.others(self.find))
  HomeLook.dress(engine)
  self.clerks:showAll()
end

-- The SECRET BASES of Hoenn: the same clerks, and the door to their yard.
function OwnHomes:openBases(placing)
  local engine, yard = self.engine, nil
  for _, place in ipairs(self.region.places) do
    if place.id == HoennBases.YARD then yard = place end
  end
  BaseArt.install(engine, { [BaseArt.JUKEBOX] = function() return self:jukeboxFrame() end })
  self.bases:install(function() self:showStaff() end, function() self.clerks:leaveBase() end)
  self.basePc = BasePc.new(engine, function(...) self.hiring:open(...) end)
  BaseDoor.new(engine, self.bases, self.clerks, yard):install(function(id) return id == placing:number("door") end)
end

-- `things` and `tiles` are as in src/OwnImport.lua.
function OwnHomes:install(things, tiles)
  local region, engine = self.region, self.engine
  self.import = OwnImport.new(region, things, tiles, NOBODY)
  RegionCache.install(engine.Dataset.cache(), region, self.import)
  RegionWarps.install(region, RegionWarps.written(region), engine.MapCatalog)
  DecorCounter.install(engine.ShopSkin)
  DecorCounter.raise(engine.Objects)
  self.garden = HomeGarden.new(engine, region.places, function(name) return self:isSet(name) end, self.save)
  self.garden:install()
  self:openPens()
  self:openLessons()
  self:decorate(PieceSheet.new(engine, engine.Dataset.cache()))
  HouseSale.lock(engine.Collision, region.houses, function(house) return self:isSet(house.SOLD) end)
end

-- What a step can name (src/OwnScripts.lua).
function OwnHomes:words()
  local names, counter = self.names, DecorCounter.add(self.engine, self.region.lists)
  counter.marts[ClerkShop.MART] = ClerkShop.add(self.engine.Marts)
  counter.marts[ClerkTms.MART] = ClerkTms.add(self.engine.Marts)
  return { flags = self.flags, vars = self.vars, marts = counter.marts, lists = counter.lists,
    items = names.items.byName, songs = names.songs.byName, specials = names.specials.byName,
    decorations = names.decorations.byName,
    own = OwnCalendar.install(self.region, self.engine, { self.garden, self.pen, self.basePc, self.lessons, self.pages,
      HomeBed.new(self.engine, self.find) }) }
end

-- Of Kanto's; what it does not have, as a doll, is Emerald's.
function OwnHomes:sprite(who)
  local own = HomeLook.numberOf(who) or PenArt.numberOf(who) or BaseArt.numberOf(who)
  if own then return own end
  local region, numbers = self.kanto.region, self.kanto.numbers.from.event_objects.byName
  if numbers[who] then return numbers[who] + region.sprites, region.id end
  return assert(self.names.event_objects.byName[who], who)
end

function OwnHomes:writeEvents(bundle)
  local out = { scripts = {}, texts = {} }
  local words = self:words()
  local writer, sprite = OwnScripts.new(words, out), function(who) return self:sprite(who) end
  for _, place in ipairs(self.region.places) do
    bundle.events[place.id] = OwnEvents.of(self.region, place, writer, sprite)
    if place.decor then HomeDecor.addDolls(bundle.events[place.id], self.names) end
    if place.yard then HomeGarden.bringScript(bundle.events, place.id) end
  end
  OwnVisits.add(self.region, bundle.events, writer, sprite)
  for name, rows in pairs(out.scripts) do rawset(bundle.scripts, name, rows) end
  for name, said in pairs(out.texts) do bundle.text[name] = self.engine.TextIR.fromAscii(said) end
  for _, visit in ipairs(HoennBases.visits()) do self.clerks:settle(visit.id, bundle.events[visit.id].objects) end
  BasePc.add(bundle.scripts, self.engine.Multichoice.LISTS, self.region.lists + BASE_PC, words.own.baseHire)
end

-- When the game is ready; `maps`: the game's.
function OwnHomes:addAll(maps)
  local engine = self.engine
  local bundle = engine.Space.ensureBundle(nil)
  self:writeEvents(bundle)
  OwnMaps.install(self.region, self.import, engine, self.names.songs.byName, maps, bundle, function() end)
  CeladonHouse.build(maps)
  for _, house in ipairs(self.region.houses) do HouseSale.join(maps, house) end
  local visited = {}
  for _, visit in ipairs(self.region.visits) do visited[visit.id] = maps[visit.id] end
  engine.Space.attachEventsToMaps(visited, bundle)
end

return OwnHomes
