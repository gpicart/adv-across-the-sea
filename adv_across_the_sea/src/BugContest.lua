-- The BUG-CATCHING CONTEST of the National Park: one POKéMON, 20 balls and 20
-- minutes.  What is caught there does not join the player until the end, when
-- it is judged (src/ContestScore.lua).  What is said is in
-- src/ContestSteps.lua, which asks for the specials below.
--
-- The player's own balls wait in the mod's part of the save, and come back
-- however the contest ends, also when the player leaves by other means.
local folder = (...):gsub("[^.]+$", "")
local ContestScore = require(folder .. "ContestScore")
local OwnCalendar = require(folder .. "OwnCalendar")

local BugContest = {}
BugContest.__index = BugContest

BugContest.PARK = "JO_NATIONAL_PARK_CONTEST"
local GATES = { JO_NATIONAL_PARK_GATE = true, JO_ROUTE_36_GATE = true }
local KEY = "bug_contest"
local BALL, BALLS, MINUTES = 5, 20, 20 -- the Safari Zone's, under another name
local BALL_NAME, POCKET = "PARK BALL", "POKE_BALLS"
local BALL_WORDS = "A special BALL that\nis used only in the\nBUG CONTEST."
local PARTY = 6
BugContest.DAYS = { [3] = true, [5] = true, [7] = true } -- Tuesday, Thursday and Saturday
local RUNNING, OVER = 1, 2 -- the variable CONTEST, which the gates look at
local ARGUMENT = 0x8004
local OPEN, DONE_TODAY = 1, 2
local ALONE, WITH_OTHERS, CANNOT_FIGHT, NO_ROOM = 1, 2, 3, 4
local IN_PARTY, IN_BOX = 1, 2

-- `save`: the mod's own values, with get and set.
function BugContest.new(region, engine, save)
  return setmetatable({ region = region, engine = engine, save = save }, BugContest)
end

function BugContest:state() return self.save:get(KEY) end

function BugContest:var(name, value)
  local flags, store, id = self.engine.Flags, self.engine.Space.store, self.region.vars + self.region.story.vars[name]
  if value then return flags.setVar(store, nil, id, value) end
  return flags.getVar(store, nil, id)
end

local function seconds(session)
  local time = session.playTime or session.playtime or {}
  return ((time.hours or 0) * 60 + (time.minutes or 0)) * 60 + (time.seconds or 0)
end

function BugContest:secondsLeft()
  return self:state().ends - seconds(self.engine.Runtime.getSession())
end

-- Takes the player's own balls away; what is given back.
local function takeBalls(engine, bag)
  local own = {}
  for i, slot in ipairs(bag.pockets[POCKET] or {}) do own[i] = { id = slot.id, qty = slot.qty } end
  for _, slot in ipairs(own) do engine.Bag.remove(bag, slot.id, slot.qty) end
  return own
end

-- Only some of the contestants come each day.
function BugContest:showRivals(rivals)
  local story, flags, here = self.region.story, self.engine.Flags, {}
  for _, index in ipairs(rivals) do here[index] = true end
  for index, row in ipairs(ContestScore.RIVALS) do
    flags.setFlag(self.engine.Space.store, nil, self.region.flags + story.flags["CONTEST_" .. row[1]],
      not here[index])
  end
end

function BugContest:start()
  local session, engine = self.engine.Runtime.getSession(), self.engine
  local rivals = ContestScore.draw(math.random)
  self.save:set(KEY, { balls = takeBalls(engine, session.bag), entrant = session.party[1].personality,
    ends = seconds(session) + MINUTES * 60, rivals = rivals })
  self.lost, self.pending = nil, nil
  engine.Bag.add(session.bag, BALL, BALLS)
  self:showRivals(rivals)
  self:var("CONTEST", RUNNING)
  self:var("CONTEST_DAY", OwnCalendar.today(OwnCalendar.now))
end

-- The end, however it came.
function BugContest:close()
  local state, bag = self:state(), self.engine.Runtime.getSession().bag
  takeBalls(self.engine, bag)
  for _, slot in ipairs(state.balls) do self.engine.Bag.add(bag, slot.id, slot.qty) end
  self.save:set(KEY, nil)
  self:var("CONTEST", 0)
end

-- Where the POKéMON that takes part is now.
function BugContest:entrant()
  local wanted = self:state().entrant
  for i, mon in ipairs(self.engine.Runtime.getSession().party) do
    if mon.personality == wanted then return i end
  end
  return 1
end

function BugContest:keep(mon)
  local state = self:state()
  state.kept = mon
  self.save:set(KEY, state)
end

-- What is said once the player can hear it, or nil.
function BugContest:news()
  if self.pending then return "caught" end
  if self.lost then return "fainted" end
  if self:secondsLeft() <= 0 then return "late" end
  if self.engine.Bag.get(self.engine.Runtime.getSession().bag, BALL) == 0 then return "empty" end
end

function BugContest:poll()
  local engine, state = self.engine, self:state()
  if not state or engine.Field.locked or engine.Battle.isActive() or engine.Warp.isBusy()
    or engine.Space.vm and engine.Space.vm:isRunning() then return end
  local map = engine.Map.current
  if GATES[map] then return end
  if map ~= BugContest.PARK then return self:close() end
  local news = self:var("CONTEST") == RUNNING and self:news()
  if news then engine.Space.startScript(self.region.id .. ":" .. map .. ":" .. news) end
end

-- A battle of the contest: one POKéMON, and losing it is not the end of the
-- world.
function BugContest:wrapBattles()
  local bridge = self.engine.BattleBridge
  local startWild = bridge.startWild
  function bridge.startWild(mod, game, encounter, opts)
    if not self:state() then return startWild(mod, game, encounter, opts) end
    opts = opts or {}
    local done = opts.done
    opts.noWhiteout, opts.playerPartyIndices = true, { self:entrant() }
    function opts.done(result, ...)
      if result == "lose" or result == "whiteout" or result == "blackout" then self.lost = true end
      if done then return done(result, ...) end
    end
    return startWild(mod, game, encounter, opts)
  end
end

-- What is caught goes to nobody's party yet.
function BugContest:wrapCatching()
  local catching = self.engine.Catching
  local storeCaught = catching.storeCaught
  function catching.storeCaught(session, ...)
    if not self:state() then return storeCaught(session, ...) end
    local result = storeCaught(setmetatable({ party = {} }, { __index = session }), ...)
    self.pending = result.success and result.mon or nil
    return result
  end
end

function BugContest:install()
  local field, items = self.engine.Field, self.engine.ItemsData
  local poll, displayName, description = field.pollSafariBalls, items.displayName, items.description
  local function isPark(id) return self:state() and items.toNumericId(id) == BALL end
  function field.pollSafariBalls(...)
    self:poll()
    return poll(...)
  end
  function items.displayName(id)
    return isPark(id) and BALL_NAME or displayName(id)
  end
  function items.description(id) return isPark(id) and BALL_WORDS or description(id) end
  self:wrapBattles()
  self:wrapCatching()
end

-- Whether the player has already taken part today.
function BugContest:isOver() return self:var("CONTEST_DAY") == OwnCalendar.today(OwnCalendar.now) end

-- What the scripts ask for (src/OwnScripts.lua, `call`): each gives a number,
-- and may write the texts that {STR_VAR_1} and the others stand for.
local SPECIALS = {}

function SPECIALS:contestOpen()
  if not BugContest.DAYS[os.date("*t", OwnCalendar.now()).wday] then return 0 end
  return self:isOver() and DONE_TODAY or OPEN
end

function SPECIALS:contestReady(words)
  local session, engine = self.engine.Runtime.getSession(), self.engine
  local first = session.party[1]
  if first.isEgg or first.egg or (first.hp or 0) <= 0 then return CANNOT_FIGHT end
  words[1] = engine.Pokemon.displayName(first)
  if #session.party >= PARTY and not engine.Storage.findOpenSlot(engine.Storage.ensure(session)) then return NO_ROOM end
  return #session.party == 1 and ALONE or WITH_OTHERS
end

function SPECIALS:contestStart() self:start() end

function SPECIALS:contestLeft(words)
  words[1] = tostring(math.max(1, math.ceil(self:secondsLeft() / 60)))
end

function SPECIALS:contestOver() self:var("CONTEST", OVER) end

function BugContest:described(mon) return ("%s, Lv. %d"):format(self.engine.Pokemon.name(mon.species), mon.level) end

function BugContest:speciesNamed(name)
  return self.engine.Constants.of(self.engine.GameVersion.get()).species.byName["SPECIES_" .. name]
end

-- 1 when there was another before.
function SPECIALS:contestCaught(words)
  local kept = self:state().kept
  self.offered, self.pending = self.pending, nil
  words[1] = self:described(self.offered)
  if not kept then self:keep(self.offered) return 0 end
  words[2] = self:described(kept)
  return 1
end

function SPECIALS:contestKeep() self:keep(self.offered) end

-- From here on it is over, and everybody has a place.
function SPECIALS:contestJudge()
  local state, engine = self:state(), self.engine
  local mon, session = state.kept, engine.Runtime.getSession()
  local own = mon and { name = session.name or session.playerName or "RED", player = true, species = mon.species,
    points = ContestScore.of(mon) } or nil
  self.order, self.bug = ContestScore.order(state.rivals, own, math.random), mon
  self:close()
end

function SPECIALS:contestPlace(words, place)
  local row, pokemon = self.order[place], self.engine.Pokemon
  local species = tonumber(row.species) or self:speciesNamed(row.species)
  words[1], words[2], words[3] = row.name, pokemon.name(species), tostring(row.points)
end

-- The player's place, 0 without a POKéMON.
function SPECIALS:contestPrize()
  for place, row in ipairs(self.order) do
    if row.player then return place end
  end
  return 0
end

-- What was caught joins the player: 0 when there is nothing.
function SPECIALS:contestBug(words)
  local mon, session = self.bug, self.engine.Runtime.getSession()
  self.bug = nil
  if not mon then return 0 end
  words[1] = self.engine.Pokemon.displayName(mon)
  if #session.party < PARTY then
    session.party[#session.party + 1] = mon
    return IN_PARTY
  end
  self.engine.Storage.depositCaught(session, mon)
  return IN_BOX
end

BugContest.NAMES = { "contestOpen", "contestReady", "contestStart", "contestLeft", "contestOver", "contestCaught",
  "contestKeep", "contestJudge", "contestPlace", "contestPrize", "contestBug" }

function BugContest:handlers()
  local out, flags, space = {}, self.engine.Flags, self.engine.Space
  for _, name in ipairs(BugContest.NAMES) do
    out[name] = function(ctx)
      local answer = SPECIALS[name](self, ctx.stringVars, flags.getVar(space.store, ctx, ARGUMENT))
      flags.setVar(space.store, ctx, OwnCalendar.RESULT, answer or 0)
      return false
    end
  end
  return out
end

return BugContest
