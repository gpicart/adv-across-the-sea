-- When the mapmaker calls for his weather and who comes in for it, on a
-- stand-in for the engine's battle: a move's number is what it takes away.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local _, emerald = Kit.constants()
local RAIN = emerald.moves.byName.MOVE_RAIN_DANCE
local field = {}
local engine = {
  GameVersion = { get = function() return "emerald" end }, Constants = { of = function() return emerald end },
  Damage = { calc = function(_, _, move) return move == RAIN and 0 or move end },
  Battle = { _adapter = { abilityOf = function(_, who) return who.ability end } },
  BattleRules = { weather = { kind = function(weather) return weather end } },
  BattleEngine = {
    speedOf = function(who) return who.mon.speed end, mostSuitableMon = function() return "engine's" end,
  },
  BattleState = {
    battler = function(_, id) return field[id] end, OPPOSITE = function() return 0 end,
    makeBattler = function(mon) return { mon = mon, ability = mon.ability } end,
  },
}
local hooked, layer
local weather = Kit.module("MapmakerWeather").new(engine, function(trainer) return trainer == 1 end)
weather:install({
  content = { ai_classes = { register = function(_, _, record) layer = record end } },
  hooks = { wrap = function(_, _, wrapper) hooked = wrapper end },
})

local function mon(hp, speed, ...) return { hp = hp, speed = speed, moves = { ... } } end
-- The mapmaker's caller is on the bench; the player hits for `hit`.
local function battle(hit, speed)
  local other, caller = mon(40, 10, 5), mon(40, 10, 5, RAIN)
  field = { [0] = { mon = mon(100, speed, hit) }, [1] = { mon = other, partyIndex = 1 } }
  return { trainerId = 1, foeParty = { other, caller } }
end
local function comes(state)
  local action = hooked(function() return "engine's" end, state)
  return type(action) == "table" and action.kind == "switch" and action.index == 2
end

t.check(comes(battle(30, 5)), "comes in when it takes one hit and is faster")
t.check(not comes(battle(30, 20)), "not when the second would come before its call")
t.check(comes(battle(19, 20)), "but when it takes the two")
t.check(not comes(battle(40, 5)), "nor to faint at once")
local state = battle(10, 5)
state.weather = "RAIN"
t.check(not comes(state), "nor while it rains")
state.weather = "SUN"
t.check(comes(state), "but when the player changes the weather")
state = battle(10, 5)
state.trainerId = 2
t.check(not comes(state), "nor for another trainer")
state = battle(10, 5)
field[0].mon.hp = 5
t.check(not comes(state), "nor when the one that is out can win")
state = battle(10, 5)
field[0].ability = "SHADOW_TAG"
t.check(not comes(state), "nor when it can not leave")
state = battle(10, 5)
state.foeParty[2].pp = { 10, 0 }
t.check(not comes(state), "nor without power points")
state.foeParty[2].pp, state.foeParty[2].hp = nil, 0
t.check(not comes(state), "nor fainted")

local suitable = engine.BattleEngine.mostSuitableMon
t.equal(suitable(battle(39, 20)), 2, "after another one faints it takes only one hit")
t.equal(suitable(battle(40, 20)), "engine's", "and else who the engine says")
state = battle(39, 20)
state.monToSwitchInto = { 1 }
t.equal(suitable(state), "engine's", "also when that is decided already")

local function scoreOf(hit, speed, sky, move)
  battle(hit, speed)
  local view = { battle = { weather = sky }, user = { mon = mon(40, 10) }, target = field[0] }
  return layer.score(view, { num = move or RAIN }, 100)
end
t.equal(scoreOf(10, 20), 103, "calls before the rest")
t.equal(scoreOf(10, 20, "RAIN"), 0, "not while it rains")
t.equal(scoreOf(40, 20), 0, "nor when it faints before")
t.equal(scoreOf(40, 5), 103, "but for the others when it is faster")
t.equal(scoreOf(10, 20, nil, 5), 100, "and the rest as the AI says")
-- One that brings it as it comes in does not have to be faster.
state = battle(30, 20)
state.foeParty[2].moves = { 5 }
state.foeParty[2].ability = "SAND_STREAM"
t.check(comes(state), "the one with SAND STREAM comes in")
state.weather = "SAND"
t.check(not comes(state), "but not while there is sand")

t.finish()
