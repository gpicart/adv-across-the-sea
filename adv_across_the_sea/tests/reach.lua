-- For the suites of Johto's maps: where one gets from a cell, walking, crossing
-- the water, going up what falls and jumping the ledges only downhill.
local Reach = {}

local FREE = {}
for letter in (",.gfcOo=~Wy"):gmatch(".") do FREE[letter] = true end
local DOWN, LEFT, RIGHT = { 0, 1 }, { -1, 0 }, { 1, 0 }
local JUMPS = { v = DOWN, V = DOWN, K = DOWN, ["<"] = LEFT, ["{"] = LEFT, [">"] = RIGHT, ["}"] = RIGHT }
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

function Reach.reached(map, x, y)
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

function Reach.near(seen, x, y)
  for _, way in ipairs(WAYS) do
    if seen[(x + way[1]) .. "," .. (y + way[2])] then return true end
  end
  return seen[x .. "," .. y] or false
end

function Reach.all(t, map, x, y, from)
  local seen = Reach.reached(map, x, y)
  for _, who in ipairs(map.people) do
    t.check(Reach.near(seen, who[2], who[3]), map.id .. ": " .. (who.name or who[1]) .. " from " .. from)
  end
  for _, door in ipairs(map.doors) do
    t.check(Reach.near(seen, door[1], door[2]), map.id .. ": the way to " .. door.to .. " from " .. from)
  end
  for _, thing in ipairs(map.buried or {}) do
    t.check(Reach.near(seen, thing[1], thing[2]), map.id .. ": what is buried, from " .. from)
  end
  return seen
end

return Reach
