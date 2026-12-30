-- RETRY BOSSES (src/RetryBosses.lua) against small stand-ins for the engine:
-- when it asks, what YES goes back to and what NO leaves as it was.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local RetryBosses = Kit.module("RetryBosses")

local LEADER = { trainerClassName = "LEADER", trainerName = "ROXANNE" }
local isOn, isRunning, asked, question, said, went = true, false, nil, nil, {}, nil
local session = { money = 100, playTime = { hours = 3 } }
local vm = { isRunning = function() return isRunning end }
local engine
engine = {
  Runtime = {}, Player = { prevCellX = 4, prevCellY = 5 },
  SaveData = { encode = function(save) return save end, decode = function(save) return save end },
  Vm = { start = function() isRunning = true return true end },
  Space = { vm = vm, runOnFrame = function() end },
  Battle = { reset = function() end, update = function() end, _st = LEADER },
  BattleBridge = { reset = function() end, start = function() return "started" end },
  BattleUi = { push = function(text) said[#said + 1] = text end, pump = function() return true end,
    choiceActive = function() return false end, askYesNo = function(text, answer) question, asked = text, answer end },
  Fade = { MODE = { TO_BLACK = 1 }, begin = function(_, _, done) done() end },
}
function engine.Space.startScript(script) return engine.Vm.start(vm, script) end
local events = { { x = 5, y = 5, scriptKey = "step" } }
local game = { phase = "field", session = session, data = { maps = { TOWN = { coordEvents = events } } },
  _tearDownField = function() end, _handleBootAction = function() end }
engine.Runtime._game = game
local gameCopy = {
  take = function() return { map = "TOWN", x = 5, y = 5, money = session.money, storage = "boxes", options = "o" } end,
  withoutOptions = Kit.module("GameCopy").withoutOptions,
  from = function(_, save) went = save end,
}
local tick
RetryBosses.new(engine, gameCopy, function() return isOn end):install({
  wrap = function(_, _, run) tick = function() run(function() end, game) end end })

-- Talks, fights and loses; returns whether it asks.
local function lose(foe, opts, script)
  isRunning, asked, said, went = false, nil, {}, nil
  engine.Space.startScript(script or "talk")
  session.money = 40
  t.equal(engine.BattleBridge.start(nil, game, foe, opts), "started", "the battle starts")
  engine.Battle._phase, engine.Battle._pendingEnd = "ending", "lose"
  engine.BattleUi.push("whited out")
  engine.Battle.update(0, game)
  session.money = 100
  return asked ~= nil
end

t.check(lose(LEADER, {}), "it asks after a LEADER")
t.equal(#said, 0, "before the battle says who lost")
asked(true)
tick()
t.check(went and went.money == 100 and went.storage == "boxes", "YES goes back to before the script")
t.equal(went.playTime, session.playTime, "but the time played goes on")
t.equal(went.x, 5, "where the player was")

t.check(lose(LEADER, {}), "again")
asked(false)
t.equal(said[1], "whited out", "NO goes on with what the battle says")
t.equal(engine.Battle._phase, "ending", "and with its end")
tick()
t.equal(went, nil, "and goes back nowhere")

t.check(lose(LEADER, {}, "step"), "a scene that starts with a step")
asked(true)
tick()
t.equal(went.x, 4, "goes back to the cell before it")

t.check(not lose({ trainerClassName = "YOUNGSTER", trainerName = "CALVIN" }, {}), "not after anybody else")
t.equal(said[1], "whited out", "whose battle ends at once")
t.check(lose({ trainerClassName = "POKéMON TRAINER", trainerName = "WALLY" }, {}), "WALLY is one")
t.check(question:find("^ROXANNE won"), "it says who won")
engine.Battle._st = { trainerName = "JESSIE", trainerB = { name = "JAMES" } }
t.check(lose({ trainerClassName = "TEAM ROCKET", trainerName = "JESSIE" }, { twoOpponents = true }), "JESSIE and JAMES")
t.check(question:find("^JESSIE and JAMES won"), "both of them")
engine.Battle._st = LEADER
t.check(not lose({ trainerClassName = "TEAM ROCKET", trainerName = "GRUNT" }, {}), "but not a GRUNT")
t.check(not lose({ trainerClassName = "BUG CATCHER", trainerName = "JAMES" }, {}), "nor another JAMES")
t.check(not lose(LEADER, { noWhiteout = true }), "not where losing costs nothing")
t.check(not lose(LEADER, { earlyRival = true, rivalFlags = 1 }), "nor in OAK's lab")
isOn = false
t.check(not lose(LEADER, {}), "OFF")

t.finish()
