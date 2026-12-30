-- Where the water of a cave ends: which block (src/HostTiles.lua) a cell of it
-- is seen as, and the rim of rock on what lies below it.
local HostTiles = require((...):gsub("[^.]+$", "") .. "HostTiles")

local CaveShores = {}

local ACROSS = 8 -- blocks between a row of them and the next one
local POOL = HostTiles.CAVE + 0x1A5
local WATER = { pool = true, waterfall = true }

local function isWater(grid, x, y) return WATER[grid:ground(x, y)] == true end

local function side(before, after) return not before and 0 or not after and 2 or 1 end

local function which(left, right) return left and right and "both" or left and "left" or right and "right" end

-- Water with rocks above it and at its sides.  Where there is water above but
-- not beside that, the corner of the land is seen too.
function CaveShores.pool(grid, x, y)
  local isLeft, isRight = isWater(grid, x - 1, y), isWater(grid, x + 1, y)
  local column = side(isLeft, isRight)
  if not isWater(grid, x, y - 1) then return POOL + column end
  local block = POOL + ACROSS + column
  local corner = which(isLeft and not isWater(grid, x - 1, y - 1), isRight and not isWater(grid, x + 1, y - 1))
  return corner and HostTiles.lapped(block, HostTiles.CORNERS[corner]) or block
end

-- `block`, that of a cell of land, with the rim of the water above it, if
-- there is any, on the floor that is seen in it.
function CaveShores.under(grid, x, y, block)
  if not isWater(grid, x, y - 1) then return block end
  local bank = which(isWater(grid, x - 1, y), isWater(grid, x + 1, y)) or "middle"
  return HostTiles.lapped(block, HostTiles.BANKS[bank])
end

return CaveShores
