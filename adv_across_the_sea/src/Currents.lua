-- The currents of a sea, drawn by us over its water: a stream of darker water
-- with threads that run along it and foam that breaks at its banks.  Which way
-- each cell runs is of src/CurrentWays.lua.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local CurrentWays = require(folder .. "CurrentWays")

-- Its frames, and how many of them each one of the sea lasts.
local Currents = { FRAMES = 16, PACE = 2 }

local CELL, SIZE, HALF = 16, 256, 8
local LOOP, SPEED = 32, 4 -- pixels: after which it is the same again, and run in a frame
local WIDE, SPRING = 7, 14 -- from its middle to a bank, and how long it takes to get so wide
local MIDDLE = 3.6 -- where there are threads and no foam

local function color(r, g, b) return Picture.color({ r, g, b }) end
local FOAM, SPRAY = color(255, 255, 255), color(189, 230, 255)
local SWELL, LIGHT = color(115, 181, 239), color(82, 156, 230)
local SHALLOW, DEEP = { 0.78, 0.86, 0.9 }, { 0.7, 0.8, 0.86 } -- what is left of the sea's colour

-- { where it begins, how long, how far from the middle, its bend, if it is bright }
local THREADS = {
  { 0, 13, -4.5, 0, true }, { 18, 10, -5.5, 0.3 }, { 6, 15, -1.5, 0.5 }, { 23, 11, -0.5, 0.2, true },
  { 12, 12, 2, 0.8, true }, { 29, 9, 3, 0.1 }, { 3, 12, 5, 0.6 }, { 19, 11, 5.5, 0.4, true },
}
-- { where it begins, how long, how thick }
local CLUMPS = { { 1, 9, 1.6 }, { 12, 7, 2.2 }, { 21, 9, 1.3 } }

local function wave(along, times, from) return math.sin(2 * math.pi * (along * times / LOOP + from)) end

local function darker(one, tone)
  local r, g, b = Picture.rgb(one)
  return color(r * tone[1], g * tone[2], b * tone[3])
end

-- How far along the water that comes in by a side a pixel is, and how far from
-- its middle.  Where it turns it goes around the corner between both sides.
local function follow(x, y, entry, exit)
  if entry[1] + exit[1] == 0 and entry[2] + exit[2] == 0 then
    return x * exit[1] + y * exit[2] + HALF, x * exit[2] - y * exit[1]
  end
  local fromX, fromY = x - HALF * (entry[1] + exit[1]), y - HALF * (entry[2] + exit[2])
  local angle = math.atan2(-(fromX * entry[1] + fromY * entry[2]), -(fromX * exit[1] + fromY * exit[2]))
  local turn = exit[1] * entry[2] - exit[2] * entry[1]
  return angle / (math.pi / 2) * CELL, (math.sqrt(fromX * fromX + fromY * fromY) - HALF) * turn
end

-- The same for the nearest of all that comes in: where two streams meet, each
-- has its side of the cell.
local function place(x, y, way)
  local along, across
  for _, entry in ipairs(way.entries) do
    local itsAlong, itsAcross = follow(x, y, entry, way.exit)
    if not across or math.abs(itsAcross) < math.abs(across) then along, across = itsAlong, itsAcross end
  end
  return along, across
end

local function bankAt(along, way)
  local bank = WIDE + 0.7 * wave(along, 2, 0) + 0.4 * wave(along, 3, 0.3)
  if not way.isSource or along >= SPRING then return bank end
  return bank * math.sqrt(math.max(0, 1 - (1 - along / SPRING) ^ 2))
end

local function foam(along, rim)
  for _, clump in ipairs(CLUMPS) do
    local at = (along - clump[1]) % LOOP / clump[2]
    local swell = at < 1 and math.sin(math.pi * at) or 0
    if rim < clump[3] * swell then return FOAM end
    if rim < (clump[3] + 1.2) * swell then return SPRAY end
  end
end

local function thread(along, across)
  for _, row in ipairs(THREADS) do
    local at, isBright = (along - row[1]) % LOOP, row[5]
    if at < row[2] and math.abs(across - row[3] - 0.9 * wave(along, 1, row[4])) < 0.62 then
      if at < 2 then return LIGHT end
      if at < 3 or not isBright then return SWELL end
      return at > row[2] - 6 and FOAM or SPRAY
    end
  end
end

local function pixel(along, across, ran, way, sea)
  local rim = bankAt(along, way) - math.abs(across)
  if rim < 0 then return sea end
  along = along - ran
  return foam(along + (across > 0 and 9 or 0), rim) or math.abs(across) < MIDDLE and thread(along, across)
    or darker(sea, rim < 2 and SHALLOW or DEEP)
end

-- A block of the sea with the current of a cell on it, in a frame.
function Currents.over(colors, frame, number)
  local way, out = CurrentWays.split(number), {}
  local before = (1 - way.odd) * CELL -- the threads go on from a cell to the next
  for at = 0, SIZE - 1 do
    local along, across = place(at % CELL + 0.5 - HALF, math.floor(at / CELL) + 0.5 - HALF, way)
    out[at] = pixel(along, across, frame * SPEED % LOOP - before, way, colors[at])
  end
  return out
end

return Currents
