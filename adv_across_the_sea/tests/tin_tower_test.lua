-- The TIN TOWER: from its door one gets to HO-OH and to all the rest, though
-- nobody hops back over a gap.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Reach = dofile("adv_across_the_sea/tests/reach.lua")
local plans, TOP = Kit.module("TinPlans"), 2
local places = Kit.module("PlaceTinTower")
local WALKED = { U = ".", D = ".", ["@"] = ".", p = ".", o = "#", X = "#", ["="] = "#", ["|"] = "#", S = "#" }

local maps = {}
for i, place in ipairs(places) do
  local rows = plans[i]
  local grid = rows and (("#"):rep(#rows[1]) .. "\n"):rep(TOP) .. table.concat(rows, "\n"):gsub("[^\n]", WALKED)
  maps[place.id] = { id = place.id, grid = grid, people = place.people, doors = place.doors, buried = place.buried }
  if rows then
    for _, row in ipairs(rows) do t.equal(#row, place.room.width, place.id .. ": as wide as its room") end
  end
end

-- Stepping on a way leads to its other end: `seen` keeps each map's cells.
local function explore(id, x, y, seen)
  local map, own = maps[id], seen[id] or {}
  seen[id] = own
  if own[x .. "," .. y] or not map.grid then
    own[x .. "," .. y] = true
    return seen
  end
  for cell in pairs(Reach.reached(map, x, y)) do own[cell] = true end
  for _, door in ipairs(map.doors) do
    if maps[door.to] and own[door[1] .. "," .. door[2]] then
      local to = maps[door.to].doors[door.at]
      explore(door.to, to[1], to[2], seen)
    end
  end
  return seen
end

local seen = explore("JO_TIN_TOWER_1F", 7, 17, {})
for id, map in pairs(maps) do
  local own = seen[id] or {}
  t.check(next(own), id .. " is reached")
  if map.grid then
    for _, who in ipairs(map.people) do
      t.check(Reach.near(own, who[2], who[3]), id .. ": " .. (who.name or who.hidden))
    end
    for _, door in ipairs(map.doors) do t.check(own[door[1] .. "," .. door[2]], id .. ": the way to " .. door.to) end
    for _, thing in ipairs(map.buried or {}) do t.check(Reach.near(own, thing[1], thing[2]), id .. ": " .. thing[3]) end
  end
  for i, door in ipairs(map.doors) do
    local back = maps[door.to] and maps[door.to].doors[door.at]
    t.check(not maps[door.to] or back.to == id and back.at == i, ("%s: way %d and back"):format(id, i))
  end
end

-- Back down: from the roof to the street.
t.check(explore("JO_TIN_TOWER_9F", 5, 11, {}).JO_TIN_TOWER_1F, "and one can walk back down")

t.finish()
