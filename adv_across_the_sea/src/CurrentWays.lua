-- Which way the currents of a sea run: along their cells to the whirlpool that
-- each of them feeds.  A cell's way is a number, for src/Currents.lua to draw:
-- the side its water leaves by, those it comes in by, and if it is an odd
-- number of cells from the whirlpool.
local CurrentWays = {}

local LETTER = "%"
local SIDES = { { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } } -- left, right, up, down
local OPPOSITE = { 2, 1, 4, 3 }
local EXITS, ENTRIES = 5, 16 -- a side or none, and any of the four

local function key(x, y) return y * 4096 + x end

local function whirlpools(place)
  local found = {}
  for _, who in ipairs(place.people or {}) do
    if who[1] == "whirlpool" then found[#found + 1] = { who[2], who[3] } end
  end
  return found
end

-- How many cells each one is from a whirlpool.
local function distances(grid)
  local far, queue, at = {}, whirlpools(grid.place), 1
  for _, cell in ipairs(queue) do far[key(cell[1], cell[2])] = 0 end
  while queue[at] do
    local x, y = queue[at][1], queue[at][2]
    for _, side in ipairs(SIDES) do
      local nextX, nextY = x + side[1], y + side[2]
      if grid:letter(nextX, nextY) == LETTER and not far[key(nextX, nextY)] then
        far[key(nextX, nextY)] = far[key(x, y)] + 1
        queue[#queue + 1] = { nextX, nextY }
      end
    end
    at = at + 1
  end
  return far
end

-- The side a cell's water leaves by: that of the nearest to a whirlpool.
local function exitOf(far, x, y)
  local mine, best, least = far[key(x, y)], 0, nil
  for i, side in ipairs(SIDES) do
    local its = far[key(x + side[1], y + side[2])]
    if mine and its and its < (least or mine) then best, least = i, its end
  end
  return best
end

-- The sides, as bits, of all who give theirs to a cell.
local function giversOf(far, x, y)
  local gives = 0
  for i, side in ipairs(SIDES) do
    local nextX, nextY = x + side[1], y + side[2]
    local isCurrent = (far[key(nextX, nextY)] or 0) > 0
    if isCurrent and exitOf(far, nextX, nextY) == OPPOSITE[i] then gives = gives + 2 ^ (i - 1) end
  end
  return gives
end

-- The sides it comes in by.  Where two currents part nobody gives any to
-- either, and it comes to each from the other one.
local function entriesOf(far, x, y, exit)
  local gives = giversOf(far, x, y)
  if gives > 0 then return gives end
  for i, side in ipairs(SIDES) do
    local nextX, nextY = x + side[1], y + side[2]
    local isOther = i ~= exit and (far[key(nextX, nextY)] or 0) > 0
    if isOther and giversOf(far, nextX, nextY) == 0 then return 2 ^ (i - 1) end
  end
  return 0
end

function CurrentWays.at(grid, x, y)
  grid.currents = grid.currents or distances(grid)
  local far = grid.currents
  local exit = exitOf(far, x, y)
  local odd = (far[key(x, y)] or 0) % 2
  return (odd * ENTRIES + entriesOf(far, x, y, exit)) * EXITS + exit
end

-- What a number says: { exit = <side>, entries = { <side>... }, odd = 0 or 1 },
-- a side as the step to it, and with `isSource` if it comes from nowhere.
function CurrentWays.split(number)
  local exit, mask = number % EXITS, math.floor(number / EXITS) % ENTRIES
  if exit == 0 then exit = 2 end
  local way = { exit = SIDES[exit], entries = {}, odd = math.floor(number / EXITS / ENTRIES), isSource = mask == 0 }
  if way.isSource then mask = 2 ^ (OPPOSITE[exit] - 1) end
  for i, side in ipairs(SIDES) do
    if math.floor(mask / 2 ^ (i - 1)) % 2 == 1 then way.entries[#way.entries + 1] = side end
  end
  return way
end

return CurrentWays
