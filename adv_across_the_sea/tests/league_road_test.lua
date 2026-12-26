-- From New Bark Town's sea to the gate of the LEAGUE: Routes 27 and 26 and the
-- TOHJO FALLS, with nobody and nothing out of reach.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Reach = dofile("adv_across_the_sea/tests/reach.lua")
local reached = Reach.reached

local town = Kit.module("PlaceNewBark")[1] or Kit.module("PlaceNewBark")
local shore, road, falls = Kit.module("PlaceRoute27"), Kit.module("PlaceRoute26"), Kit.module("PlaceTohjoFalls")

-- Whether one of these rows is reached at the column.
local function edge(seen, x, first, last)
  for y = first, last do
    if seen[x .. "," .. y] then return true end
  end
  return false
end

t.check(edge(reached(town, 33, 16), 39, 14, 19), "New Bark Town's sea goes on to the east")

-- The road goes under the mountain: its two halves meet only in the falls.
local west, east = reached(shore, 0, 8), reached(shore, 79, 12)
t.check(west["26,6"], "Route 27: from the sea to the first way in")
t.check(east["36,6"], "and from Route 26 to the second")
Reach.all(t, falls, 13, 15, "the west")
Reach.all(t, falls, 25, 15, "the east")
-- What is south of the bridge is reached by the water on the right of Route 26's.
local south = reached(shore, 79, 14)
for _, who in ipairs(shore.people) do
  local x, y = who[2], who[3]
  t.check(Reach.near(west, x, y) or Reach.near(east, x, y) or Reach.near(south, x, y),
    "Route 27: " .. (who.name or who[1]))
end

local up = Reach.all(t, road, 0, 101, "Route 27")
t.check(up["7,6"], "Route 26: up to the gate")
t.check(edge(up, 0, 102, 103), "and by the water to the south of Route 27")
local down = reached(road, 7, 6)
t.check(edge(down, 0, 100, 101), "and from the gate back down")

t.finish()
