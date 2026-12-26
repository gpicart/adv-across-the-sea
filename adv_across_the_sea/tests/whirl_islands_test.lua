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

local function standsBefore(door) return door[1], door[2] + (door[3] == "opening" and 1 or 0) end

-- By map, the cells that are reached going through every way between them.
local function explore(map, x, y, seen)
  local own = seen[map.id] or {}
  seen[map.id] = own
  if own[x .. "," .. y] then return seen end
  for cell in pairs(Reach.reached(map, x, y)) do own[cell] = true end
  for _, door in ipairs(map.doors) do
    local to = maps[door.to]
    if to and Reach.near(own, door[1], door[2]) then
      local ax, ay = standsBefore(to.doors[door.at])
      explore(to, ax, ay, seen)
    end
  end
  return seen
end

local before = Reach.reached(rough(), NORTH[1], NORTH[2])
for i, door in ipairs(sea.doors) do
  t.check(not Reach.near(before, door[1], door[2]), "the whirlpool closes island " .. i)
end
t.check(before["0,27"] ~= nil, "Cianwood City is reached without going past them")
for _, who in ipairs(sea.people) do
  t.check(Reach.near(before, who[2], who[3]) or not who.trainer, "Route 41: " .. who.name)
end

local seen = explore(sea, NORTH[1], NORTH[2], {})
for id, map in pairs(maps) do
  local own = seen[id] or {}
  t.check(next(own), id .. " is reached")
  for _, list in ipairs({ map.people, map.doors, map.buried or {} }) do
    for _, row in ipairs(list) do
      t.check(Reach.near(own, row[1] and tonumber(row[1]) or row[2], tonumber(row[1]) and row[2] or row[3]),
        ("%s: %s,%s"):format(id, tostring(row[1]), tostring(row[2])))
    end
  end
end

-- Each way leads to one that comes back.
for id, map in pairs(maps) do
  for i, door in ipairs(map.doors) do
    local back = maps[door.to] and maps[door.to].doors[door.at]
    t.check(back and back.to == id and back.at == i, ("%s: way %d and back"):format(id, i))
  end
end

t.finish()
