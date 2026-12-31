-- JESSIE, JAMES and MEOWTH once their story is over (src/HeistStory.lua): by
-- the door of VIRIDIAN's GYM they wait for GIOVANNI, who never comes, and
-- battle the player once a week.  Their number is in the PHONE.
local folder = (...):gsub("[^.]+$", "")
local MapmakerPeople = require(folder .. "MapmakerPeople")
local OwnCalendar = require(folder .. "OwnCalendar")
local RocketTrio = require(folder .. "RocketTrio")
local ScriptRows = require(folder .. "ScriptRows")

local RocketRematch = {}
RocketRematch.__index = RocketRematch

local say, join = ScriptRows.say, ScriptRows.join
local MESSAGE = ScriptRows.MESSAGE
local KEY = "rocketweek:"
local FIRST_SPECIAL, FIRST_TRAINER = 30790, 960 -- past those of src/HeistScenes.lua
local DAY, MONDAY = 86400, 3 -- in seconds; the first of all days was a Thursday
local WEEKS = 60000 -- as many as a variable can tell apart

RocketRematch.WEEK, RocketRematch.HIDDEN = 0x2FF4C, 0x2F50 -- the week of the last battle, and our flag
RocketRematch.PLACE = {
  map = "FR_VIRIDIAN_CITY",
  at = { james = { x = 38, y = 10 }, meowth = { x = 39, y = 10 }, jessie = { x = 40, y = 10 } },
}
RocketRematch.TEAMS = {
  jessie = { { "WOBBUFFET", 70 }, { "SEVIPER", 70 }, { "ARBOK", 72 } },
  james = { { "WEEZING", 70 }, { "CACTURNE", 70 }, { "VICTREEBEL", 72 } },
}
RocketRematch.TEXTS = {
  hello = "JESSIE: The BOSS will open that door\nany minute now.\\p"
    .. "JAMES: That's what we said last\nweek. And the week before.\\p"
    .. "MEOWTH: He's not coming, is he?\\p"
    .. "JESSIE: Then we'll keep in shape!\nYou there, {PLAYER}! Let's go!",
  won = "JAMES: Same time next week?\\p"
    .. "JESSIE: JAMES! We don't make\nappointments with the enemy!\\p"
    .. "MEOWTH: …Same time next week, kid.",
  away = "You can hear them far away:\n“Mind the treees!”",
}
RocketRematch.DEFEAT = { jessie = "My hair! …Is it\nstill good?", james = "I nearly had you!\nDidn't I?" }
RocketRematch.VICTORY = { jessie = "Did you see that,\nBOSS? …BOSS?", james = "We won? Somebody take\na picture!" }

-- `trio`: RocketScenes; `isOn()`: whether their story is over; `now()`: as
-- os.time gives it.
function RocketRematch.new(trio, isOn, now)
  return setmetatable({ trio = trio, engine = trio.engine, isOn = isOn, now = now or OwnCalendar.now }, RocketRematch)
end

-- Weeks begin on Monday, and are never 0.
function RocketRematch:week() return math.floor((self.now() / DAY + MONDAY) / 7) % WEEKS + 1 end

function RocketRematch:isWaiting()
  return self.isOn() and (self.engine.Space.store.vars[RocketRematch.WEEK] or 0) ~= self:week()
end

-- For the PHONE (src/PhoneWords.lua); nil while they have not left a number.
function RocketRematch:news()
  if not self.isOn() then return nil end
  return self:isWaiting() and "waits" or "rests"
end

function RocketRematch:refresh(store) store.flags[RocketRematch.HIDDEN] = not self:isWaiting() or nil end

function RocketRematch:addSpecials()
  local trio, numbers = self.trio, {}
  for i, who in ipairs({ "jessie", "james" }) do
    numbers[who] = trio.region.region.trainers + FIRST_TRAINER + i
    trio:addTrainer(numbers[who], RocketTrio.NAMES[who], RocketTrio.PICTURES[who].number, who == "jessie",
      RocketRematch.TEAMS[who])
  end
  local function foe(who)
    return { number = numbers[who], defeat = trio:text(RocketRematch.DEFEAT[who]),
      victory = trio:text(RocketRematch.VICTORY[who]) }
  end
  trio:addSpecial(FIRST_SPECIAL, function(over) trio.foes:fight(foe("jessie"), foe("james"), over) end)
  trio:addSpecial(FIRST_SPECIAL + 1, function(over)
    local store = self.engine.Space.store
    store.vars[RocketRematch.WEEK] = self:week()
    trio:leave(true, over)
  end)
end

local function speaks(name) return join({ say(KEY .. name, MESSAGE) }, { op = "closemessage" }) end

local function play(special) return { { op = "special", [1] = special }, { op = "waitstate" } } end

function RocketRematch:addAll(maps)
  local bundle, place = self.engine.Space.ensureBundle(nil), RocketRematch.PLACE
  self:addSpecials()
  for name, words in pairs(RocketRematch.TEXTS) do bundle.text[KEY .. name] = self.trio:text(words) end
  rawset(bundle.scripts, KEY .. "talk", join({ op = "lockall" }, { op = "faceplayer" }, self.trio:song(),
    speaks("hello"), play(FIRST_SPECIAL), speaks("won"), play(FIRST_SPECIAL + 1), speaks("away"),
    { op = "fadedefaultbgm" }, { op = "releaseall" }, { op = "end" }))
  local objects, sprites = bundle.events[place.map].objects, self.trio:pictures()
  for who, at in pairs(place.at) do
    objects[#objects + 1] = MapmakerPeople.person(RocketTrio.PERSON[who], { x = at.x, y = at.y, facing = "down" },
      { id = sprites[who], region = self.trio.region.region.id }, RocketRematch.HIDDEN, KEY .. "talk")
  end
  self.engine.Space.attachEventsToMaps({ [place.map] = maps[place.map] }, bundle)
end

return RocketRematch
