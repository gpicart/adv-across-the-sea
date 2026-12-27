-- The DAY-CAREs without the game, on the engine's own rules: whose POKéMON are
-- where, how they grow, the EGGs, the numbers, and a save from before.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
Kit.constants() -- the engine's folder
local DayCares, PhoneWords = Kit.module("DayCares"), Kit.module("PhoneWords")

local session, bucket, flags, here, events, eggs, phone
local score = 70
local tasks, talking = {}, false
local space = { getStore = function() end, vm = { isRunning = function() return talking end } }

-- A frame of whatever waits.
local function frame()
  local left = {}
  for _, run in ipairs(tasks) do if not run() then left[#left + 1] = run end end
  tasks = left
end

-- What the engine does, as src/core/game3/daycare.lua has it.
local function newDayCare()
  local own = {}
  function own.sessionOf(given) return given or session end
  function own.saveKey() return "emerald_daycare" end
  function own.stateOf(given)
    given.modData.emerald_daycare = given.modData.emerald_daycare or {}
    local root = given.modData.emerald_daycare
    root.daycare = root.daycare or { steps = { 0, 0 }, stepCounter = 0 }
    return root.daycare
  end
  function own.route5Of()
    session.route5 = session.route5 or { steps = 0 }
    return session.route5
  end
  function own.mon(state, place) return state[place] end
  function own.isEggPending(state) return state.eggPending == true end
  function own.nickname(mon) return mon.name end
  function own.levelsGained(_, steps) return math.floor(steps / 10) end
  function own.step(given)
    local state = own.stateOf(given)
    for place = 1, 2 do if state[place] then state.steps[place] = state.steps[place] + 1 end end
    return 2, "hatches"
  end
  return own
end

local function newGame(modData)
  session, bucket, flags, here, events = { modData = modData or {} }, {}, {}, "kanto", {}
  eggs, phone, tasks = false, true, {}
  local engine = {
    DayCare = newDayCare(), DayCareNatives = {},
    Breeding = { compatibility = function() return score end,
      tryProduceEgg = function(_, state, count)
        if eggs and count == 2 then state.eggPending, state.offspringPersonality = true, 7 end
      end },
    Runtime = { getSession = function() return session end },
    Flags = { setFlag = function(_, _, id, on) flags[id] = on end }, Space = space,
    Task = { spawn = function(run) tasks[#tasks + 1] = run end },
    StepEvents = { queueEvent = function(event) events[#events + 1] = event end },
    Field = { lock = function() end, unlock = function() end }, Audio = { playFanfare = function() end },
    Message = { show = function(_, opts) opts.done() end },
  }
  local cares = DayCares.new(engine, {
    host = "hoenn", here = function() return here end, regions = { "kanto", "hoenn", "johto" },
    eggFlags = { kanto = "K", hoenn = "H", johto = "K" }, hasPhone = function() return phone end,
    save = { get = function(_, key) return bucket[key] end, set = function(_, key, value) bucket[key] = value end },
  })
  cares:install()
  return cares, engine
end

-- Each region has its own.
local cares, engine = newGame()
local PIKACHU, DITTO, EEVEE = { name = "PIKACHU" }, { name = "DITTO" }, { name = "EEVEE" }
engine.DayCareNatives.stateOf()[1] = PIKACHU
engine.DayCare.stateOf(session)[2] = DITTO
here = "hoenn"
t.equal(engine.DayCareNatives.stateOf()[1], nil, "who is left in Kanto is not in Hoenn")
engine.DayCare.stateOf(session)[1] = EEVEE
here = "kanto"
t.equal(engine.DayCare.stateOf(session)[1], PIKACHU, "and is still there")
t.equal(engine.DayCareNatives.stateOf(), engine.DayCare.stateOf(session), "the scripts see the same")

-- They grow wherever the player is.
for _ = 1, 10 do
  local count, hatches = engine.DayCare.step(session)
  t.check(count == 2 and hatches == "hatches", "the engine's own answer goes on")
end
t.equal(cares:state("kanto").steps[1] .. " " .. cares:state("hoenn").steps[1], "10 10", "one step each, both")
t.equal(cares:state("hoenn").steps[2], 0, "an empty place does not grow")
here, eggs = "hoenn", true
engine.DayCare.step(session)
t.check(cares:state("kanto").eggPending and not cares:state("hoenn").eggPending, "an EGG in Kanto, from Hoenn")
here = "johto"
engine.DayCare.step(session)
t.check(not flags.K, "Johto's man, who has Kanto's flag, has none")
here = "hoenn"
engine.DayCare.step(session)
t.check(flags.K == true and flags.H == false, "with the flag of its region only")

-- The numbers.
local function person(id, place, single) return { id = id, place = place, single = single } end
local four, five = person("kanto.dayCare", "FOUR ISLAND"), person("kanto.dayCareRoute5", "ROUTE 5", true)
cares, engine = newGame()
t.equal(cares:says("kanto", four), nil, "nobody has given a number")
phone = false
engine.DayCareNatives.stateOf()
frame()
t.equal(#events, 0, "nor do they without a PHONE")
phone = true
talking = true
engine.DayCareNatives.stateOf()
engine.DayCareNatives.stateOf()
frame()
t.equal(#events, 0, "not in the middle of what they say")
talking = false
frame()
t.equal(#events, 1, "they do when they are talked to, once")
events[1].run(function() end)
engine.DayCareNatives.stateOf()
frame()
t.equal(#events, 1, "and never again")
t.equal(cares:says("kanto", four).words, PhoneWords.dayCare.empty, "nobody is there")
t.equal(cares:says("kanto", five), nil, "ROUTE 5's is another")
engine.DayCareNatives.route5Of()
frame()
cares:restart()
engine.DayCareNatives.route5Of()
frame()
t.equal(#events, 3, "a save that is opened again has not heard it")
events[3].run(function() end)
t.equal(cares:says("kanto", five).words, PhoneWords.dayCare.empty, "with nobody either")

-- What they say.
local state = engine.DayCare.stateOf(session)
state[1], state.steps[1] = PIKACHU, 25
local words = cares:says("kanto", four).words
t.check(words:find("PIKACHU is doing fine!\nIt has grown by 2 levels.", 1, true), words)
t.check(not words:find("get along", 1, true), "one alone")
state[2], state.steps[2] = DITTO, 12
words = cares:says("kanto", four).words
t.check(words:find("DITTO is doing fine!\nIt has grown by 1 level.", 1, true), words)
t.check(words:find("very well!", 1, true), "two of them")
score = 0
t.check(cares:says("kanto", four).words:find("play with others", 1, true), "who are not alike")
session.route5.mon, session.route5.steps = EEVEE, 3
t.check(cares:says("kanto", five).words:find("EEVEE is doing fine!\nIt hasn't grown", 1, true), "ROUTE 5's")
state.eggPending, state.offspringPersonality = true, 9
local news = cares:says("kanto", four)
t.check(news.key == "egg9" and news.words:find("FOUR ISLAND", 1, true), "an EGG is news")

-- A save from before.
local old = { [1] = PIKACHU, [2] = DITTO, steps = { 40, 30 }, stepCounter = 5, mail = { "letter" } }
cares, engine = newGame({ emerald_daycare = { daycare = old } })
engine.DayCare.step(session)
t.equal(old.steps[1], 41, "they go on growing before anybody asks")
engine.DayCareNatives.stateOf()
local moved = cares:state("kanto")
t.check(moved[1] == PIKACHU and moved[2] == DITTO and moved.steps[1] == 41 and moved.mail[1] == "letter",
  "they are where the player first asks")
t.check(cares:state("hoenn")[1] == nil and cares:state("hoenn").steps[1] == 0, "and nowhere else")
here = "hoenn"
engine.DayCareNatives.stateOf()
t.equal(cares:state("kanto")[1], PIKACHU, "and stay there")

t.finish()
