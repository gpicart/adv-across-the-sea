-- The ladders that go up in Johto's caves are taken at their foot, so that one
-- gets on them from below and from each side with floor.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Reach = dofile("adv_across_the_sea/tests/reach.lua")
local Ladders = dofile("adv_across_the_sea/tests/ladders.lua")
local RoomBlocks = Kit.module("RoomBlocks")

local function sidesOf(walk, x, y)
  local count = 0
  for _, from in pairs(Ladders.SIDES) do
    if walk(x + from[1], y + from[2], { -from[1], -from[2] }) then count = count + 1 end
  end
  return count
end

local found = 0
for _, place in ipairs(Kit.module("Johto").places) do
  Ladders.each(place, function(x, y, door)
    local name = ("%s: the ladder at %d,%d"):format(place.id, x, y)
    found = found + 1
    t.check(door, name .. " is taken at its foot")
    t.check(sidesOf(Reach.floorOf(place, RoomBlocks), x, y) > 0, name .. " is got to")
  end)
end
t.check(found > 30, "all of them are looked at")

t.finish()
