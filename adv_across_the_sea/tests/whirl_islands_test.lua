-- Route 41 and the WHIRL ISLANDS: nobody gets past the currents while the
-- whirlpools turn, and from the sea one gets to LUGIA and to all the rest.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Reach = dofile("adv_across_the_sea/tests/reach.lua")

local sea = Kit.module("PlaceRoute41")
local maps = { [sea.id] = sea }
for _, map in ipairs(Kit.module("PlaceWhirlIslands")) do maps[map.id] = map end
local NORTH = { 30, 0 } -- from Route 40

-- The sea as it is while its whirlpools turn: a rock in the place of each.
local function rough()
  local rows = {}
  for row in sea.grid:gmatch("%S+") do rows[#rows + 1] = row end
  for _, who in ipairs(sea.people) do
    if who[1] == "whirlpool" then
      local row = rows[who[3] + 1]
      rows[who[3] + 1] = row:sub(1, who[2]) .. "r" .. row:sub(who[2] + 2)
    end
  end
  return { id = sea.id, grid = table.concat(rows, "\n") }
end

local before = Reach.reached(rough(), NORTH[1], NORTH[2])
for i, door in ipairs(sea.doors) do
  t.check(not Reach.near(before, door[1], door[2]), "the whirlpool closes island " .. i)
end
t.check(before["0,27"] ~= nil, "Cianwood City is reached without going past them")
for _, who in ipairs(sea.people) do
  t.check(Reach.near(before, who[2], who[3]) or not who.trainer, "Route 41: " .. who.name)
end

Reach.everything(t, maps, sea, NORTH[1], NORTH[2])

t.finish()
