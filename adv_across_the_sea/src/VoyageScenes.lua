-- Puts the boat's people and scenes (VoyagePeople.lua) in the game's data,
-- and does what their scripts ask for by number.
local folder = (...):gsub("[^.]+$", "")
local VoyagePeople = require(folder .. "VoyagePeople")
local RegionOpening = require(folder .. "RegionOpening")
local FerryPicture = require(folder .. "FerryPicture")

local VoyageScenes = { BOAT = VoyagePeople.BOAT }
VoyageScenes.__index = VoyageScenes

local FIRST_SPECIAL = 30001 -- past every game's and every region's
local FIRST_LIST = 3001 -- and so are these
local CAPTAIN, BOAT = "OBJ_EVENT_GFX_CAPTAIN", "OBJ_EVENT_GFX_SEAGALLOP"
local NAME_LENGTH = 7

local function newSpecials(natives)
  local last = FIRST_SPECIAL - 1
  return function(handler)
    last = last + 1
    natives.ALLOW["special:" .. last] = handler
    return last
  end
end

-- The professor's question: the region's rival gets the name that is written.
local function askRival(engine, row)
  return function(ctx, adapters)
    local session, done = engine.Runtime.getSession(), false
    if session.rivalName then return false end
    engine.Natives.awaitState(ctx, function() return done end)
    RegionOpening.showRival(engine, row)
    adapters.openNaming({ title = engine.RomText.plain("gText_RivalsName"), maxLen = NAME_LENGTH, template = "RIVAL" },
      function(name)
        session.rivalName = name and name ~= "" and name or row.region.rival.name
        done = true
      end)
    return false
  end
end

-- Adds scripts and texts under names of their own.
function VoyageScenes:add(scripts, texts)
  for key, rows in pairs(scripts) do rawset(self.bundle.scripts, key, rows) end
  for key, text in pairs(texts) do self.bundle.text[key] = self.engine.TextIR.fromAscii(text) end
end

-- The captain says how high the levels go in a region, when that matters:
-- the words are of this moment.
function VoyageScenes:limits(shore, key)
  self:add({}, { [key] = "" })
  return self.special(function()
    local words = self.foretell(shore)
    if not words then return false, 0 end
    self:add({}, { [key] = words })
    return false, 1
  end)
end

function VoyageScenes:addCaptain(shore, place, key)
  local voyage = self.voyage
  local ask = self.special(function() return false, voyage:canSail(shore, place) and 1 or 0 end)
  local ends, names = {}, {}
  for i, other in ipairs(voyage:across(shore)) do
    names[i] = other.name
    ends[i] = { name = other.name, sail = self.special(function(ctx)
      voyage:sail(ctx, shore, other)
      return false
    end), warns = self.special(function() return false, voyage:destination(other) == other.landing and 1 or 0 end),
      limits = self:limits(other, key .. "limit:" .. other.name) }
  end
  self:add(VoyagePeople.captainScripts(key, ask, ends, self:addList(names)),
    VoyagePeople.captainTexts(key, shore.name, voyage:across(shore)))
end

-- The captain's list of regions, among the engine's: its number.
function VoyageScenes:addList(names)
  local labels = { unpack(names) }
  labels[#labels + 1] = VoyagePeople.STAY
  self.lists = (self.lists or FIRST_LIST - 1) + 1
  self.engine.Multichoice.LISTS[self.lists] = { labels = labels }
  return self.lists
end

-- The professor speaks as soon as the player lands: that scene is the map's
-- first, before any of its own.
function VoyageScenes:addWelcome(shore, key)
  local texts, welcome = {}, shore.own.welcome
  for name, text in pairs(shore.welcome) do texts[key .. name] = text end
  local asks = shore.welcome.ask and self.special(askRival(self.engine, self.voyage:rowOf(shore)))
  self:add(VoyagePeople.levelsScript(key, self.news), texts)
  local rows = VoyagePeople.welcomeScript(key, welcome, self.gift(shore), asks, key .. "news")
  self:add({ [key .. "welcome"] = rows }, {})
  local scripts = self.bundle.events[shore.landing.map].mapScripts
  scripts.onFrame = scripts.onFrame or {}
  table.insert(scripts.onFrame, 1, { var = welcome, value = 1, script = key .. "welcome" })
end

function VoyageScenes:addPeople(shore, place, key)
  local pictures = { captain = self.captain, boat = self.boat, bow = self.bow, moored = self.moored }
  if place.professor then
    pictures.professor = { id = self.voyage.ids[shore].sprite(place.professor.sprite), region = shore.region }
  end
  local objects = self.bundle.events[place.map].objects
  for _, person in ipairs(VoyagePeople.people(shore, place, pictures, key)) do objects[#objects + 1] = person end
end

-- What a special answers of the levels in the region: a place in NEWS, or 0.
local function newsOf(voyage)
  return function()
    local news = voyage.news()
    for number, name in ipairs(VoyagePeople.NEWS) do
      if name == news then return false, number end
    end
    return false, 0
  end
end

-- `maps`: the game's; `captainOf` is the region whose game has the captain
-- and his boat;
-- `gift(shore)` names the script that gives the first POKéMON there, and
-- `foretell(shore)` is what the captain says of its levels, or nil.
function VoyageScenes.install(engine, voyage, captainOf, maps, gift, foretell)
  local self = setmetatable({
    engine = engine, voyage = voyage, bundle = engine.Space.ensureBundle(nil), special = newSpecials(engine.Natives),
    captain = { id = voyage.ids[captainOf].sprite(CAPTAIN), region = captainOf.region },
    boat = { id = voyage.ids[captainOf].sprite(BOAT), region = captainOf.region }, gift = gift,
    foretell = foretell,
    bow = { id = FerryPicture.NUMBER, region = captainOf.region }, -- of a region: Emerald has not got it
    moored = { id = FerryPicture.MOORED, region = captainOf.region },
  }, VoyageScenes)
  self.news = self.special(newsOf(voyage))
  local touched = {}
  for _, shore in ipairs(voyage.shores) do
    for _, kind in ipairs({ "harbour", "landing" }) do
      local place, key = shore[kind], ("sea:%s:%s:"):format(shore.name, kind)
      self:addCaptain(shore, place, key)
      self:addPeople(shore, place, key)
      touched[place.map] = maps[place.map]
    end
    self:addWelcome(shore, ("sea:%s:"):format(shore.name))
  end
  engine.Space.attachEventsToMaps(touched, self.bundle)
end

return VoyageScenes
