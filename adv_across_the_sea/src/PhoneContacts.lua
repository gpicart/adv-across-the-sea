-- Who can be called in Kanto and Johto, and what they say: those of the story
-- (src/PhoneWords.lua), the DAY-CAREs (src/DayCares.lua) and, after them, the
-- trainers who were beaten (src/Rematches.lua).  Hoenn's contacts are Emerald's
-- (src/PhoneHoenn.lua), which puts those of Hoenn here among them.
--
-- A contact, there and here, is
--   id, name    "kanto.mom", "MOM"
--   note        the line under the name: where they are, or their news
--   place       what is written instead when the note is too long
--   mark        "news", "ready" for a battle, "ask" when they will want one if
--               they are called, or nil
--   road        a trainer's: the name of the place they are on
--   spot        a trainer's: { map, trainer }, to find them there
--   picture     as src/PhonePictures.lua takes it
--   call()      what they say now: { ir, ctx }, as src/CallBox.lua takes it, or
--               a message of Emerald's Match Call
local folder = (...):gsub("[^.]+$", "")
local Mapmaker = require(folder .. "Mapmaker")
local MapmakerPictures = require(folder .. "MapmakerPictures")
local PhoneWords = require(folder .. "PhoneWords")
local RocketTrio = require(folder .. "RocketTrio")

local PhoneContacts = {}
PhoneContacts.__index = PhoneContacts

local DayCares = require(folder .. "DayCares")

local HEARD = "phoneHeard" -- in the save: the last thing each one said

local ATLAS = { id = "atlas", name = Mapmaker.NAME, place = "Drawing somewhere", kind = "mapmaker",
  picture = { front = MapmakerPictures.NUMBER } }

-- JESSIE, who leaves her number by accident (src/RocketRematch.lua).
local ROCKET = { id = "rocket", name = "JESSIE", place = "VIRIDIAN CITY", kind = "rocket",
  picture = { front = RocketTrio.PICTURES.jessie.number } }

local function dayCare(id, place, home, person, single)
  return { id = id, name = DayCares.NAME, place = place, kind = "dayCare", single = single,
    picture = { home = home, person = person, facing = "down" } }
end

-- `home`: a person of a map, by their number there.  `single`: a DAY-CARE for
-- one POKéMON.
PhoneContacts.PEOPLE = {
  kanto = {
    { id = "kanto.mom", place = "PALLET TOWN", kind = "mother",
      picture = { home = "FR_PLAYERS_HOUSE_1F", person = 1, facing = "left" } },
    { id = "kanto.professor", name = "PROF. OAK", place = "PALLET TOWN", kind = "professor",
      picture = { file = "oak" } },
    ATLAS, ROCKET,
    dayCare("kanto.dayCareRoute5", "ROUTE 5", "FR_ROUTE_5_POKEMON_DAY_CARE", 1, true),
    dayCare("kanto.dayCare", "FOUR ISLAND", "FR_FOUR_ISLAND", 1),
  },
  hoenn = { dayCare("hoenn.dayCare", "ROUTE 117", "EM_ROUTE117", 3) },
  johto = {
    { id = "johto.mom", place = "NEW BARK TOWN", kind = "mother",
      picture = { home = "JO_PLAYERS_HOUSE_1F", person = 1, facing = "down" } },
    { id = "johto.professor", name = "PROF. ELM", place = "NEW BARK TOWN", kind = "professor",
      picture = { home = "JO_ELMS_LAB", person = 1, facing = "down" } },
    ATLAS, ROCKET,
    { id = "johto.buena", name = "BUENA", place = "GOLDENROD CITY", kind = "buena",
      picture = { home = "JO_RADIO_TOWER_2F", person = 10, facing = "down" } },
    dayCare("johto.dayCare", "ROUTE 34", "JO_ROUTE_34", 1),
  },
}

-- `own`: progress (src/PhoneProgress.lua, by region), trainers
-- (src/Rematches.lua, by region; not every one has them), save, dayCares
-- (src/DayCares.lua), mothers (src/Mothers.lua), buena (src/BuenaShow.lua), mapmaker(), which says
-- how far ATLAS is, or nil before he is met, and rocket(), the same for JESSIE.
function PhoneContacts.new(engine, own)
  return setmetatable({ engine = engine, own = own }, PhoneContacts)
end

-- What each kind has to say: the words, and `key`, which changes when they
-- have something new.  `battle` is where they wait for one.
local SAYS = {}

function SAYS.mother(self, region, progress)
  local key = progress.isChampion() and "champion" or progress.badges()
  local own, elsewhere = PhoneWords.mother[region][key], PhoneWords.otherMother[region][key]
  local mothers = self.own.mothers
  return { name = mothers:name(region), words = mothers:words(region, own, elsewhere), key = tostring(key) }
end

function SAYS.professor(self, _, progress)
  local dex, engine = self.engine.Runtime.getSession().dex, self.engine
  local seen, caught = 0, 0
  for species = 1, progress.dex do
    if engine.Dex.isSeen(dex, species) then seen = seen + 1 end
    if engine.Dex.isCaught(dex, species) then caught = caught + 1 end
  end
  local rows, reached = PhoneWords.professor, 1
  for index, row in ipairs(rows) do
    if caught >= row.from * progress.dex then reached = index end
  end
  local count = rows.count:gsub("{REGION}", progress.name):format(seen, caught, progress.dex)
  return { words = count .. "\\p" .. rows[reached].says, key = tostring(reached) }
end

function SAYS.mapmaker(self)
  local now = self.own.mapmaker()
  local row = now and PhoneWords.mapmaker[now]
  return row and { words = row.says, battle = row.battle }
end

function SAYS.rocket(self)
  local row = PhoneWords.rocket[self.own.rocket and self.own.rocket()]
  return row and { words = row.says, battle = row.battle }
end

function SAYS.dayCare(self, region, _, person) return self.own.dayCares:says(region, person) end

-- Whoever filled her BLUE CARD has her number.
function SAYS.buena(self)
  local buena = self.own.buena
  if not buena:isFriend() then return end
  local word = buena:password()
  return { words = PhoneWords.buena[buena:isDone() and "done" or "open"]:gsub("{FIRST}", word:sub(1, 1)) }
end

function PhoneContacts:heard(id) return (self.own.save:get(HEARD) or {})[id] end

function PhoneContacts:remember(id, key)
  local all = {}
  for one, said in pairs(self.own.save:get(HEARD) or {}) do all[one] = said end
  all[id] = key
  self.own.save:set(HEARD, all)
end

function PhoneContacts:text(words)
  local engine = self.engine
  return { ir = engine.TextIR.fromAscii(words), ctx = engine.MatchCall.textCtx(engine.Runtime.getSession()) }
end

function PhoneContacts:contact(person, says)
  local out = { id = person.id, name = says.name or person.name, place = person.place,
    note = person.place, picture = person.picture, road = person.road, spot = person.spot }
  if says.battle then
    out.mark, out.note = "ready", "Battle! " .. says.battle
  elseif says.asks then
    out.mark, out.note = "ask", "Call! " .. person.place
  elseif says.key and self:heard(person.id) ~= says.key then
    out.mark, out.note = "news", "Has news for you!"
  end
  function out.call()
    if says.key then self:remember(person.id, says.key) end
    return self:text(says.speak and says.speak() or says.words)
  end
  return out
end

function PhoneContacts:whereIsMapmaker() return self.own.mapmaker() end

-- Whether a region has a page: not until its story begins, nor while the
-- region is closed.
function PhoneContacts:isOn(region)
  local progress = self.own.progress[region]
  return progress ~= nil and progress.begun()
end

-- Those of a region's story.
function PhoneContacts:people(region)
  local progress, out = self.own.progress[region], {}
  if not self:isOn(region) then return out end
  for _, person in ipairs(PhoneContacts.PEOPLE[region]) do
    local says = SAYS[person.kind](self, region, progress, person)
    if says then out[#out + 1] = self:contact(person, says) end
  end
  return out
end

-- The contacts of a region: after those of its story, the trainers.
function PhoneContacts:list(region)
  local out, trainers = self:people(region), self.own.trainers[region]
  if #out == 0 then return out end
  for _, trainer in ipairs(trainers and trainers:contacts() or {}) do
    out[#out + 1] = self:contact(trainer, trainer)
  end
  return out
end

-- The DAY-CARE of a region calls when there is an EGG, unless the player has
-- heard of it: a call as src/Calls.lua makes them.
function PhoneContacts:eggCall(region)
  for _, person in ipairs(PhoneContacts.PEOPLE[region]) do
    local says = person.kind == "dayCare" and self.own.dayCares:says(region, person)
    if says and says.key and self:heard(person.id) ~= says.key then
      return { name = person.name, words = says.words, heard = function() self:remember(person.id, says.key) end }
    end
  end
end

-- Whether the player can call `id`, one of the story, for who calls the
-- player.
function PhoneContacts:hasNumber(id)
  for region in pairs(PhoneContacts.PEOPLE) do
    for _, contact in ipairs(self:people(region)) do
      if contact.id == id then return true end
    end
  end
  return false
end

return PhoneContacts
