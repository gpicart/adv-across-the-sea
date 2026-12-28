-- Puts JESSIE, JAMES and MEOWTH (RocketTrio.lua) in the game's data, and plays
-- their scenes: they step up to the player, talk, both fight at once
-- (TwoFoes.lua) and, beaten, leave through the roof (BlastOff.lua).
local folder = (...):gsub("[^.]+$", "")
local MapmakerPeople = require(folder .. "MapmakerPeople")
local RocketTrio = require(folder .. "RocketTrio")
local ScriptRows = require(folder .. "ScriptRows")

local RocketScenes = {}
RocketScenes.__index = RocketScenes

local say, jump, join = ScriptRows.say, ScriptRows.jump, ScriptRows.join
local MESSAGE, EQUAL = ScriptRows.MESSAGE, 1
local steps = MapmakerPeople.steps
local FIRST = 30701 -- two specials a meeting: the battle and the way out
local NOTICE = 21 -- SE_PIN
local SURPRISE, WAIT = 0x62, 0x1C
local ORDER = { "james", "meowth", "jessie" } -- from left to right
local FIGHTERS = { "jessie", "james" }
local TOP = 3 -- POKéMON of each, in a battle against two
local SKILL, CLEVER = 12, 7 -- how good their POKéMON are, of 31, and the AI of the games' rivals
local LIKE = 351 -- FireRed's GRUNT of MT. MOON: their class, their prize and their music
local FIRST_TRAINER = 900 -- past FireRed's own
local SONG = "MUS_ENCOUNTER_ROCKET"
local AHEAD = { down = "up", up = "down" }

-- `region`: main.lua's row of the region they are in; `foes`: TwoFoes, `blast`:
-- BlastOff.
function RocketScenes.new(engine, region, foes, blast)
  local names = engine.Constants.of(engine.GameVersion.get())
  return setmetatable({ engine = engine, region = region, foes = foes, blast = blast,
    species = names.species.byName }, RocketScenes)
end

function RocketScenes:trainer(index, who)
  return self.region.region.trainers + FIRST_TRAINER + (index - 1) * 2 + (who == "jessie" and 0 or 1)
end

function RocketScenes:party(rows)
  assert(#rows <= TOP, "three at most")
  local out = {}
  for i, row in ipairs(rows) do
    out[i] = { species = assert(self.species["SPECIES_" .. row[1]], row[1]), level = row[2], iv = SKILL }
  end
  return out
end

function RocketScenes:addTrainers(index, meeting)
  local trainers = self.engine.Trainers.pack().trainers
  local like = trainers[self.region.region.trainers + LIKE]
  for _, who in ipairs(FIGHTERS) do
    local party = self:party(meeting.teams[who])
    trainers[self:trainer(index, who)] = {
      name = RocketTrio.NAMES[who], className = like.className, class = like.class, baseMoney = like.baseMoney,
      encounterMusic = like.encounterMusic, items = {}, gender = who == "jessie" and 1 or 0,
      pic = RocketTrio.PICTURES[who].number, aiFlags = CLEVER, party = party, partySize = #party, dialogs = {},
    }
  end
end

function RocketScenes:text(words) return self.engine.TextIR.fromAscii(words) end

-- A script stands still until `over()`.  Who loses is taken to a CENTER, and
-- the engine leaves the script there.
function RocketScenes:addSpecial(id, run)
  local Natives = self.engine.Natives
  Natives.ALLOW["special:" .. id] = function(ctx)
    local isOver = false
    Natives.awaitState(ctx, function() return isOver end)
    run(function() isOver = true end)
    return false
  end
end

function RocketScenes:foe(index, meeting, who)
  return { number = self:trainer(index, who), defeat = self:text(meeting.texts.defeat[who]),
    victory = self:text(meeting.texts.victory[who]) }
end

-- They are taken off the map and drawn flying from where they were.
function RocketScenes:leave(over)
  local people = {}
  for i, who in ipairs(ORDER) do
    local person = self.engine.Objects.find(RocketTrio.PERSON[who])
    people[i] = { x = person.cellX, y = person.cellY, sprite = person.graphicsId }
  end
  for _, who in ipairs(ORDER) do self.engine.Objects.removeObject(RocketTrio.PERSON[who]) end
  self.blast:start(people, over)
end

local function all(bytes)
  local out = {}
  for i, who in ipairs(ORDER) do out[i] = steps.moves(RocketTrio.PERSON[who], { unpack(bytes) }) end
  out[#out + 1] = steps.wait(RocketTrio.PERSON.jessie)
  return out
end

-- They greet the player as somebody they have met that many times.
local function greet(key, out)
  local met, last, asks = RocketTrio.MET, #RocketTrio.greetings, {}
  for times = 1, last do
    local mine = key .. "greets" .. times
    out[mine] = join({ say(RocketScenes.greeting(times), MESSAGE) }, jump(key .. "scheme"))
    asks[#asks + 1] = { op = "compare_var_to_value", var = met, value = times - 1, [1] = met, [2] = times - 1 }
    asks[#asks + 1] = { op = "goto_if", cond = EQUAL, target = mine, [1] = EQUAL, [2] = mine }
  end
  out[key .. "talk"] = join(asks, jump(key .. "greets" .. last))
end

function RocketScenes.greeting(times) return "rocket:greeting" .. times end

local function walkOf(meeting)
  local way = {}
  for i = 1, meeting.walk or 1 do way[i] = meeting.facing or "down" end
  return steps.along(way)
end

-- `specials`: the battle and the way out; `ending`: the rows of who was there
-- in the region's game, after losing.
function RocketScenes:scripts(key, meeting, specials, ending)
  local song = self.region.numbers:song(self.region.numbers.from.songs.byName[SONG])
  local play = { op = "playbgm", [1] = song, [2] = 0 }
  local starts = join({ op = "lockall" }, { op = "playse", [1] = NOTICE }, play)
  local out = {
    [key .. "seen"] = join(starts, steps.moves(steps.PLAYER, { steps.LOOK[AHEAD[meeting.facing or "down"]] }),
      all({ SURPRISE, WAIT, WAIT }), all(walkOf(meeting)), jump(key .. "talk")),
    -- From behind, where nobody comes from on foot.
    [key .. "spoken"] = join(starts, { op = "faceplayer" }, jump(key .. "talk")),
    [key .. "scheme"] = join({ say(key .. "hello", MESSAGE) }, { op = "closemessage" },
      { op = "special", [1] = specials.fight }, { op = "waitstate" }, { say(key .. "won", MESSAGE) },
      { op = "closemessage" }, { op = "special", [1] = specials.leave }, { op = "waitstate" },
      steps.setVar(meeting.var, 1), { op = "setflag", [1] = meeting.hidden }, self:beaten(meeting),
      { op = "addvar", [1] = RocketTrio.MET, [2] = 1 }, { say(key .. "away", MESSAGE) }, { op = "closemessage" },
      ending, { op = "fadedefaultbgm" }, { op = "releaseall" }, { op = "end" }),
  }
  greet(key, out)
  return out
end

-- Who they stand in for.
function RocketScenes:beaten(meeting)
  local rows = {}
  for i, one in ipairs(meeting.instead or {}) do
    rows[i] = { op = "settrainerflag", [1] = self.region.numbers:trainer(one.trainer) }
  end
  return rows
end

-- Takes who was there out of the map, and answers what comes after beating the
-- one that `ending` says, without its goodbye.
local function takeOut(bundle, meeting)
  local objects, ending = bundle.events[meeting.map].objects, {}
  for index, one in ipairs(meeting.instead or {}) do
    for i = #objects, 1, -1 do
      if objects[i].x == one.x and objects[i].y == one.y then
        local gone = table.remove(objects, i)
        if index == meeting.ending then ending = RocketScenes.sceneOf(bundle.scripts, gone.scriptKey) end
      end
    end
  end
  return ending
end

function RocketScenes.sceneOf(scripts, key)
  for _, row in ipairs(scripts[key]) do
    if row.op == "trainerbattle" then
      local scene = {}
      for _, step in ipairs(scripts[row.eventScript]) do
        if step.op == "release" or step.op == "end" then break end
        scene[#scene + 1] = step
      end
      return scene
    end
  end
  error("nobody to beat in " .. key, 0)
end

function RocketScenes:addPeople(key, meeting, events)
  local host = self.region
  local sprites = { meowth = host.numbers.from.event_objects.byName[RocketTrio.MEOWTH] + host.region.sprites }
  for who, picture in pairs(RocketTrio.PICTURES) do sprites[who] = picture.number end
  for _, who in ipairs(ORDER) do
    local at = { x = meeting.at[who].x, y = meeting.at[who].y, facing = meeting.facing or "down" }
    events.objects[#events.objects + 1] = MapmakerPeople.person(RocketTrio.PERSON[who], at,
      { id = sprites[who], region = host.region.id }, meeting.hidden, key .. "spoken")
  end
  events.coordEvents = events.coordEvents or {}
  for _, spot in ipairs(meeting.spots) do
    events.coordEvents[#events.coordEvents + 1] = { x = spot.x, y = spot.y, elevation = 0, var = meeting.var,
      value = 0, scriptKey = key .. "seen" }
  end
end

function RocketScenes:addMeeting(index, meeting, bundle)
  local key = "rocket:" .. meeting.id .. ":"
  local specials = { fight = FIRST + (index - 1) * 2, leave = FIRST + (index - 1) * 2 + 1 }
  self:addTrainers(index, meeting)
  self:addSpecial(specials.fight, function(over)
    self.foes:fight(self:foe(index, meeting, "jessie"), self:foe(index, meeting, "james"), over)
  end)
  self:addSpecial(specials.leave, function(over) self:leave(over) end)
  local ending = takeOut(bundle, meeting)
  for name, rows in pairs(self:scripts(key, meeting, specials, ending)) do rawset(bundle.scripts, name, rows) end
  for _, name in ipairs({ "hello", "won", "away" }) do bundle.text[key .. name] = self:text(meeting.texts[name]) end
  self:addPeople(key, meeting, bundle.events[meeting.map])
end

-- When the game is ready; `maps`: the game's.
function RocketScenes:addAll(maps)
  local bundle, touched = self.engine.Space.ensureBundle(nil), {}
  for times, words in ipairs(RocketTrio.greetings) do
    bundle.text[RocketScenes.greeting(times)] = self:text(words)
  end
  for i, meeting in ipairs(RocketTrio.meetings) do
    self:addMeeting(i, meeting, bundle)
    touched[meeting.map] = maps[meeting.map]
  end
  self.engine.Space.attachEventsToMaps(touched, bundle)
end

function RocketScenes:isPast(store, meeting)
  local numbers = self.region.numbers
  if store.flags[numbers:flag(numbers.from.flags.byName[meeting.past])] then return true end
  for _, one in ipairs(meeting.instead or {}) do
    if not store.flags[self.engine.Flags.trainerFlagId(numbers:trainer(one.trainer))] then return false end
  end
  return meeting.instead ~= nil
end

-- A save that has gone by a place does not find them there.
function RocketScenes:skip(store)
  for _, meeting in ipairs(RocketTrio.meetings) do
    if not store.flags[meeting.hidden] and self:isPast(store, meeting) then
      store.flags[meeting.hidden], store.vars[meeting.var] = true, 1
    end
  end
end

function RocketScenes:install()
  local flags = self.engine.Flags
  local load = flags.loadInto
  flags.loadInto = function(store, saved)
    local loaded = load(store, saved)
    self:skip(store)
    return loaded
  end
  self.blast:install()
end

return RocketScenes
