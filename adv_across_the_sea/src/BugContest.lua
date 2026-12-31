-- The BUG-CATCHING CONTEST of the National Park: one POKéMON, 20 balls and 20
-- minutes.  What is caught there does not join the player until the end, when
-- it is judged (src/ContestScore.lua).  What is said is in
-- src/ContestSteps.lua, which asks for the specials below.
--
-- The player's own balls wait in the mod's part of the save, and come back
-- however the contest ends, also when the player leaves by other means.  So do
-- the POKéMON who do not take part (src/ContestTeam.lua).
local folder = (...):gsub("[^.]+$", "")
local ContestLineUp = require(folder .. "ContestLineUp")
local ContestScore = require(folder .. "ContestScore")
local ContestTeam = require(folder .. "ContestTeam")
local OwnCalendar = require(folder .. "OwnCalendar")

local BugContest = {}
BugContest.__index = BugContest

BugContest.PARK = "JO_NATIONAL_PARK_CONTEST"
local OFFICERS = 2 -- of the judges' gate, in its list before the contestants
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
local FIELD_POISON = 202 -- the special of Emerald's that tells who fainted on the way
local NOBODY_LEFT = 1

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

function BugContest:minutesLeft() return math.max(1, math.ceil(self:secondsLeft() / 60)) end

-- What the tag in the park shows (src/ContestTag.lua), or nil when the contest
-- does not run there.
function BugContest:seen()
  local state = self:state()
  if not state or self.engine.Map.current ~= BugContest.PARK or self:var("CONTEST") ~= RUNNING then return nil end
  return { mon = state.kept, minutes = self:minutesLeft(),
    balls = self.engine.Bag.get(self.engine.Runtime.getSession().bag, BALL) }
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
  self:setAside()
  engine.Bag.add(session.bag, BALL, BALLS)
  self:showRivals(rivals)
  self:var("CONTEST", RUNNING)
  self:var("CONTEST_DAY", OwnCalendar.today(OwnCalendar.now))
end

-- The others wait with the officer.  A contest of an earlier version of the mod
-- may be going on with all of them.
function BugContest:setAside()
  local state = self:state()
  state.others = ContestTeam.setAside(self.engine.Runtime.getSession().party, self:entrant())
  self.save:set(KEY, state)
end

function BugContest:toBox(mon) return self.engine.Storage.depositCaught(self.engine.Runtime.getSession(), mon) end

-- A POKéMON joins the player, in the party or in a BOX.
function BugContest:hand(mon)
  local party = self.engine.Runtime.getSession().party
  if #party >= PARTY and self:toBox(mon) then return IN_BOX end
  party[#party + 1] = mon
  return IN_PARTY
end

-- The end, however it came.
function BugContest:close()
  local state, bag = self:state(), self.engine.Runtime.getSession().bag
  takeBalls(self.engine, bag)
  for _, slot in ipairs(state.balls) do self.engine.Bag.add(bag, slot.id, slot.qty) end
  if state.others then
    ContestTeam.giveBack(self.engine.Runtime.getSession().party, state.others, function(mon) return self:toBox(mon) end)
  end
  self.save:set(KEY, nil)
  self:var("CONTEST", 0)
end

-- The player went away without the judges: there is no prize, but what was
-- caught is theirs.
function BugContest:abandon()
  local kept = self:state().kept
  self:close()
  if kept then self:hand(kept) end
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
  if map ~= BugContest.PARK then return self:abandon() end
  if not state.others then self:setAside() end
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

-- The one who takes part may faint of its poison between battles.  With the
-- others away that would be losing, and waking up in a CENTER: here it is the
-- end of the contest, as in a battle.
function BugContest:wrapPoison()
  local natives, flags, space = self.engine.Natives, self.engine.Flags, self.engine.Space
  natives.ensureBound()
  local key = "special:" .. FIELD_POISON
  local tell = natives.ALLOW[key]
  natives.ALLOW[key] = function(ctx, ...)
    local waits, value = tell(ctx, ...)
    if not self:state() then return waits, value end
    local isTold = ctx.nativePoll
    function ctx.nativePoll(...)
      if not isTold(...) then return false end
      if flags.getVar(space.store, ctx, OwnCalendar.RESULT) == NOBODY_LEFT then
        flags.setVar(space.store, ctx, OwnCalendar.RESULT, 0)
        self.engine.Party.healAll(self.engine.Runtime.getSession().party)
        self.lost = true
      end
      return true
    end
    return true
  end
end

-- Nobody leaves by FLY or TELEPORT: the park says that they can't be used here.
function BugContest:wrapFlying()
  local moves = self.engine.FieldMoves
  local isAway = { [moves.normalizeMoveId("FLY")] = true, [moves.normalizeMoveId("TELEPORT")] = true }
  local fromMenu = moves.fromMenu
  function moves.fromMenu(move, ...)
    if self:state() and isAway[moves.normalizeMoveId(move)] then
      return { ok = false, text = moves.TEXT.CANT_USE_HERE }
    end
    return fromMenu(move, ...)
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
  self:wrapPoison()
  self:wrapFlying()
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
  words[1] = tostring(self:minutesLeft())
end

-- On the way into the judges' gate, before its people are put.
function SPECIALS:contestLineUp()
  local story, engine = self.region.story, self.engine
  local function show(name)
    local flag = self.region.flags + story.flags[name]
    engine.Flags.setFlag(engine.Space.store, nil, flag, false)
    engine.Objects.syncFlagVisibility(flag, false, true)
  end
  ContestLineUp.gather(self:state().rivals, OFFICERS, show, engine.Objects.setObjectXY)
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

-- From here on it is over, and everybody has a place.  1 when others of the
-- player's were waiting.
function SPECIALS:contestJudge()
  local state, engine = self:state(), self.engine
  local mon, session = state.kept, engine.Runtime.getSession()
  local own = mon and { name = session.name or session.playerName or "RED", player = true, species = mon.species,
    points = ContestScore.of(mon) } or nil
  self.order, self.bug = ContestScore.order(state.rivals, own, math.random), mon
  self:close()
  return state.others and #state.others.mons > 0 and 1 or 0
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
  local mon = self.bug
  self.bug = nil
  if not mon then return 0 end
  words[1] = self.engine.Pokemon.displayName(mon)
  return self:hand(mon)
end

BugContest.NAMES = { "contestOpen", "contestReady", "contestStart", "contestLeft", "contestLineUp", "contestOver",
  "contestCaught", "contestKeep", "contestJudge", "contestPlace", "contestPrize", "contestBug" }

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
