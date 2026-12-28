-- Puts the robbery of the SEA MAP (src/HeistStory.lua) in the game's data and
-- plays it.  The map never leaves the bag: whatever happens, and also if the
-- game is turned off, the player has it.
local folder = (...):gsub("[^.]+$", "")
local HeistStory = require(folder .. "HeistStory")
local MapmakerPeople = require(folder .. "MapmakerPeople")
local OverMap = require(folder .. "OverMap")
local RocketEntrances = require(folder .. "RocketEntrances")
local RocketTrio = require(folder .. "RocketTrio")
local ScriptRows = require(folder .. "ScriptRows")

local HeistScenes = {}
HeistScenes.__index = HeistScenes

local say, when, jump, join = ScriptRows.say, ScriptRows.when, ScriptRows.jump, ScriptRows.join
local MESSAGE, RESULT = ScriptRows.MESSAGE, ScriptRows.RESULT
local steps = MapmakerPeople.steps
local TRIO, PAIR = { "james", "meowth", "jessie" }, { "butch", "cassidy" }
local FIRST_SPECIAL = 30770 -- past those of src/RocketScenes.lua
local FIRST_TRAINER = 950 -- of the region's own, past the same ones
local WON, LOST = 1, 0
local NOTICE, SURPRISE = 21, 0x62 -- SE_PIN, and the mark over a head
local MARGIN = 18 -- from the corner of the screen where somebody is lost from sight
local AHEAD = { down = "up", up = "down", left = "right", right = "left" }

-- `trio`: RocketScenes; `tumble`: Tumble; `isReady()`: whether the player has
-- the finished map.
function HeistScenes.new(trio, tumble, isReady)
  return setmetatable({ trio = trio, engine = trio.engine, tumble = tumble, isReady = isReady,
    last = FIRST_SPECIAL - 1 }, HeistScenes)
end

function HeistScenes:special(run)
  self.last = self.last + 1
  self.trio:addSpecial(self.last, run)
  return self.last
end

function HeistScenes:trainerOf(index) return self.trio.region.region.trainers + FIRST_TRAINER + index end

function HeistScenes:addTrainers()
  self.numbers = {}
  for i, who in ipairs(PAIR) do
    self.numbers[who] = self:trainerOf(i)
    self.trio:addTrainer(self.numbers[who], HeistStory.NAMES[who], HeistStory.PICTURES[who].number,
      who == "cassidy", HeistStory.teams[who])
  end
  self.numbers.jessie = self:trainerOf(#PAIR + 1)
  self.trio:addTrainer(self.numbers.jessie, RocketTrio.NAMES.jessie, RocketTrio.PICTURES.jessie.number, true,
    { { HeistStory.ally, 1 } })
end

function HeistScenes:foe(who)
  return { number = self.numbers[who], defeat = self.trio:text(HeistStory.texts.defeat[who]),
    victory = self.trio:text(HeistStory.texts.victory[who]) }
end

function HeistScenes:fight(over, ctx)
  local engine = self.engine
  local ally = { id = "jessieBeside", number = self.numbers.jessie, name = RocketTrio.NAMES.jessie,
    species = self.trio.species["SPECIES_" .. HeistStory.ally], back = HeistStory.BACK }
  self.trio.foes:fightBeside(self:foe("butch"), self:foe("cassidy"), ally, function(isWon)
    engine.Flags.setVar(engine.Space.store, ctx, RESULT, isWon and WON or LOST)
    over()
  end)
end

-- Where the three land, by the player's cell.
function HeistScenes.landings(port, player)
  for _, spot in ipairs(port.spots) do
    if spot.x == player.cellX and spot.y == player.cellY then
      local out = {}
      for who, off in pairs(spot.falls) do out[who] = { x = spot.x + off[1], y = spot.y + off[2] } end
      return out
    end
  end
  return HeistScenes.landings(port, { cellX = port.spots[1].x, cellY = port.spots[1].y })
end

function HeistScenes:appear(id, at, facing)
  local objects = self.engine.Objects
  objects.addObject(id)
  objects.setObjectXY(id, at.x, at.y)
  objects.turnObject(id, facing)
end

-- Up they go with it, until somebody bursts the balloon.
function HeistScenes:rob(port, over)
  local trio, to = self.trio, HeistScenes.landings(port, self.engine.Player)
  trio.balloon:start(trio:takeAway(TRIO, RocketTrio.PERSON), function(people)
    for i, who in ipairs(TRIO) do people[i].to = to[who] end
    trio.engine.Audio.playSe(trio.blast.songs.bang)
    self.tumble:start(people, function()
      for _, who in ipairs(TRIO) do self:appear(RocketTrio.PERSON[who], to[who], AHEAD[port.facing]) end
      over()
    end)
  end)
end

function HeistScenes:enter(port, over)
  for _, who in ipairs(PAIR) do self:appear(HeistStory.PERSON[who], port.from[who], port.facing) end
  over()
end

-- Off into the sky: the two, and then the three.
function HeistScenes:blast(who, ids, over)
  local far = OverMap.corner(self.engine, 1, MARGIN)
  self.trio.blast:start(self.trio:takeAway(who, ids), over, far)
end

function HeistScenes:addSpecials(port)
  local trio = self.trio
  local out = {
    arrive = self:special(function(over) trio.entrances:run(port, trio:pictures(), over) end),
    rob = self:special(function(over) self:rob(port, over) end),
    enter = self:special(function(over) self:enter(port, over) end),
  }
  for name, number in pairs(self.shared) do out[name] = number end
  return out
end

local function play(special) return { { op = "special", [1] = special }, { op = "waitstate" } } end

local function speaks(key) return join({ say(key, MESSAGE) }, { op = "closemessage" }) end

local function together(who, ids, bytes)
  local out = {}
  for i, one in ipairs(who) do out[i] = steps.moves(ids[one], { unpack(bytes) }) end
  out[#out + 1] = steps.wait(ids[who[#who]])
  return out
end

function HeistScenes:scripts(port, specials)
  local key, words = "heist:" .. port.id .. ":", "heist:"
  local ahead = steps.moves(steps.PLAYER, { steps.LOOK[AHEAD[port.facing]] })
  return {
    [key .. "seen"] = join({ op = "lockall" }, { op = "playse", [1] = NOTICE }, self.trio:song(), ahead,
      steps.wait(steps.PLAYER), play(specials.arrive), speaks(words .. "hello"), speaks(words .. "robbed"),
      play(specials.rob), speaks(words .. "burst"), together(TRIO, RocketTrio.PERSON, { SURPRISE }),
      play(specials.enter),
      together(PAIR, HeistStory.PERSON, steps.along(port.comes)), speaks(words .. "pair"), speaks(words .. "beside"),
      play(specials.fight), { when(LOST, key .. "lost") }, speaks(words .. "won"), jump(key .. "after")),
    [key .. "lost"] = join(speaks(words .. "lost"), jump(key .. "after")),
    [key .. "after"] = join(play(specials.pairAway), speaks(words .. "back"), speaks(words .. "regret"),
      play(specials.trioAway), steps.setVar(HeistStory.STATE, HeistStory.OVER), speaks(words .. "away"),
      { op = "fadedefaultbgm" }, { op = "releaseall" }, { op = "end" }),
  }
end

function HeistScenes:addPeople(port, events)
  local sprites, region = self.trio:pictures(), self.trio.region.region.id
  local function add(id, at, sprite)
    events.objects[#events.objects + 1] = MapmakerPeople.person(id, { x = at.x, y = at.y, facing = port.facing },
      { id = sprite, region = region }, RocketEntrances.OFFSTAGE)
  end
  for _, who in ipairs(TRIO) do add(RocketTrio.PERSON[who], port.at[who], sprites[who]) end
  for _, who in ipairs(PAIR) do add(HeistStory.PERSON[who], port.from[who], HeistStory.PICTURES[who].number) end
  events.coordEvents = events.coordEvents or {}
  for _, spot in ipairs(port.spots) do
    events.coordEvents[#events.coordEvents + 1] = { x = spot.x, y = spot.y, elevation = 0, var = HeistStory.STATE,
      value = HeistStory.READY, scriptKey = "heist:" .. port.id .. ":seen" }
  end
end

-- After those of RocketScenes; `maps`: the game's.
function HeistScenes:addAll(maps)
  local bundle, touched = self.engine.Space.ensureBundle(nil), {}
  self:addTrainers()
  self.shared = {
    fight = self:special(function(over, ctx) self:fight(over, ctx) end),
    pairAway = self:special(function(over) self:blast(PAIR, HeistStory.PERSON, over) end),
    trioAway = self:special(function(over) self:blast(TRIO, RocketTrio.PERSON, over) end),
  }
  for name, words in pairs(HeistStory.texts) do
    if type(words) == "string" then bundle.text["heist:" .. name] = self.trio:text(words) end
  end
  for _, port in ipairs(HeistStory.ports) do
    port.entrance = "balloon"
    for name, rows in pairs(self:scripts(port, self:addSpecials(port))) do rawset(bundle.scripts, name, rows) end
    self:addPeople(port, bundle.events[port.map])
    touched[port.map] = maps[port.map]
  end
  self.engine.Space.attachEventsToMaps(touched, bundle)
end

function HeistScenes:isOver() return (self.engine.Space.store.vars[HeistStory.STATE] or 0) == HeistStory.OVER end

-- Before each map: whether they wait.  `rematch`: src/RocketRematch.lua.
function HeistScenes:refresh(store)
  if (store.vars[HeistStory.STATE] or 0) == HeistStory.OVER then return end
  store.vars[HeistStory.STATE] = self.isReady() and HeistStory.READY or 0
end

function HeistScenes:install(rematch)
  local objects = self.engine.Objects
  local load = objects.loadMap
  function objects.loadMap(game, mapId, ...)
    local store = self.engine.Space.store
    if store and objects._mapId ~= mapId then
      self:refresh(store)
      rematch:refresh(store)
    end
    return load(game, mapId, ...)
  end
  self.tumble:install()
end

return HeistScenes
