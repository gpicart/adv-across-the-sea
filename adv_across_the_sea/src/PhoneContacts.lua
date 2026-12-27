-- Who can be called in Kanto and Johto, and what they say: those of the story
-- (src/PhoneWords.lua) and, after them, the trainers who were beaten
-- (src/Rematches.lua).  Hoenn's contacts are Emerald's (src/PhoneHoenn.lua).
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

local PhoneContacts = {}
PhoneContacts.__index = PhoneContacts

local HEARD = "phoneHeard" -- in the save: the last thing each one said

local ATLAS = { id = "atlas", name = Mapmaker.NAME, place = "Drawing somewhere", kind = "mapmaker",
  picture = { front = MapmakerPictures.NUMBER } }

-- `home`: a person of a map, by their number there.
PhoneContacts.PEOPLE = {
  kanto = {
    { id = "kanto.mom", name = "MOM", place = "PALLET TOWN", kind = "mother",
      picture = { home = "FR_PLAYERS_HOUSE_1F", person = 1, facing = "left" } },
    { id = "kanto.professor", name = "PROF. OAK", place = "PALLET TOWN", kind = "professor",
      picture = { file = "oak" } },
    ATLAS,
  },
  johto = {
    { id = "johto.mom", name = "MOM", place = "NEW BARK TOWN", kind = "mother",
      picture = { home = "JO_PLAYERS_HOUSE_1F", person = 1, facing = "down" } },
    { id = "johto.professor", name = "PROF. ELM", place = "NEW BARK TOWN", kind = "professor",
      picture = { home = "JO_ELMS_LAB", person = 1, facing = "down" } },
    ATLAS,
  },
}

-- `own`: progress (src/PhoneProgress.lua, by region), trainers
-- (src/Rematches.lua, by region; not every one has them), save, and
-- mapmaker(), which says how far ATLAS is, or nil before he is met.
function PhoneContacts.new(engine, own)
  return setmetatable({ engine = engine, own = own }, PhoneContacts)
end

-- What each kind has to say: the words, and `key`, which changes when they
-- have something new.  `battle` is where they wait for one.
local SAYS = {}

function SAYS.mother(_, region, progress)
  local words, badges = PhoneWords.mother[region], progress.badges()
  local key = progress.isChampion() and "champion" or badges
  return { words = words[key], key = tostring(key) }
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
  local out = { id = person.id, name = person.name, place = person.place,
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

-- Those of a region's story; nobody until it begins, or while the region is
-- closed.
function PhoneContacts:people(region)
  local progress, out = self.own.progress[region], {}
  if not (progress and progress.begun()) then return out end
  for _, person in ipairs(PhoneContacts.PEOPLE[region]) do
    local says = SAYS[person.kind](self, region, progress)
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
