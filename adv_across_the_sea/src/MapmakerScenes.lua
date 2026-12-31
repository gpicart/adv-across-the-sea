-- Puts the mapmaker (Mapmaker.lua) in the game's data and keeps how far his
-- story is.
local folder = (...):gsub("[^.]+$", "")
local MapmakerPeople = require(folder .. "MapmakerPeople")

local MapmakerScenes = {}
MapmakerScenes.__index = MapmakerScenes

local RESULT = 0x800D
local FIRST_FIGHT = 30101 -- a special for each battle, past the boat's (VoyageScenes.lua)
local FRIEND, STRANGER = 1, 2
local HOST = "hoenn" -- Emerald's own region

function MapmakerScenes.new(engine, story, team, sprite)
  return setmetatable({ engine = engine, story = story, own = story.OWN, team = team, sprite = sprite },
    MapmakerScenes)
end

-- A save that does not know him yet: he waits for the first meeting only.
function MapmakerScenes:seed(store)
  local own = self.own
  if store.flags[own.seeded] then return end
  store.flags[own.seeded], store.flags[own.hidden[1]], store.flags[own.notLanded] = true, true, true
end

function MapmakerScenes:waitsIn(regionId)
  for _, landing in ipairs(self.story.landings) do
    if landing.region == regionId then return true end
  end
  return false
end

-- The first trip to a region where he waits: he is there already, whatever was left to do
-- on the other side.
function MapmakerScenes:cross(store)
  local own, stage = self.own, store.vars[self.own.stage] or 0
  store.vars[own.landing] = stage == 0 and STRANGER or FRIEND
  store.vars[own.stage] = math.max(stage, self.story.CROSSED)
  for _, flag in pairs(own.hidden) do store.flags[flag] = true end
  store.flags[own.notLanded] = false
end

function MapmakerScenes:install(voyage)
  local load, begin = self.engine.Flags.loadInto, voyage.begin
  self.engine.Flags.loadInto = function(store, saved)
    local loaded = load(store, saved)
    self:seed(store)
    return loaded
  end
  function voyage.begin(sea, shore)
    begin(sea, shore)
    if self:waitsIn(shore.region or HOST) then self:cross(self.engine.Space.store) end
  end
end

function MapmakerScenes:text(words)
  return self.engine.TextIR.fromAscii((words:gsub("{NAME}", self.story.NAME)))
end

-- A meeting's battle, from a script: RESULT is 1 when the player lost.
function MapmakerScenes:fight(index, meeting, ctx, adapters, song)
  local engine, over = self.engine, false
  engine.Natives.awaitState(ctx, function() return over end)
  local words = { defeat = self:text(meeting.texts.defeat), victory = self:text(meeting.texts.victory) }
  self.team:fight(index, words, adapters, function(lost)
    engine.Flags.setVar(engine.Space.store, ctx, RESULT, lost and 1 or 0)
    over = true
  end, song)
  return false
end

function MapmakerScenes:addFight(index, meeting)
  local special = FIRST_FIGHT + index - 1
  self.engine.Natives.ALLOW["special:" .. special] = function(ctx, adapters)
    return self:fight(index, meeting, ctx, adapters)
  end
  return special
end

function MapmakerScenes:add(scripts, texts)
  for key, rows in pairs(scripts) do rawset(self.bundle.scripts, key, rows) end
  for key, words in pairs(texts) do self.bundle.text[key] = self:text(words) end
end

function MapmakerScenes:addPerson(id, place, flag, key)
  local objects = self.bundle.events[place.map].objects
  objects[#objects + 1] = MapmakerPeople.person(id, place.at, self.sprite, flag, key)
end

-- A battle's place in the story's list, which is its number.
function MapmakerScenes:indexOf(meeting)
  for index, battle in ipairs(self.story.battles) do
    if battle == meeting then return index end
  end
  error("no such battle: " .. meeting.id)
end

function MapmakerScenes:addMeeting(meeting, heal)
  local key, own, events = "mapmaker:" .. meeting.id .. ":", self.own, self.bundle.events[meeting.map]
  local specials = { fight = self:addFight(self:indexOf(meeting), meeting), heal = heal }
  self:add(MapmakerPeople.meetingScripts(key, meeting, own, specials),
    MapmakerPeople.meetingTexts(key, meeting, self.story))
  self:addPerson(own.person, meeting, MapmakerPeople.hiddenBy(meeting, own))
  events.coordEvents = events.coordEvents or {}
  for _, trigger in ipairs(MapmakerPeople.triggers(key, meeting, own)) do
    events.coordEvents[#events.coordEvents + 1] = trigger
  end
end

-- After the professor's welcome, which is the map's first scene.
function MapmakerScenes:addLanding(landing, map)
  local key, own = "mapmaker:" .. landing.region .. ":", self.own
  self:add(MapmakerPeople.landingScripts(key, landing, own, { map = map }),
    MapmakerPeople.landingTexts(key, landing, self.story))
  self:addPerson(own.lander, landing, own.notLanded)
  local scenes = self.bundle.events[landing.map].mapScripts.onFrame
  table.insert(scenes, 2, { var = own.landing, value = FRIEND, script = key .. "friend" })
  table.insert(scenes, 3, { var = own.landing, value = STRANGER, script = key .. "stranger" })
end

-- Once the boat's scenes are there.  `specials`: Emerald's by name; `maps`:
-- the game's.
function MapmakerScenes:addAll(specials, maps)
  local touched = {}
  self.bundle = self.engine.Space.ensureBundle(nil)
  self.team:install()
  for _, meeting in ipairs(self.story.meetings) do
    self:addMeeting(meeting, specials.HealPlayerParty)
    touched[meeting.map] = maps[meeting.map]
  end
  for _, landing in ipairs(self.story.landings) do
    self:addLanding(landing, specials.FieldShowRegionMap)
    touched[landing.map] = maps[landing.map]
  end
  self.engine.Space.attachEventsToMaps(touched, self.bundle)
end

return MapmakerScenes
