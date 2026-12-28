-- The clerk of LILYCOVE's DEPT. STORE who sells only stones.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local StoneClerk = Kit.module("StoneClerk")

local theirs = { { op = "lock" }, { op = "pokemart", items = "vitamins", [1] = "vitamins" }, { op = "end" } }
local clerk = { localId = 4, index = 4, x = 8, y = 2, graphicsId = 24, scriptKey = "clerk", scriptPtr = 1 }
local bundle = { scripts = { clerk = theirs }, events = { [StoneClerk.MAP] = { objects = { clerk } } } }
local attached
local engine = {
  Marts = { ensure = function() end, _byKey = {} },
  Space = { ensureBundle = function() return bundle end, attachEventsToMaps = function(maps) attached = maps end },
}
StoneClerk.install(engine, { [StoneClerk.MAP] = "the map" })

local people = bundle.events[StoneClerk.MAP].objects
local new, script = people[2], bundle.scripts[StoneClerk.KEY]
t.equal(#people .. " " .. new.x .. "," .. new.y .. " " .. new.graphicsId, "2 9,2 24", "one more, beside the other")
t.check(new.localId ~= clerk.localId and clerk.x == 8 and clerk.scriptKey == "clerk", "who stays as they were")
t.equal(script[2].items .. " " .. #script, StoneClerk.KEY .. " 3", "says the same, and opens another list")
t.equal(theirs[2].items, "vitamins", "and the other's is the game's")
t.equal(#engine.Marts._byKey[new.scriptKey].items, 6, "the six stones")
t.equal(attached[StoneClerk.MAP], "the map", "seen on the map")

local STONES = { "FIRE", "WATER", "THUNDER", "LEAF", "SUN", "MOON" }
local byName = Kit.constants().items.byName
for i, id in ipairs(StoneClerk.ITEMS) do
  t.equal(byName["ITEM_" .. STONES[i] .. "_STONE"], id, "its number: " .. STONES[i])
end

bundle.events = {}
StoneClerk.install(engine, {})
t.finish()
