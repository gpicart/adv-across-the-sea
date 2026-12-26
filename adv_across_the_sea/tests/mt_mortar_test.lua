-- MT. MORTAR: from Route 42 one gets to all that is on its four floors, the
-- highest one only going up its waterfall.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Reach = dofile("adv_across_the_sea/tests/reach.lua")

local road = Kit.module("PlaceRoute42")
local maps = { [road.id] = road }
for _, map in ipairs(Kit.module("PlaceMtMortar")) do maps[map.id] = map end
local WEST = { 9, 13 } -- from Ecruteak City's gate

local seen = Reach.everything(t, maps, road, WEST[1], WEST[2])
t.check(seen.JO_MT_MORTAR_2F["9,30"], "and to the water of the second floor")

local hall = maps.JO_MT_MORTAR_1F
local dry = { grid = hall.grid:gsub("W", "#") }
t.check(not Reach.reached(dry, 17, 32)["17,6"], "nobody gets to the second floor without going up the fall")
t.check(Reach.reached(hall, 17, 32)["17,6"], "but by it, yes")

t.finish()
