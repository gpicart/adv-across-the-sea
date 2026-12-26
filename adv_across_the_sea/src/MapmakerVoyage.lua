-- The mapmaker's later story in the game's data (MapmakerRoad.lua,
-- MapmakerFinale.lua): when he waits, and the trip to the middle of the sea.
local folder = (...):gsub("[^.]+$", "")
local MapmakerPeople = require(folder .. "MapmakerPeople")
local MapmakerEnding = require(folder .. "MapmakerEnding")
local MapmakerSongs = require(folder .. "MapmakerSongs")
local StarterGift = require(folder .. "StarterGift")
local SeaDeck = require(folder .. "SeaDeck")
local MapSheet = require(folder .. "MapSheet")
local LegendMarks = require(folder .. "LegendMarks")
local MapItem = require(folder .. "MapItem")

local MapmakerVoyage = {}
MapmakerVoyage.__index = MapmakerVoyage

local FIRST_SPECIAL = 30121 -- past his battles' (MapmakerScenes.lua)
local WAITS, DONE = 1, 2
local SAILOR = "OBJ_EVENT_GFX_SAILOR"
local DECK, GIFT = "mapmaker:deck:", "mapmaker:gift:"

-- `scenes`: MapmakerScenes.  `maps()`: each region's own map, as ImageData.
-- `gift`: PerfectGift, for the prize; `hunt`: LegendHunt, for the map's marks.
function MapmakerVoyage.new(scenes, voyage, maps, gift, hunt)
  local self = setmetatable({ scenes = scenes, engine = scenes.engine, story = scenes.story, team = scenes.team,
    voyage = voyage, maps = maps, gift = gift,
    hunt = hunt, finale = scenes.story.finale, last = FIRST_SPECIAL - 1 }, MapmakerVoyage)
  self.shores = {}
  for _, shore in ipairs(voyage.shores) do self.shores[shore.region or "hoenn"] = shore end
  return self
end

function MapmakerVoyage:hasWonBoth()
  return self.voyage:hasWon(self.shores.kanto) and self.voyage:hasWon(self.shores.hoenn)
end

-- Who waits where, as things are: before each map.
function MapmakerVoyage:refresh(store)
  for _, meeting in ipairs(self.story.road) do
    local own, shore = meeting.own, self.shores[meeting.region]
    if store.vars[own.var] ~= DONE then
      local isDue = self.voyage:badges(shore) >= meeting.badges and not self.voyage:hasWon(shore)
      store.vars[own.var], store.flags[own.hidden] = isDue and WAITS or 0, not isDue
    end
  end
  local own = self.finale.own
  store.flags[own.hidden], store.vars[own.tired] = not self:hasWonBoth(), 0
end

function MapmakerVoyage:install()
  local objects = self.engine.Objects
  local load = objects.loadMap
  function objects.loadMap(game, mapId, ...)
    local store = self.engine.Space.store
    if store and objects._mapId ~= mapId then self:refresh(store) end
    return load(game, mapId, ...)
  end
  self.gift:install()
  MapItem.install(self.engine, function() self:showSheet(true, function() end) end)
end

function MapmakerVoyage:special(handler)
  self.last = self.last + 1
  self.engine.Natives.ALLOW["special:" .. self.last] = handler
  return self.last
end

function MapmakerVoyage:value(name) return self.engine.Space.store.vars[self.finale.own[name]] or 0 end

function MapmakerVoyage:hasGiven() return self.engine.Space.store.flags[self.finale.own.gave] == true end

function MapmakerVoyage:hasMap()
  local session = self.engine.Runtime.getSession()
  return self.engine.Bag.has(session.bag, MapItem.NUMBER, 1)
end

-- What he has to say on the pier.
function MapmakerVoyage:now()
  if self:value("state") ~= DONE then return MapmakerEnding.FIRST end
  if not (self:hasGiven() and self:hasMap()) then return MapmakerEnding.OWED end
  return self:value("tired") > 0 and MapmakerEnding.TIRED or MapmakerEnding.AGAIN
end

-- How far he is, for the PHONE (src/PhoneWords.lua): the meeting he waits at,
-- "pier", "finished" or "drawing"; nil before the first one.
function MapmakerVoyage:news()
  local vars = self.engine.Space.store.vars
  if (vars[self.story.OWN.stage] or 0) == 0 then return nil end
  for _, meeting in ipairs(self.story.road) do
    if vars[meeting.own.var] == WAITS then return meeting.id end
  end
  if self:value("state") == DONE then return "finished" end
  return self:hasWonBoth() and "pier" or "drawing"
end

-- His battles' places among `battles` follow the piers'.
function MapmakerVoyage:battleOf(pier) return #self.story.battles - #self.finale.piers + pier end

-- With the marks on it, or while it is being finished.
function MapmakerVoyage:showSheet(isMarked, done)
  self.sheet = self.sheet or MapSheet.picture(self.maps())
  local session = self.engine.Runtime.getSession()
  local marks = isMarked and LegendMarks.new(self.engine, self.hunt:marks()) or nil
  MapSheet.open(self.engine, { picture = self.sheet, marks = marks,
    names = ("%s & %s"):format(self.story.NAME, session.name or "") }, done)
end

-- The ones that both the piers and the deck use; `pierNow()` is which pier.
function MapmakerVoyage:shared(heal, pierNow)
  local engine = self.engine
  return {
    heal = heal, give = GIFT .. "give", map = GIFT .. "map",
    sheet = self:special(function(ctx, adapters)
      return engine.Natives.yieldHost(ctx, adapters, function(done)
        engine.Fade.clear()
        self:showSheet(false, function()
          engine.Fade.begin(engine.Fade.MODE.FROM_BLACK)
          done()
        end)
      end)
    end),
    prize = self:special(function(ctx)
      local kind = self.team:kind(self.finale.piers[pierNow()].region)
      engine.Flags.setVar(engine.Space.store, ctx, StarterGift.SPECIES, self.team.species[self.finale.babies[kind]])
      self.gift:prepare()
      return false
    end),
  }
end

-- The shore of a pier, and that of the other one.
function MapmakerVoyage:ends(pier)
  local piers = self.finale.piers
  return self.shores[piers[pier].region], self.shores[piers[#piers + 1 - pier].region]
end

function MapmakerVoyage:sail(ctx, pier)
  local own, store = self.finale.own, self.engine.Space.store
  store.vars[own.from], store.vars[own.scene] = pier, 1
  local from, there = self:ends(pier)
  self.voyage:cross(ctx, from, there, function() self.voyage:disembark(SeaDeck.MAP, self.finale.deck.lands) end)
end

function MapmakerVoyage:goBack(ctx)
  local shore, there = self:ends(self:value("from"))
  self.voyage:cross(ctx, there, shore, function() self.voyage:disembark(shore.harbour.map, shore.harbour.lands) end)
end

function MapmakerVoyage:addPier(index, pier, heal)
  local key, own, finale = "mapmaker:" .. pier.id .. ":", self.finale.own, self.finale
  local specials = self:shared(heal, function() return index end)
  specials.fight = self.scenes:addFight(self:battleOf(index), pier)
  specials.now = self:special(function() return false, self:now() end)
  specials.owes = self:special(function() return false, self:hasGiven() and 0 or 1 end)
  specials.sail = self:special(function(ctx)
    self:sail(ctx, index)
    return false
  end)
  self.scenes:add(MapmakerEnding.pierScripts(key, own, specials),
    MapmakerEnding.texts(key, finale.pierTexts, self.story.REST))
  self.scenes:addPerson(finale.person, pier, own.hidden, key .. "talk")
end

function MapmakerVoyage:deckPeople()
  local deck, sailor = self.finale.deck, self.voyage.ids[self.shores.kanto].sprite(SAILOR)
  local out = { MapmakerPeople.person(self.finale.person, deck.at, self.scenes.sprite, 0) }
  for i, at in ipairs(deck.sailors) do
    out[i + 1] = MapmakerPeople.person(i, at, { id = sailor, region = self.shores.kanto.region }, 0)
  end
  return out
end

function MapmakerVoyage:addDeck(heal, bundle, maps)
  local own, finale = self.finale.own, self.finale
  local specials = self:shared(heal, function() return self:value("from") end)
  specials.fight = self:special(function(...) return self:fightOnDeck(...) end)
  specials.back = self:special(function(ctx)
    self:goBack(ctx)
    return false
  end)
  self.scenes:add(MapmakerEnding.deckScripts(DECK, own, specials, finale.person, finale.deck),
    MapmakerEnding.texts(DECK, finale.deckTexts, self.story.REST))
  SeaDeck.install(self.engine, maps, bundle, {
    objects = self:deckPeople(), bgEvents = {}, coordEvents = {},
    mapScripts = { onFrame = { { var = own.scene, value = 1, script = DECK .. "scene" } } },
  })
end

-- The battle of the pier they left.
function MapmakerVoyage:fightOnDeck(ctx, adapters)
  local pier = self:value("from")
  return self.scenes:fight(self:battleOf(pier), self.finale.piers[pier], ctx, adapters, MapmakerSongs.FINAL)
end

-- After MapmakerScenes:addAll.  `names`: Emerald's specials by name.
function MapmakerVoyage:addAll(names, maps)
  local scenes, touched, bundle = self.scenes, {}, self.scenes.bundle
  scenes:add(MapmakerEnding.giving(GIFT, self.finale.own, names), StarterGift.texts(GIFT))
  scenes:add(MapmakerEnding.mapScripts(GIFT, MapItem.NUMBER),
    MapmakerEnding.texts(GIFT, self.finale.mapTexts, self.story.REST))
  for i, meeting in ipairs(self.story.road) do
    scenes:addMeeting(#self.story.meetings + i, meeting, names.HealPlayerParty)
    touched[meeting.map] = maps[meeting.map]
  end
  for i, pier in ipairs(self.finale.piers) do
    self:addPier(i, pier, names.HealPlayerParty)
    touched[pier.map] = maps[pier.map]
  end
  self:addDeck(names.HealPlayerParty, bundle, maps)
  self.engine.Space.attachEventsToMaps(touched, bundle)
end

return MapmakerVoyage
