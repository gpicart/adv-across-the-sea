-- Routes 45 and 46 and the DARK CAVE: whoever walks, jumps the ledges only
-- downhill, breaks the stones and crosses the water gets to everything.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Reach = dofile("adv_across_the_sea/tests/reach.lua")
local reached = Reach.reached
local function all(...) return Reach.all(t, ...) end

local road, foot, cave = Kit.module("PlaceRoute45"), Kit.module("PlaceRoute46"), Kit.module("PlaceDarkCave")
local down = all(road, 10, 1, "BLACKTHORN CITY")
local west = false
for y = 72, 89 do west = west or down["0," .. y] end
t.check(west, "and down to Route 46")
t.check(not reached(road, 4, 70)["10,1"], "nobody climbs back up to BLACKTHORN CITY")
all(foot, 19, 6, "Route 45")
t.check(not reached(foot, 7, 32)["14,6"], "nor from Route 29 to the cave")
all(cave[1], 3, 14, "Route 31")
all(cave[1], 35, 32, "Route 46")
all(cave[2], 23, 4, "Route 45")
t.check(not reached(cave[2], 3, 24)["23,4"], "the ledges lead only from Route 45 to Route 31, not back")

t.finish()
