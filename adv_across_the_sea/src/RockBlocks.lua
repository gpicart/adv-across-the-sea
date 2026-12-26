-- Rock, on the hills of a road and in the caves, and what is found in these:
-- which block (src/HostTiles.lua) each cell is seen as, by where the rock
-- around it ends.
local folder = (...):gsub("[^.]+$", "")
local HostTiles = require(folder .. "HostTiles")

local RockBlocks = {}

local ACROSS, CAVE = 8, HostTiles.CAVE

-- `first`: the nine blocks of a rock, from its upper left corner; `bites`:
-- those with some floor in one of their own corners.
local BITES = { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }
local ROCKS = {
  hill = { first = 0x068, bites = { 0x0BB, 0x0BA, 0x0B3, 0x0B2 } },
  wall = { first = CAVE + 0x288, bites = { CAVE + 0x289, CAVE + 0x289, CAVE + 0x29C, CAVE + 0x29B } },
}

-- A hill has another one on it, a cell further in.
local UPPER = { { 0x06B, 0x06C, 0x06D }, { 0x073, 0x071, 0x075 }, { 0x07B, 0x07C, 0x07D } }

-- What lies in a cave.
local FLOOR = CAVE + 0x281
local CAVES = { cave = FLOOR, boulder = CAVE + 0x282 }

local PIER, PIER_FOOT = 0x1BD, 0x1CD -- planks, and the water at their end
local POOL, POOL_BANK = CAVE + 0x1A5, CAVE + 0x133

local function side(before, after) return not before and 0 or not after and 2 or 1 end

local function isInner(grid, x, y)
  for dy = -1, 1 do
    for dx = -1, 1 do
      if grid:ground(x + dx, y + dy) ~= "hill" then return false end
    end
  end
  return true
end

local function upper(grid, x, y)
  local column = side(isInner(grid, x - 1, y), isInner(grid, x + 1, y))
  local row = side(isInner(grid, x, y - 1), isInner(grid, x, y + 1))
  if column == 1 and row == 1 then
    for i, bite in ipairs(BITES) do
      if not isInner(grid, x + bite[1], y + bite[2]) then return HostTiles.HIGH + ROCKS.hill.bites[i] end
    end
  end
  return UPPER[row + 1][column + 1]
end

-- By what lies at the foot of a hill, nearest first.
local FEET = { sand = HostTiles.SANDY, sea = HostTiles.WET }
local AROUND = { { 0, 1 }, { -1, 0 }, { 1, 0 }, { 0, -1 }, { -1, 1 }, { 1, 1 }, { -1, -1 }, { 1, -1 } }

local function footOf(grid, x, y)
  for _, way in ipairs(AROUND) do
    local ground = grid:ground(x + way[1], y + way[2])
    if ground ~= "hill" then return FEET[ground] or 0 end
  end
  return 0
end

local function rock(grid, x, y, ground)
  local blocks = ROCKS[ground]
  local function on(dx, dy) return grid:ground(x + dx, y + dy) == ground end
  local column, row = side(on(-1, 0), on(1, 0)), side(on(0, -1), on(0, 1))
  if column == 1 and row == 1 then
    for i, bite in ipairs(BITES) do
      if not on(bite[1], bite[2]) then return blocks.bites[i] end
    end
  end
  return blocks.first + row * ACROSS + column
end

local function hill(grid, x, y)
  if isInner(grid, x, y) then return upper(grid, x, y) end
  return footOf(grid, x, y) + rock(grid, x, y, "hill")
end

-- Water in a cave, with rocks above it and at its sides.
local function pool(grid, x, y)
  local function on(dx, dy) return grid:ground(x + dx, y + dy) == "pool" end
  return POOL + (on(0, -1) and ACROSS or 0) + side(on(-1, 0), on(1, 0))
end

local function pier(grid, x, y)
  return PIER + side(grid:ground(x - 1, y) == "pier", grid:ground(x + 1, y) == "pier")
end

-- The block of a cell; nil when it is none of these.
function RockBlocks.at(grid, x, y)
  local ground = grid:ground(x, y)
  if ground == "hill" then return hill(grid, x, y) end
  if ROCKS[ground] then return rock(grid, x, y, ground) end
  if ground == "pool" then return pool(grid, x, y) end
  if ground == "pier" then return pier(grid, x, y) end
  if grid:ground(x, y - 1) == "pier" and ground == "sea" then
    return PIER_FOOT + side(grid:ground(x - 1, y - 1) == "pier", grid:ground(x + 1, y - 1) == "pier")
  end
  if ground == "cave" and grid:ground(x, y - 1) == "pool" then return POOL_BANK end
  return CAVES[ground]
end

return RockBlocks
