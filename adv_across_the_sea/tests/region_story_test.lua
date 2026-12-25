-- Kanto's flags and variables among Emerald's, on the engine's own store.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local kanto, numbers = Kit.kanto(), Kit.numbers()
local RegionStory = Kit.module("RegionStory")
local Flags = require("src.core.game3.scripting.flags")
local EmeraldFlags = numbers.to.flags.byName

local loaded
local space = { TEMP_FIELD_EVENT_FLAGS = { 0x807 }, tempFieldEventFlags = function() return { 1 } end }
local objects = { loadMap = function(_, _, store) loaded = Flags.getVar(store, nil, 0x4055) end }
local counters = { FRLG_VARS = { massageSteps = 0x4025 } }
function counters.var(_, name) return name == "repelSteps" and 0x4021 or nil end
RegionStory.install(kanto, numbers, { Flags = Flags, Space = space, Objects = objects, Semantics = counters },
  function(id) return id == "FR_A" end)

local store = Flags.newStore()
local kantos = { pc = { listKey = "kanto:g3:1" }, specialVars = {} }
local shared = { pc = { listKey = "std:kanto:4" }, specialVars = {} }
local hoenns = { pc = { listKey = "g3:1" }, specialVars = {} }

Flags.setFlag(store, kantos, 0x820, true)
t.check(store.flags[0x2820] and not store.flags[0x820], "a badge of Kanto")
t.check(Flags.getFlag(store, shared, 0x820), "seen by its shared scripts")
t.check(not Flags.getFlag(store, hoenns, 0x820) and not Flags.getFlag(store, nil, 0x820), "and by nobody else")
t.check(Flags.getFlag(store, nil, 0x2820), "except by its number")
Flags.setFlag(store, kantos, "FLAG_BADGE02_GET", true)
t.check(store.flags[0x2821], "a flag by its name")
Flags.setVar(store, kantos, 0x4055, 6)
t.check(store.vars[0x24055] == 6 and store.vars[0x4055] == nil, "a variable")
Flags.setVar(store, kantos, 0x800D, 1)
t.equal(kantos.specialVars[0x800D], 1, "a script's own variable")
Flags.setFlag(store, kantos, 0x829, true)
t.check(store.flags[EmeraldFlags.FLAG_SYS_POKEDEX_GET] and Flags.getFlag(store, kantos, 0x829), "one Pokedex for both")
t.check(Flags.getFlag(store, kantos, numbers:flag(0x829)), "also by its moved number, as steps name it")

t.equal(Flags.trainerFlagId(8414), 0x2000 + 0x500 + 414, "a trainer of Kanto")
t.equal(Flags.trainerFlagId(414), 0x500 + 414, "a trainer of Hoenn")

objects.loadMap(nil, "FR_A", store)
t.equal(loaded, 6, "the engine's own help for a map of Kanto reads Kanto's")
objects.loadMap(nil, "EM_A", store)
t.equal(loaded, 0, "and on a map of Hoenn, Hoenn's")
t.check(not pcall(RegionStory.within, error, "x") and Flags.getVar(store, nil, 0x4055) == 0, "put back after an error")
t.equal(table.concat(space.tempFieldEventFlags(), " "), "1 " .. 0x2807, "what is forgotten on leaving a map")

t.check(counters.var(nil, "massageSteps") == 0x24025 and counters.var(nil, "repelSteps") == 0x4021,
  "steps until Daisy's next massage")

-- A new story starts once.
local new = Flags.newStore()
RegionStory.seed(kanto, numbers, Flags, new)
t.check(new.flags[0x2000 + Flags.NEW_GAME_HIDE_FLAGS[1]], "who is not there yet is hidden")
new.flags[0x2000 + Flags.NEW_GAME_HIDE_FLAGS[1]] = nil
RegionStory.seed(kanto, numbers, Flags, new)
t.check(not new.flags[0x2000 + Flags.NEW_GAME_HIDE_FLAGS[1]], "and only the first time")
t.finish()
