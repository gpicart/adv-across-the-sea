-- The trainers who fight together without the game: the list, the way to the
-- player's side, and who comes along when, on stand-ins for the engine.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local PairWalk, TrainerPairs = Kit.module("PairWalk"), Kit.module("TrainerPairs")
local firered = Kit.constants()

-- The list.
local seen = {}
for index, pair in ipairs(Kit.module("KantoPairs")) do
  t.check(type(pair.map) == "string" and #pair == 2, index .. " is two on a map")
  for _, id in ipairs(pair) do
    t.check(firered:name("trainers", id), id .. " is a trainer")
    t.check(not seen[id], id .. " is in one pair")
    seen[id] = true
  end
end
local story = {}
for _, fight in ipairs(Kit.module("JohtoStory").fights) do story[fight.id] = fight end
for index, pair in ipairs(Kit.module("JohtoPairs")) do
  t.check(type(pair.map) == "string" and #pair == 2, "Johto's " .. index .. " is two on a map")
  for _, id in ipairs(pair) do
    t.check(story[id] and #story[id].party <= 3, id .. " brings all their POKéMON")
    t.check(not story[id].few and not seen[id], id .. " is in one pair, and no TWIN")
    seen[id] = true
  end
end

-- The way.  A map of letters: # is a wall.
local function walk(rows, start, player, taken)
  local steps = PairWalk.find(start, player, taken, function(x, y)
    return rows[y] and rows[y]:sub(x, x) == "."
  end)
  if not steps then return nil end
  local names = {}
  for i, step in ipairs(steps) do names[i] = step.dir end
  return table.concat(names, " ")
end
local function at(x, y) return { x = x, y = y } end
t.equal(walk({ "....." }, at(1, 1), at(4, 1), at(5, 1)), "right right", "straight to the player")
t.equal(walk({ "....." }, at(3, 1), at(4, 1), at(5, 1)), "", "already there")
t.equal(walk({ "...", "...", "..." }, at(1, 2), at(3, 2), at(2, 2)), "down right right",
  "not where the first one stands")
t.equal(walk({ ".#.", ".#.", "..." }, at(1, 1), at(3, 1), at(3, 2)), nil, "no room beside the player")
t.equal(walk({ ".#..", ".#..", "...." }, at(1, 1), at(4, 1), at(4, 2)), "down down right right up up",
  "around a wall")
t.equal(walk({ ("."):rep(30) }, at(1, 1), at(20, 1), at(21, 1)), nil, "too far")

-- Two on a road, the player between them.
local ONE, OTHER, ALONE = 8001, 8002, 8003
local flags, calls, hook, usable = {}, {}, nil, 2
local function person(localId, id, x, y)
  return { localId = localId, id = id, cellX = x, cellY = y, visible = true, facing = "right" }
end
local people = { person(1, ONE, 1, 1), person(2, OTHER, 1, 3), person(3, ALONE, 9, 9) }
local player = { cellX = 4, cellY = 1 }
local function note(...) calls[#calls + 1] = table.concat({ ... }, " ") end
local sight = {
  getTrainerId = function(who) return who.id end,
  isDefeated = function(who) return flags[who.id] == true end,
  engage = function(_, who, dist) note("alone", who.id, dist) end,
  revealThen = function(_, _, go) go() end,
}
local bridge = { start = function(_, _, _, opts) opts.done(opts.result) return true end }
local sheets = { startExclamation = function(who, done) note("!", who.id) done() end }
function sight.engagePair(_, a, b)
  for _, one in ipairs({ a, b }) do
    sheets.startExclamation(one.eo, function() sight.revealThen(one.eo, one.facing, function() end) end)
  end
  note("both", a.eo.id, a.dist, b.eo.id)
end
local engine = {
  TrainerSight = sight, BattleBridge = bridge, FieldSheets = sheets, Player = player,
  Objects = { _order = { 1, 2, 3 }, find = function(id) return people[id] end, facePlayer = function() end,
    startTrack = function(id, steps, done) note("walks", id, #steps) done() end },
  Space = { getStore = function() end, vm = { ctx = {} } }, Runtime = { getSession = function() return {} end },
  Party = { PLAYER_HAS_TWO_USABLE_MONS = 2, monsStateToDoubles = function() return usable end },
  Collision = { isWater = function() return false end,
    canEnter = function(_, x, y) return x >= 1 and y >= 1 and x <= 9 and y <= 5 end },
  Flags = { setVar = function(_, _, _, id) note("last", id) end }, Ctx = {},
  Rematch = { onTrainerBattleWon = function(_, id) note("won", id) end },
}
local hooks = { wrap = function(_, _, act) hook = act end }
local together = TrainerPairs.new(engine)
together:add({ { 1, 2 } }, function(id) return id + 8000 end)
together:install(hooks)

local function happened(act)
  calls = {}
  act()
  return table.concat(calls, ", ")
end
local function see(who, dist) return function() sight.engage({}, who, dist, "right") end end
local function talk(who) return function() hook(function() note("talks", who.id) end, {}, who) end end

t.equal(happened(see(people[1], 3)), "! 8001, ! 8002, walks 2 4, both 8001 3 8002", "seen by one, the other comes")
t.equal(happened(see(people[3], 2)), "alone 8003 2", "somebody of no pair")
player.cellX = 2
t.equal(happened(talk(people[1])), "! 8002, walks 2 2, both 8001 1 8002",
  "talking to one, who is not surprised")
player.cellX = 4
usable = 1
t.equal(happened(see(people[1], 3)), "alone 8001 3", "with one POKéMON")
t.equal(happened(talk(people[1])), "talks 8001", "and talking")
usable = 2
flags[OTHER] = true
t.equal(happened(see(people[1], 3)), "alone 8001 3", "the other has lost")
t.equal(happened(talk(people[2])), "talks 8002", "who has lost only talks")
flags[OTHER] = nil
people[2].hidden = true
t.equal(happened(see(people[1], 3)), "alone 8001 3", "the other is not there")
people[2].hidden = nil
people[2].cellX, people[2].cellY = 9, 30
t.equal(happened(see(people[1], 3)), "alone 8001 3", "the other cannot come")

-- Their numbers, after winning.
local function battle(other, result)
  return function()
    bridge.start({}, {}, {}, { trainerId = ONE, trainerIdB = other, result = result, done = note })
  end
end
t.equal(happened(battle(OTHER, "win")), "win, last 1, won 8001, last 2, won 8002", "both give their numbers")
t.equal(happened(battle(OTHER, "lose")), "lose", "not after losing")
t.equal(happened(battle(ALONE, "win")), "win", "nor two of no pair")
t.equal(happened(battle(nil, "win")), "win", "nor one alone")

-- One scene for both, out of the two the game has.
people[1].scriptKey, people[2].scriptKey = "talk1", "talk2"
people[1].cellX, people[1].cellY, people[2].cellX, people[2].cellY = 3, 1, 1, 1
player.cellX, player.cellY = 5, 5
local scripts = { talk1 = { { op = "trainerbattle", trainer = ONE, eventScript = "end1" } },
  talk2 = { { op = "lock" }, { op = "trainerbattle", trainer = OTHER, eventScript = "end2" } },
  end1 = { { op = "a1" }, { op = "a2" }, { op = "a3" } }, end2 = { { op = "b1" }, { op = "b2" } } }
engine.Space.ensureBundle = function() return { scripts = scripts } end
engine.Collision._mapDef = { warps = { { x = 3, y = 3 } } }
engine.Space.startScript = function(key, who)
  local said = {}
  for i, row in ipairs(scripts[key]) do
    said[i] = row.op .. (row.movement and #row.movement or "") .. (row.localId or row[1] or "")
  end
  note(who, table.concat(said, " "))
end
local started = engine.Space.startScript
local function endWith(ending)
  together:add({ { 1, 2, ending = ending } }, function(id) return id + 8000 end)
  return happened(function()
    bridge.start({}, {}, {}, { trainerId = ONE, trainerIdB = OTHER, result = "win",
      done = function() engine.Space.startScript("end1", 1) end })
  end)
end
local NUMBERS = ", last 1, won 8001, last 2, won 8002"
t.equal(endWith({ { 1, 2, 3 }, { 2, 1, 1 } }), "1 a2 a3 b1" .. NUMBERS, "pieces of both")
t.equal(endWith({ "leave" }), "1 applymovement31 applymovement62 waitmovement1 removeobject1 waitmovement2 "
  .. "removeobject2 release end" .. NUMBERS, "both leave, the nearer one first")
t.equal(endWith(nil), "1 a1 a2 a3" .. NUMBERS, "the first one's alone")
t.check(engine.Space.startScript == started, "and scripts start as before")

t.finish()
