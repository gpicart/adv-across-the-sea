-- VICTORY ROAD: its ladders join three floors, and whoever comes in below gets
-- to every item and out at the top; and back.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Reach = dofile("adv_across_the_sea/tests/reach.lua")
local road = Kit.module("PlaceVictoryRoad")

-- What is reached from a door, through the ladders too.
local function through(first)
  local all, queue, seen = {}, { first }, { [first] = true }
  for _, number in ipairs(queue) do
    local door = road.doors[number]
    for cell in pairs(Reach.reached(road, door[1], door[2])) do all[cell] = true end
    for i, other in ipairs(road.doors) do
      if other.to == road.id and Reach.near(all, other[1], other[2]) and not seen[other.at] then
        seen[i], seen[other.at] = true, true
        queue[#queue + 1] = other.at
      end
    end
  end
  return all
end

local IN, OUT = 1, #road.doors
local up, down = through(IN), through(OUT)
for i, door in ipairs(road.doors) do
  t.check(Reach.near(up, door[1], door[2]), "door " .. i .. " from below")
end
for _, who in ipairs(road.people) do t.check(Reach.near(up, who[2], who[3]), who.name .. " from below") end
for _, thing in ipairs(road.buried) do t.check(Reach.near(up, thing[1], thing[2]), "what is buried, from below") end
t.check(Reach.near(down, road.doors[IN][1], road.doors[IN][2]), "and back down to the gate")

t.finish()
