-- Routes 45 and 46 and the DARK CAVE: whoever walks, jumps the ledges only
-- downhill, breaks the stones and crosses the water gets to everything.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()

local FREE = { [","] = true, ["."] = true, g = true, f = true, c = true, O = true, o = true }
local JUMPS = { v = { 0, 1 }, V = { 0, 1 }, K = { 0, 1 }, ["<"] = { -1, 0 }, ["{"] = { -1, 0 }, [">"] = { 1, 0 } }
local WAYS = { { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } }

local function letters(map)
  local rows = {}
  for row in map.grid:gmatch("%S+") do rows[#rows + 1] = row end
  return function(x, y) return x >= 0 and (rows[y + 1] or ""):sub(x + 1, x + 1) or "" end
end

-- The cell where a step ends, or nothing.
local function step(at, x, y, way)
  x, y = x + way[1], y + way[2]
  if FREE[at(x, y)] then return x, y end
  local jump = JUMPS[at(x, y)]
  if jump and jump[1] == way[1] and jump[2] == way[2] and FREE[at(x + way[1], y + way[2])] then
    return x + way[1], y + way[2]
  end
end

local function reached(map, x, y)
  local at, seen, queue = letters(map), { [x .. "," .. y] = true }, { { x, y } }
  for _, cell in ipairs(queue) do
    for _, way in ipairs(WAYS) do
      local nx, ny = step(at, cell[1], cell[2], way)
      if nx and not seen[nx .. "," .. ny] then
        seen[nx .. "," .. ny] = true
        queue[#queue + 1] = { nx, ny }
      end
    end
  end
  return seen
end

local function near(seen, x, y)
  for _, way in ipairs(WAYS) do
    if seen[(x + way[1]) .. "," .. (y + way[2])] then return true end
  end
  return seen[x .. "," .. y] or false
end

local function all(map, x, y, from)
  local seen = reached(map, x, y)
  for _, who in ipairs(map.people) do
    t.check(near(seen, who[2], who[3]), map.id .. ": " .. (who.name or who[1]) .. " from " .. from)
  end
  for _, door in ipairs(map.doors) do
    t.check(near(seen, door[1], door[2]), map.id .. ": the way to " .. door.to .. " from " .. from)
  end
  for _, thing in ipairs(map.buried or {}) do
    t.check(near(seen, thing[1], thing[2]), map.id .. ": what is buried, from " .. from)
  end
  return seen
end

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
