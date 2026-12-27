-- The POKéMON of each of Johto's maps (src/OwnWilds.lua reads them): those of
-- its grass or of its caves by the part of the day, of its water, of the rods
-- and of the rocks that ROCK SMASH breaks.
local folder = (...):gsub("[^.]+$", "")

local CAVE_RATE = 7
local CRAB, SHELL = { "KRABBY", 15 }, { "SHUCKLE", 15 }
local ROCKS = { CRAB, CRAB, SHELL, SHELL, SHELL } -- 60, 30, 5, 4 and 1 times in a hundred
local WITH_ROCKS = { "JO_CIANWOOD_CITY", "JO_ROUTE_40", "JO_DARK_CAVE_WEST" }

local wilds = {}
local function of(map)
  wilds[map] = wilds[map] or {}
  return wilds[map]
end

-- `inside`: they come out on any cell, but few times.
local function onLand(lists, inside)
  for map, hours in pairs(lists) do
    local wild = of(map)
    wild.morning, wild.day, wild.night = hours[1], hours[2] or hours[1], hours[3] or hours[1]
    wild.inside, wild.rate = inside, hours.rate or inside and CAVE_RATE
  end
end

onLand(require(folder .. "JohtoGrass"))
onLand(require(folder .. "JohtoCaves"), true)
for map, lists in pairs(require(folder .. "JohtoWaters")) do
  local wild, rods = of(map), lists[2]
  wild.water, wild.fishing = lists[1], { day = rods[1], night = rods[2] or rods[1] }
end
for _, map in ipairs(WITH_ROCKS) do of(map).rocks = ROCKS end

return wilds
