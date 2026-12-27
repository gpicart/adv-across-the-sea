-- The trainers of a region with a number in the PHONE
-- (src/PhoneTrainers.lua): who has given it, who wants to fight again, and
-- what they say, when they are called and when they call.
--
-- Beating a trainer is what gives the number, so a save from before the
-- PHONE has them too.  One of every few wants a battle each day, once there
-- is a stronger team of theirs to meet (the VS. SEEKER's rules say which).
-- Whoever says so on the phone waits, with a hand up, until they are beaten.
local folder = (...):gsub("[^.]+$", "")
local PhoneTrainers = require(folder .. "PhoneTrainers")
local PhoneVoices = require(folder .. "PhoneVoices")

local Rematches = {}
Rematches.__index = Rematches

Rematches.ONE_IN = 5 -- of them wants a battle, each day
local KEY = "rematches" -- in the save: `ready`, and `fought`, the day of the last one, by number
local FANFARE = "MUS_REGISTER_MATCH_CALL"
local PRIME = 65521

-- `own`: region ("kanto"), people (a list of src/PhoneTrainers.lua), id(number),
-- a trainer's here from its game's, save, today() and random(count), from 1.
function Rematches.new(engine, own)
  local self = setmetatable({ engine = engine, own = own, people = {}, byId = {} }, Rematches)
  for index, row in ipairs(own.people) do
    local id = own.id(row.trainer)
    self.people[index] = { key = tostring(row.trainer), id = id, map = row.map, voice = row.voice, says = row.says,
      place = PhoneTrainers.place(row.map), contact = ("%s.trainer%s"):format(own.region, row.trainer) }
    self.byId[id] = self.people[index]
  end
  return self
end

function Rematches:isBeaten(id)
  local engine = self.engine
  return engine.Flags.getFlag(engine.Space.getStore(), nil, engine.Flags.trainerFlagId(id)) == true
end

function Rematches:hasNumber(person) return self:isBeaten(person.id) end

-- What is kept, by trainer.
function Rematches:kept(list, person)
  local all = self.own.save:get(KEY, nil)
  return all and all[list] and all[list][person.key]
end

function Rematches:keep(list, person, value)
  local all = self.own.save:get(KEY, nil) or {}
  local out = { ready = {}, fought = {} }
  for name, rows in pairs(out) do
    for key, one in pairs(all[name] or {}) do rows[key] = one end
  end
  out[list][person.key] = value
  self.own.save:set(KEY, out)
end

function Rematches:isReady(person)
  return self:kept("ready", person) == true and self:hasNumber(person)
end

-- The same answer all day, and another one tomorrow.
local function isTheirDay(day, trainer, player)
  local mixed = (day * 7919 + trainer * 10473 + player) % PRIME
  mixed = (mixed * mixed + 31 * mixed) % PRIME
  return math.floor(mixed / 7) % Rematches.ONE_IN == 0
end

function Rematches:hasStrongerTeam(person)
  local team = self.engine.VsSeeker.rematchTrainerId(person.id)
  return team ~= 0 and team ~= person.id
end

function Rematches:wantsBattle(person)
  local day = self.own.today()
  local player = tonumber(self.engine.Runtime.getSession().trainerId) or 0
  return self:kept("fought", person) ~= day and isTheirDay(day, person.id, player % 65536)
    and self:hasStrongerTeam(person)
end

-- Whether anybody with a number could fight again, today or another day.
function Rematches:canAny()
  for _, person in ipairs(self.people) do
    if self:hasNumber(person) and (self:isReady(person) or self:hasStrongerTeam(person)) then return true end
  end
  return false
end

-- Today's: those who wait on the map, those who will ask for a battle when
-- they are called, and whether somebody was beaten again today.
function Rematches:ofToday()
  local out, day = { waiting = {}, asking = {}, fought = false }, self.own.today()
  for _, person in ipairs(self.people) do
    if self:isReady(person) then
      out.waiting[#out.waiting + 1] = person
    elseif self:hasNumber(person) then
      if self:wantsBattle(person) then out.asking[#out.asking + 1] = person end
      out.fought = out.fought or self:kept("fought", person) == day
    end
  end
  return out
end

function Rematches:isOnThisMap(person) return self.engine.Map.current == person.map end

-- Their last team that was beaten.
function Rematches:lastTeam(person)
  local data = self.engine.VsSeekerData
  local row, last = data.REMATCHES[data.byBase[person.id]] or {}, person.id
  for _, id in ipairs(row) do
    if id ~= data.SKIP and self:isBeaten(id) then last = id end
  end
  return last
end

function Rematches:fill(words, person)
  local engine = self.engine
  local party = engine.Trainers.get(self:lastTeam(person)).party
  local name = engine.Pokemon.name(party[self.own.random(#party)].species)
  return (words:gsub("{MON}", name):gsub("{PLACE}", person.place))
end

function Rematches:oneOf(list) return list[self.own.random(#list)] end

-- What they say now.  It may be that they want a battle: then they wait.
function Rematches:speak(person)
  local voice, words = PhoneVoices[person.voice]
  if self:isReady(person) then
    words = self:isOnThisMap(person) and voice.sees or voice.waits
  elseif self:wantsBattle(person) then
    words = self:oneOf(voice.asks)
    self:keep("ready", person, true)
    self:raiseHands()
  else
    words = self.own.random(2) == 1 and person.says or self:oneOf(voice.talks)
  end
  return self:fill(words, person)
end

function Rematches:nameOf(person) return self.engine.Trainers.get(person.id).name end

function Rematches:contact(person)
  local isReady = self:isReady(person)
  return { id = person.contact, name = self:nameOf(person), place = person.place, road = person.place,
    spot = { map = person.map, trainer = person.id }, picture = { front = self.engine.Trainers.get(person.id).pic },
    battle = isReady and person.place or nil, asks = not isReady and self:wantsBattle(person),
    speak = function() return self:speak(person) end }
end

-- Those of the PHONE, as src/PhoneContacts.lua describes a person, in the
-- order of the road.
function Rematches:contacts()
  local out = {}
  for _, person in ipairs(self.people) do
    if self:hasNumber(person) then out[#out + 1] = self:contact(person) end
  end
  return out
end

-- Somebody to call the player, as a row of src/CallList.lua; those on the
-- same road only when they wait for a battle.  `isTime(row)`: whether they
-- have not called today.
function Rematches:caller(isTime)
  local able = {}
  for _, person in ipairs(self.people) do
    if self:hasNumber(person) and (self:isReady(person) or not self:isOnThisMap(person))
      and isTime({ id = person.contact, daily = true }) then
      able[#able + 1] = person
    end
  end
  if #able == 0 then return nil end
  local person = self:oneOf(able)
  return { id = person.contact, name = self:nameOf(person), words = self:speak(person), daily = true }
end

-- On the map, whoever waits for a battle has a hand up, as when the VS.
-- SEEKER finds them.
function Rematches:raiseHands()
  local engine, waiting = self.engine, false
  for _, person in ipairs(self.people) do
    waiting = waiting or self:isOnThisMap(person) and self:isReady(person)
  end
  if not waiting then return end
  local seeker, session = engine.VsSeeker, engine.Runtime.getSession()
  local infos, responders = seeker.gather(engine.Objects), {}
  for _, info in ipairs(infos) do
    local person = self.byId[info.trainerIdx]
    if person and self:isReady(person) then
      responders[#responders + 1] = { trainerIdx = info.trainerIdx, behavior = seeker.runningBehavior(info.graphicsId) }
    end
  end
  local state, store = seeker.state(session), seeker.store(session)
  seeker.startAllRespondantIdleMovements(infos, responders, state, store, engine.Objects)
end

-- Whose team it is, by the number of any of them.
function Rematches:personOf(id)
  local data = self.engine.VsSeekerData
  local row = data.REMATCHES[data.byAny[tonumber(id) or -1]]
  return row and self.byId[row[1]]
end

-- The message that their number is in the PHONE, with its fanfare.
function Rematches:tellNumber(person, done)
  local engine = self.engine
  local words = ("%s's number is now in the\nPHONE of the POKéPAD!"):format(self:nameOf(person))
  engine.Audio.playFanfare(FANFARE)
  engine.Message.show(words, { done = done })
end

-- After their first battle, once the player can walk: they say a word of
-- their own, and then the number is the player's.
function Rematches:announce(person)
  local engine = self.engine
  engine.StepEvents.queueEvent({ type = "phone_number", run = function(done)
    engine.Field.lock()
    engine.Message.show(PhoneVoices[person.voice].gives, { done = function()
      self:tellNumber(person, function()
        engine.Field.unlock()
        done()
      end)
    end })
  end })
end

function Rematches:installBattles()
  local seeker, rematch = self.engine.VsSeeker, self.engine.Rematch
  local isReady, won, wonAgain = seeker.isTrainerReadyForRematch, rematch.onTrainerBattleWon, rematch.onRematchBattleWon
  function seeker.isTrainerReadyForRematch(id, ...)
    local person = self:personOf(id)
    return person ~= nil and self:isReady(person) or isReady(id, ...)
  end
  function rematch.onTrainerBattleWon(session, id, ...)
    won(session, id, ...)
    if self.byId[id] then self:announce(self.byId[id]) end
  end
  function rematch.onRematchBattleWon(session, id, ...)
    wonAgain(session, id, ...)
    local person = self:personOf(id)
    if not person then return end
    self:keep("ready", person, nil)
    self:keep("fought", person, self.own.today())
  end
end

function Rematches:install()
  self:installBattles()
  local objects = self.engine.Objects
  local load = objects.loadMap
  function objects.loadMap(...)
    local loaded = load(...)
    if self.engine.Runtime.getSession() then self:raiseHands() end
    return loaded
  end
end

return Rematches
