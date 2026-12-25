-- LEVELS BY BADGES on teams and wild Pokemon as the engine hands them.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local WEEDLE, BEEDRILL = 1, 3
local NAMES, STEPS = { "WEEDLE", "KAKUNA", "BEEDRILL" }, { { 4, 7, 2 }, { 4, 10, 3 } }
local POWER = { [10] = 40, [20] = 80, [30] = 0, [40] = 1 }
local Pokemon = {
  evolutions = function(species) return { STEPS[species] } end,
  keyName = function(species) return NAMES[species] end,
  battleMove = function(move) return { power = POWER[move] } end,
  learnset = function()
    return { { level = 9, move = 10 }, { level = 20, move = 30 }, { level = 24, move = 20 } }
  end,
}
package.loaded["src.core.game3.pokemon"] = Pokemon

local function region(id, first, last)
  local own = { id = id, count = 0 }
  function own.badges() return own.count end
  function own.league() return false end
  function own.ownTrainer(trainer) return trainer >= first and trainer <= last and trainer or nil end
  return own
end
local hoenn, kanto = region("hoenn", 1, 999), region("kanto", 8001, 8999)
local regions, mods, started = { hoenn, kanto }, {}, nil
local rom = { { species = WEEDLE, level = 9, moves = { 10, 40 } }, { species = BEEDRILL, level = 9 } }
local engine = {
  Pokemon = Pokemon,
  Trainers = { foeFromId = function(id)
    local team = {}
    for i, mon in ipairs(rom) do team[i] = { species = mon.species, level = mon.level, moves = mon.moves } end
    return { trainerId = id, trainerClass = 1, species = team[1].species, level = team[1].level, party = team }
  end },
  BattleBridge = { startWild = function(_, _, wild) started = wild return "started" end },
}
local value = "badges"
local options = { install = function() end, get = function() return value end }
local levels = Kit.module("RegionLevels").new(engine, { list = function() return regions end },
  function(id) return mods[id] end)
levels:install(options)

local function team(id) return engine.Trainers.foeFromId(id) end
local function wild(row, battle)
  t.equal(engine.BattleBridge.startWild(nil, nil, row, battle), "started", "the battle starts")
  return started.level
end

t.equal(team(5).level, 9, "nobody is stronger without badges from elsewhere")
kanto.count = 3
local foe = team(5)
t.equal(foe.party[1].level, 25, "one of Hoenn's with three of Kanto's badges")
t.equal(foe.party[1].species .. " " .. foe.species .. " " .. foe.level, "3 3 25", "it evolved, and leads the team")
t.equal(table.concat(foe.party[1].moves, " "), "10 40 20 30", "and learned what it met on the way")
t.equal(table.concat(rom[1].moves, " "), "10 40", "the ROM's list is left as it is")
t.equal(foe.party[2].moves, nil, "one with no moves of its own gets them in the battle")
t.equal(team(8005).level, 9, "Kanto's own badges change nothing in Kanto")
t.equal(team(15001).level, 9, "nor is a trainer of nobody's region touched")

t.equal(wild({ species = WEEDLE, level = 5, moves = { 10 }, hp = 9 }), 22, "a wild one of Hoenn")
t.check(started.species == WEEDLE and not started.moves and not started.hp, "goes up without evolving")
t.equal(wild({ species = WEEDLE, level = 5, roamer = true }), 5, "a roaming one keeps its level")
t.equal(wild({ species = WEEDLE, level = 5 }, { pyramid = true }), 5, "and the Battle Pyramid's")
regions = { kanto, hoenn }
t.equal(wild({ species = WEEDLE, level = 5 }), 5, "nor in Kanto")
t.check(not levels:isRaised(), "Kanto is not stronger")
regions = { hoenn, kanto }
t.check(levels:isRaised(), "Hoenn is")

value = "original"
t.check(team(5).level == 9 and wild({ level = 5 }) == 5 and not levels:isRaised(), "ORIGINAL leaves everything")
value, mods.adv_scaling = "badges", {}
t.check(team(5).level == 9 and wild({ level = 5 }) == 5 and not levels:isRaised(), "so does Advance Scaling")

-- The moves: two at most, never over one it has just learned.
local Learned = Kit.module("LearnedMoves")
local moves = { 1, 2, 3, 4 }
local rows = { { level = 5, move = 7 }, { level = 6, move = 8 }, { level = 7, move = 9 } }
Learned.learn(moves, rows, function(move) return ({ 40, 20, 0, 1, [7] = 90, [8] = 90, [9] = 90 })[move] end, 4, 7)
t.equal(table.concat(moves, " "), "8 9 3 4", "the newest two, over its weakest attacks")

t.finish()
