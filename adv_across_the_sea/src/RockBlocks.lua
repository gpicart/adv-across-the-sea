-- Rock, on the hills of a road and in the caves, and what is found in these:
-- which block (src/HostTiles.lua) each cell is seen as, by where the rock
-- around it ends.
local folder = (...):gsub("[^.]+$", "")
local CaveShores = require(folder .. "CaveShores")
local HostTiles = require(folder .. "HostTiles")
local PlateauBlocks = require(folder .. "PlateauBlocks")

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

local FALLS = { CAVE + 0x127, CAVE + 0x12F, CAVE + 0x137 }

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

-- By what lies at the foot of a hill, nearest first; with sand above it, a
-- corner over the sea is still on the beach.
local FEET = { sand = HostTiles.SANDY, sea = HostTiles.WET }
local AROUND = { { 0, 1 }, { -1, 0 }, { 1, 0 }, { 0, -1 }, { -1, 1 }, { 1, 1 }, { -1, -1 }, { 1, -1 } }

-- Whether there is grass, or what grows on it, beside a hill.
local function isOnLand(grid, x, y)
  for _, dx in ipairs({ -1, 1 }) do
    local ground = grid:ground(x + dx, y)
    if ground ~= "hill" and not FEET[ground] and grid:letter(x + dx, y) ~= "V" then return true end
  end
  return false
end

local function footOf(grid, x, y)
  if isOnLand(grid, x, y) then return 0 end
  for _, way in ipairs(AROUND) do
    local ground = grid:ground(x + way[1], y + way[2])
    if ground == "sea" and way[1] ~= 0 and grid:ground(x, y - 1) == "sand" then ground = "sand" end
    if ground ~= "hill" then return FEET[ground] or 0 end
  end
  return 0
end

-- A cave's wall a single cell deep is all front, as nothing is seen on it.
local function rowOf(ground, above, below)
  if ground == "wall" and not above and not below then return 2 end
  return side(above, below)
end

local function rock(grid, x, y, ground)
  local blocks = ROCKS[ground]
  local function on(dx, dy)
    if grid:ground(x + dx, y + dy) == ground then return true end
    return ground == "wall" and dy == 0 and PlateauBlocks.meetsWall(grid, x + dx, y, -dx)
  end
  local column = side(on(-1, 0), on(1, 0))
  local above = on(0, -1) or ground == "wall" and column ~= 1 and grid:ground(x, y - 1) == "edge"
  local row = rowOf(ground, above, on(0, 1))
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

-- A waterfall: its edge, what falls and the foam at its foot.
local function waterfall(grid, x, y)
  if grid:ground(x, y - 1) ~= "waterfall" then return FALLS[1] end
  return grid:ground(x, y + 1) == "waterfall" and FALLS[2] or FALLS[3]
end

local function pier(grid, x, y)
  return PIER + side(grid:ground(x - 1, y) == "pier", grid:ground(x + 1, y) == "pier")
end

-- The front of a pier, over the water.  Where another part of it goes on
-- beside that water, or there is land, its posts or its shore are seen too.
local SHORELESS = { sea = true, hill = true, sand = true }

local function pierFoot(grid, x, y)
  local isLeft, isRight = not SHORELESS[grid:ground(x - 1, y)], not SHORELESS[grid:ground(x + 1, y)]
  return PIER_FOOT + side(grid:ground(x - 1, y - 1) == "pier", grid:ground(x + 1, y - 1) == "pier")
    + (isLeft and HostTiles.REEF or isRight and HostTiles.REEF_RIGHT or 0)
end

-- What is jumped down from in a cave: to the front, and to a side.
local DROPS = { CAVE + 0x2BC, CAVE + 0x2C1, CAVE + 0x2BD }
local SIDE_DROPS = { ["{"] = { CAVE + 0x083, CAVE + 0x085 }, ["}"] = { CAVE + 0x084, CAVE + 0x086 } }

local function drop(grid, x, y)
  return DROPS[side(grid:ground(x - 1, y) == "drop", grid:ground(x + 1, y) == "drop") + 1]
end

local function sideDrop(grid, x, y)
  local letter = grid:letter(x, y)
  return SIDE_DROPS[letter][grid:letter(x, y - 1) == letter and 2 or 1]
end

-- The land of a cave: its floor and what lies there, its walls and ledges.
local function land(grid, x, y, ground)
  if ground == "wall" then return PlateauBlocks.beside(grid, x, y, rock(grid, x, y, ground)) end
  if ground == "drop" then return drop(grid, x, y) end
  if SIDE_DROPS[grid:letter(x, y)] then return sideDrop(grid, x, y) end
  return CAVES[ground]
end

-- The block of a cell; nil when it is none of these.
function RockBlocks.at(grid, x, y)
  local ground = grid:ground(x, y)
  if ground == "hill" then return hill(grid, x, y) end
  if ground == "pool" then return CaveShores.pool(grid, x, y) end
  if ground == "waterfall" then return waterfall(grid, x, y) end
  if ground == "pier" then return pier(grid, x, y) end
  if grid:ground(x, y - 1) == "pier" and ground == "sea" then
    return pierFoot(grid, x, y)
  end
  local block = land(grid, x, y, ground)
  if block and block >= HostTiles.LAPPED then return block end
  return block and CaveShores.under(grid, x, y, block)
end

return RockBlocks
