-- For the suites of Johto's maps: where one gets from a cell, walking, crossing
-- the water, going up what falls and jumping the ledges only downhill.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local MapThings = Kit.module("MapThings")
local Reach = {}

local FREE = {}
for letter in (",.gfcOo=~WyuUn_sSyldm"):gmatch(".") do FREE[letter] = true end
local DOWN, LEFT, RIGHT = { 0, 1 }, { -1, 0 }, { 1, 0 }
local JUMPS = { v = DOWN, V = DOWN, K = DOWN, ["<"] = LEFT, ["{"] = LEFT, [">"] = RIGHT, ["}"] = RIGHT }
local WAYS = { { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } }

-- The cells where a thing of the map stands, but for its steps and the doors.
local function covered(map)
  local out = {}
  for _, row in ipairs(map.things or {}) do
    local thing = MapThings[row[1]]
    for up = 0, thing.flat and -1 or thing.cells[2] - 1 + (thing.behind or 0) do
      local line = up >= thing.cells[2] and thing.blocks[#thing.blocks - up] or {}
      for column = 1, thing.cells[1] do
        if line[column] ~= false then out[row[2] + column - 1 .. "," .. row[3] - up] = true end
      end
    end
    for _, step in ipairs(thing.steps or {}) do out[row[2] + step[1] .. "," .. row[3] - step[2]] = nil end
  end
  for _, door in ipairs(map.doors or {}) do out[door[1] .. "," .. door[2]] = nil end
  return out
end

local function letters(map)
  local rows, things = {}, covered(map)
  for row in map.grid:gmatch("%S+") do rows[#rows + 1] = row end
  return function(x, y)
    if x < 0 or things[x .. "," .. y] then return "#" end
    return (rows[y + 1] or ""):sub(x + 1, x + 1)
  end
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

-- `step(x, y, way)` over the letters of a map, `way` one of { dx, dy }.
function Reach.stepper(map)
  local at = letters(map)
  return function(x, y, way) return step(at, x, y, way) end
end

local WALK, TALL = 0x00, 0x18 -- what a cell that is walked says

-- The same for any of Johto's places, a room by what each cell does; nil for a
-- room that is another game's.
function Reach.floorOf(place, RoomBlocks)
  if place.grid and not place.room then return Reach.stepper(place) end
  if not place.room then return nil end
  local blocks = RoomBlocks.new(place)
  local grid = blocks.grid
  return function(x, y, way)
    local nx, ny = x + way[1], y + way[2]
    if nx < 0 or ny < 0 or nx >= grid.width or ny >= grid.height then return end
    local cell = blocks:cell(nx, ny)
    if cell.coll == WALK or cell.coll == TALL then return nx, ny end
  end
end

-- The cells reached with that `walk`, but for the ones in `taken`, and how
-- many.
function Reach.among(walk, taken, x, y)
  local seen, queue = { [x .. "," .. y] = true }, { { x, y } }
  for _, cell in ipairs(queue) do
    for _, way in ipairs(WAYS) do
      local nx, ny = walk(cell[1], cell[2], way)
      local key = nx and nx .. "," .. ny
      if nx and not seen[key] and not taken[key] then
        seen[key] = true
        queue[#queue + 1] = { nx, ny }
      end
    end
  end
  return seen, #queue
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

function Reach.standsBefore(door) return door[1], door[2] + (door[3] == "opening" and 1 or 0) end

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
      local ax, ay = Reach.standsBefore(to.doors[door.at])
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
