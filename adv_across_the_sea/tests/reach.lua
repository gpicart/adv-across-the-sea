-- For the suites of Johto's maps: where one gets from a cell, walking, crossing
-- the water, going up what falls and jumping the ledges only downhill.
local Reach = {}

local FREE = {}
for letter in (",.gfcOo=~WyuUn"):gmatch(".") do FREE[letter] = true end
local DOWN, LEFT, RIGHT = { 0, 1 }, { -1, 0 }, { 1, 0 }
local JUMPS = { v = DOWN, V = DOWN, K = DOWN, ["<"] = LEFT, ["{"] = LEFT, [">"] = RIGHT, ["}"] = RIGHT }
local WAYS = { { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } }

local function letters(map)
  local rows = {}
  for row in map.grid:gmatch("%S+") do rows[#rows + 1] = row end
  return function(x, y) return x >= 0 and (rows[y + 1] or ""):sub(x + 1, x + 1) or "" end
end

-- The high floors of a cave are only got to by their stairs.
local HEIGHTS = { u = 1, U = 2 }
function Reach.apart(from, to)
  return from ~= "n" and to ~= "n" and (HEIGHTS[from] or 0) ~= (HEIGHTS[to] or 0)
end

-- The cell where a step ends, or nothing.
local function step(at, x, y, way)
  local from = at(x, y)
  x, y = x + way[1], y + way[2]
  if FREE[at(x, y)] then
    if not Reach.apart(from, at(x, y)) then return x, y end
    return
  end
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

local function standsBefore(door) return door[1], door[2] + (door[3] == "opening" and 1 or 0) end

-- By map, the cells that are reached from one of `map` going through every way
-- between `maps`, by their ids.
function Reach.explore(maps, map, x, y, seen)
  local own = seen[map.id] or {}
  seen[map.id] = own
  if own[x .. "," .. y] then return seen end
  for cell in pairs(Reach.reached(map, x, y)) do own[cell] = true end
  for _, door in ipairs(map.doors) do
    local to = maps[door.to]
    if to and Reach.near(own, door[1], door[2]) then
      local ax, ay = standsBefore(to.doors[door.at])
      Reach.explore(maps, to, ax, ay, seen)
    end
  end
  return seen
end

local function checkMap(t, map, own)
  t.check(next(own), map.id .. " is reached")
  for _, list in ipairs({ map.people, map.doors, map.buried or {} }) do
    for _, row in ipairs(list) do
      local x, y = row[1], row[2]
      if not tonumber(x) then x, y = row[2], row[3] end
      t.check(Reach.near(own, x, y), ("%s: %s at %s,%s"):format(map.id, tostring(row.name or row[3]), x, y))
    end
  end
end

-- From a cell one gets to all that `maps` hold, and each way between them
-- leads to one that comes back.
function Reach.everything(t, maps, map, x, y)
  local seen = Reach.explore(maps, map, x, y, {})
  for id, one in pairs(maps) do
    checkMap(t, one, seen[id] or {})
    for i, door in ipairs(one.doors) do
      local back = maps[door.to] and maps[door.to].doors[door.at]
      t.check(not maps[door.to] or back and back.to == id and back.at == i, ("%s: way %d and back"):format(id, i))
    end
  end
  return seen
end

return Reach
