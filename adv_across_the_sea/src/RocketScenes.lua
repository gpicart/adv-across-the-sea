-- Puts JESSIE, JAMES and MEOWTH (RocketTrio.lua) in the game's data, and plays
-- their scenes: they step up to the player, talk, both fight at once
-- (TwoFoes.lua) and, beaten, leave through the roof
-- (BlastOff.lua) or, under the sky, in their balloon (Balloon.lua).
local folder = (...):gsub("[^.]+$", "")
local MapmakerPeople = require(folder .. "MapmakerPeople")
local RocketEntrances = require(folder .. "RocketEntrances")
local RocketTrio = require(folder .. "RocketTrio")
local ScriptRows = require(folder .. "ScriptRows")

local RocketScenes = {}
RocketScenes.__index = RocketScenes

local say, jump, join = ScriptRows.say, ScriptRows.jump, ScriptRows.join
local MESSAGE, EQUAL = ScriptRows.MESSAGE, 1
local steps = MapmakerPeople.steps
local FIRST = 30701 -- two specials a meeting: the battle and the way out
local ENTRANCES = 30750 -- and one for whoever comes in with the scene
local NOTICE = 21 -- SE_PIN
local SURPRISE, WAIT = 0x62, 0x1C
local ORDER = { "james", "meowth", "jessie" } -- from left to right
local FIGHTERS = { "jessie", "james" }
local TOP = 3 -- POKéMON of each, in a battle against two
local SKILL, CLEVER = 12, 7 -- how good their POKéMON are, of 31, and the AI of the games' rivals
local LIKE = 351 -- FireRed's GRUNT of MT. MOON: their class, their prize and their music
local FIRST_TRAINER = 900 -- past FireRed's own
local SONG = "MUS_ENCOUNTER_ROCKET"
local WAITING, OVER, EARLY = 0, 1, 2
local AHEAD = { down = "up", up = "down" }

-- `region`: main.lua's row of Kanto, whose game their class and MEOWTH's
-- picture are of; `foes`: TwoFoes; `blast`:
-- BlastOff; `balloon`: Balloon; `johto(name)`: the number of a flag of
-- Johto, or nil while it is closed.
function RocketScenes.new(engine, region, foes, blast, balloon, johto)
  local names = engine.Constants.of(engine.GameVersion.get())
  return setmetatable({ engine = engine, region = region, foes = foes, blast = blast,
    balloon = balloon, johto = johto, species = names.species.byName,
    entrances = RocketEntrances.new(engine, balloon, ORDER) }, RocketScenes)
end

-- Goes over the meetings of the regions that are open.
function RocketScenes:meetings()
  local index = 0
  return function()
    repeat index = index + 1
    until not (RocketTrio.meetings[index] and RocketTrio.meetings[index].region == "johto" and not self.johto)
    if RocketTrio.meetings[index] then return index, RocketTrio.meetings[index] end
  end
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

-- Somebody of TEAM ROCKET, with `team` as the rows of RocketTrio.lua; `spare`:
-- who else they bring when the other one has more (src/EvenTeams.lua).
function RocketScenes:addTrainer(number, name, picture, isWoman, team, spare)
  local trainers, party = self.engine.Trainers.pack().trainers, self:party(team)
  local like = trainers[self.region.region.trainers + LIKE]
  trainers[number] = {
    name = name, className = like.className, class = like.class, baseMoney = like.baseMoney,
    encounterMusic = like.encounterMusic, items = {}, gender = isWoman and 1 or 0,
    pic = picture, aiFlags = CLEVER, party = party, partySize = #party, dialogs = {},
    spare = spare,
  }
end

function RocketScenes:addTrainers(index, meeting)
  for _, who in ipairs(FIGHTERS) do
    self:addTrainer(self:trainer(index, who), RocketTrio.NAMES[who], RocketTrio.PICTURES[who].number,
      who == "jessie", meeting.teams[who], who == "james" and meeting.teams.spare or nil)
  end
end

function RocketScenes:text(words) return self.engine.TextIR.fromAscii(words) end

-- A script stands still until `run(over, ctx)` calls `over()`.  Who loses is
-- taken to a CENTER, and the engine leaves the script there.
function RocketScenes:addSpecial(id, run)
  local Natives = self.engine.Natives
  Natives.ALLOW["special:" .. id] = function(ctx)
    local isOver = false
    Natives.awaitState(ctx, function() return isOver end)
    run(function() isOver = true end, ctx)
    return false
  end
end

function RocketScenes:foe(index, meeting, who)
  return { number = self:trainer(index, who), defeat = self:text(meeting.texts.defeat[who]),
    victory = self:text(meeting.texts.victory[who]) }
end

-- Takes people off the map, by their numbers `ids`, and gives where they were,
-- to draw them from there.
function RocketScenes:takeAway(names, ids)
  local people = {}
  for i, who in ipairs(names) do
    local person = self.engine.Objects.find(ids[who])
    people[i] = { x = person.cellX, y = person.cellY, sprite = person.graphicsId }
  end
  for _, who in ipairs(names) do self.engine.Objects.removeObject(ids[who]) end
  return people
end

-- Flying or, under the sky, getting into the balloon first.
function RocketScenes:leave(isOutside, over)
  local people = self:takeAway(ORDER, RocketTrio.PERSON)
  if not isOutside then return self.blast:start(people, over) end
  self.balloon:start(people, function(flying, far) self.blast:start(flying, over, { balloon = far }) end)
end

local function all(bytes)
  local out = {}
  if #bytes == 0 then return out end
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

function RocketScenes:song()
  local numbers = self.region.numbers
  return { op = "playbgm", [1] = numbers:song(numbers.from.songs.byName[SONG]), [2] = 0 }
end

-- `specials`: the battle and the way out; `ending`: the rows of who was there
-- in the region's game, after losing.
function RocketScenes:scripts(key, meeting, specials, ending)
  local play = self:song()
  local starts = join({ op = "lockall" }, { op = "playse", [1] = NOTICE }, play)
  local look = steps.moves(steps.PLAYER, { steps.LOOK[AHEAD[meeting.facing or "down"]] })
  local comes = join(all({ SURPRISE, WAIT, WAIT }), all(walkOf(meeting)))
  local out = {
    [key .. "seen"] = join(starts, look, comes, jump(key .. "talk")),
    -- From behind, where nobody comes from on foot.
    [key .. "spoken"] = join(starts, { op = "faceplayer" }, jump(key .. "talk")),
    [key .. "scheme"] = join({ say(key .. "hello", MESSAGE) }, { op = "closemessage" },
      { op = "special", [1] = specials.fight }, { op = "waitstate" }, { say(key .. "won", MESSAGE) },
      { op = "closemessage" }, { op = "special", [1] = specials.leave }, { op = "waitstate" },
      steps.setVar(meeting.var, OVER), { op = "setflag", [1] = meeting.hidden }, self:beaten(meeting),
      { op = "addvar", [1] = RocketTrio.MET, [2] = 1 }, { say(key .. "away", MESSAGE) }, { op = "closemessage" },
      ending, { op = "fadedefaultbgm" }, { op = "releaseall" }, { op = "end" }),
  }
  greet(key, out)
  local parts = { look = look, song = play, comes = comes, special = specials.entrance }
  for name, rows in pairs(meeting.entrance and RocketEntrances.scripts(key, meeting, parts) or {}) do
    out[name] = rows
  end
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

-- The picture of somebody of FireRed on the map.
function RocketScenes:picture(name)
  return self.region.numbers.from.event_objects.byName[name] + self.region.region.sprites
end

function RocketScenes:pictures()
  local out = { meowth = self:picture(RocketTrio.MEOWTH) }
  for who, picture in pairs(RocketTrio.PICTURES) do out[who] = picture.number end
  return out
end

function RocketScenes:addPeople(key, meeting, events)
  local sprites = self:pictures()
  if meeting.disguise then sprites.james = self:picture(meeting.disguise) end
  for _, who in ipairs(ORDER) do
    local at = { x = meeting.at[who].x, y = meeting.at[who].y, facing = meeting.facing or "down" }
    events.objects[#events.objects + 1] = MapmakerPeople.person(RocketTrio.PERSON[who], at,
      { id = sprites[who], region = self.region.region.id }, RocketEntrances.flagOf(meeting, who), key .. "spoken")
  end
  events.coordEvents = events.coordEvents or {}
  for _, spot in ipairs(meeting.spots) do
    events.coordEvents[#events.coordEvents + 1] = { x = spot.x, y = spot.y, elevation = 0, var = meeting.var,
      value = WAITING, scriptKey = key .. "seen" }
  end
end

-- What the engine does in a scene, by number.
function RocketScenes:addSpecials(index, meeting)
  local numbers = { fight = FIRST + (index - 1) * 2, leave = FIRST + (index - 1) * 2 + 1 }
  self:addSpecial(numbers.fight, function(over)
    self.foes:fight(self:foe(index, meeting, "jessie"), self:foe(index, meeting, "james"), over)
  end)
  self:addSpecial(numbers.leave, function(over) self:leave(meeting.outside, over) end)
  if meeting.entrance then
    numbers.entrance = ENTRANCES + index
    self:addSpecial(numbers.entrance, function(over) self.entrances:run(meeting, self:pictures(), over) end)
  end
  return numbers
end

function RocketScenes:addMeeting(index, meeting, bundle)
  local key = "rocket:" .. meeting.id .. ":"
  self:addTrainers(index, meeting)
  local specials = self:addSpecials(index, meeting)
  local ending = takeOut(bundle, meeting)
  for name, rows in pairs(self:scripts(key, meeting, specials, ending)) do rawset(bundle.scripts, name, rows) end
  for name, words in pairs(meeting.texts) do
    if type(words) == "string" then bundle.text[key .. name] = self:text(words) end
  end
  self:addPeople(key, meeting, bundle.events[meeting.map])
end

-- When the game is ready; `maps`: the game's.
function RocketScenes:addAll(maps)
  local bundle, touched = self.engine.Space.ensureBundle(nil), {}
  for times, words in ipairs(RocketTrio.greetings) do
    bundle.text[RocketScenes.greeting(times)] = self:text(words)
  end
  for i, meeting in self:meetings() do
    self:addMeeting(i, meeting, bundle)
    touched[meeting.map] = maps[meeting.map]
  end
  self.engine.Space.attachEventsToMaps(touched, bundle)
end

-- Hoenn's are the player's own game, with its numbers as they are.
function RocketScenes:flagOf(meeting, name)
  local numbers = self.region.numbers
  if meeting.region == "johto" then return self.johto(name) end
  if meeting.region == "hoenn" then return assert(numbers.to.flags.byName[name], name) end
  return numbers:flag(assert(numbers.from.flags.byName[name], name))
end

function RocketScenes:isPast(store, meeting)
  if meeting.past and store.flags[self:flagOf(meeting, meeting.past)] then return true end
  for _, one in ipairs(meeting.instead or {}) do
    local flag = self.engine.Flags.trainerFlagId(self.region.numbers:trainer(one.trainer))
    if not store.flags[flag] then return false end
  end
  return meeting.instead ~= nil
end

-- Their moment: each of `since` has happened, and `unless` is not so.
function RocketScenes:isTime(store, meeting)
  for _, name in ipairs(meeting.since or {}) do
    if not store.flags[self:flagOf(meeting, name)] then return false end
  end
  return not (meeting.unless and store.flags[self:flagOf(meeting, meeting.unless)])
end

-- 0 while they wait, 1 once it is over and 2 before it is time.
function RocketScenes:stateOf(store, meeting)
  if (store.vars[meeting.var] or WAITING) == OVER or self:isPast(store, meeting) then return OVER end
  return self:isTime(store, meeting) and WAITING or EARLY
end

-- A save that has gone by a place does not find them there, nor one that has
-- not reached their moment.
function RocketScenes:look(store)
  for _, meeting in self:meetings() do
    local state = self:stateOf(store, meeting)
    store.vars[meeting.var] = state
    store.flags[meeting.hidden] = state ~= WAITING or nil
  end
  RocketEntrances.look(store)
end

-- Whether a flag of the story says when they are in a place.
function RocketScenes:minds(meeting, flag)
  if not (meeting.since or meeting.unless) then return false end
  for _, name in ipairs(meeting.since or {}) do
    if flag == self:flagOf(meeting, name) then return true end
  end
  for _, name in pairs({ meeting.past, meeting.unless }) do
    if flag == self:flagOf(meeting, name) then return true end
  end
  return false
end

-- A flag of the story has changed: some may be waiting now, on this same map.
function RocketScenes:changed(flag)
  local flags, store = self.engine.Flags, self.engine.Space.store
  for _, meeting in self:meetings() do
    if self:minds(meeting, flag) then
      local state = self:stateOf(store, meeting)
      flags.setVar(store, nil, meeting.var, state)
      flags.setFlag(store, nil, meeting.hidden, state ~= WAITING)
      if state == WAITING and self.engine.Map.current == meeting.map then self:appear(meeting) end
    end
  end
end

function RocketScenes:appear(meeting)
  for _, who in ipairs(ORDER) do
    if not RocketEntrances.isAway(meeting, who) then self.engine.Objects.addObject(RocketTrio.PERSON[who]) end
  end
end

function RocketScenes:install()
  local flags = self.engine.Flags
  local load = flags.loadInto
  flags.loadInto = function(store, saved)
    local loaded = load(store, saved)
    self:look(store)
    return loaded
  end
  self.blast:install()
  self.balloon:install() -- the last one goes under
end

return RocketScenes
