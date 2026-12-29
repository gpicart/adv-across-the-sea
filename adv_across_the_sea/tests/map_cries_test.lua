-- The POKéMON of Kanto and Hoenn that said something without their cry.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local MapCries = Kit.module("MapCries")
local species = Kit.constants().species.byName

local MAP = "EM_MT_CHIMNEY"
local theirs = { { op = "loadword" }, { op = "callstd" }, { op = "end" } }
local objects = {}
for i = 1, 24 do objects[i] = { localId = i, scriptKey = i % 2 == 0 and "bufoh" or "bushaa", scriptPtr = i } end
local bundle = { scripts = { bufoh = theirs, bushaa = theirs }, events = { [MAP] = { objects = objects } } }
local attached
local space = { ensureBundle = function() return bundle end, attachEventsToMaps = function(maps) attached = maps end }
MapCries.install(space, species, { [MAP] = "the map" })

for _, number in ipairs(MapCries.SILENT[MAP].POOCHYENA) do
  local script = bundle.scripts[objects[number].scriptKey]
  t.equal(script[1].op .. " " .. script[1][1], "playmoncry " .. species.SPECIES_POOCHYENA, number .. " cries")
  t.equal(script[2].target, number % 2 == 0 and "bufoh" or "bushaa", "and then says its own")
end
t.equal(objects[1].scriptKey .. " " .. objects[1].scriptPtr, "bushaa 1", "the people of the map stay as they were")
t.equal(#theirs, 3, "and so do the game's scripts")
t.equal(attached[MAP], "the map", "seen on the map")

local first = objects[11].scriptKey
MapCries.install(space, species, {})
t.equal(objects[11].scriptKey, first, "a second time changes nothing")
t.equal(bundle.scripts[first][2].target, "bushaa", "nor goes round and round")
for map, rows in pairs(MapCries.SILENT) do
  for name in pairs(rows) do t.check(species["SPECIES_" .. name], map .. ": " .. name) end
end

-- Who did nothing at all.
local GARDEN = "EM_ROUTE117"
local pikachu = { localId = 7 }
bundle.events = { [GARDEN] = { objects = { pikachu } } }
MapCries.install(space, species, {})
local ops = {}
for i, row in ipairs(bundle.scripts[pikachu.scriptKey]) do ops[i] = row.op end
t.equal(table.concat(ops, " "),
  "lock faceplayer playmoncry waitmoncry release end", "only cries, looking at the player")
t.finish()
