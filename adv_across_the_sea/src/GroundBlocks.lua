-- Which block of Kanto's towns (src/HostTiles.lua) each letter of a map is
-- seen as, by what is around it.
local GroundBlocks = {}

local ACROSS = 8 -- blocks between a row of them and the next one

-- Grass repeats two by two.
local function grass(x, y) return 0x008 + x % 2 + y % 2 * ACROSS end

-- A path's nine blocks, and the four with a bite of grass in a corner.
local PATH, MIDDLE = 0x0D3, 1
local BITES = { { -1, -1, 0x102 }, { 1, -1, 0x103 }, { -1, 1, 0x104 }, { 1, 1, 0x105 } }

local function side(before, after)
  return not before and 0 or not after and 2 or MIDDLE
end

local function path(grid, x, y)
  local function on(dx, dy) return grid:ground(x + dx, y + dy) == "path" end
  local column, row = side(on(-1, 0), on(1, 0)), side(on(0, -1), on(0, 1))
  if column == MIDDLE and row == MIDDLE then
    for _, bite in ipairs(BITES) do
      if not on(bite[1], bite[2]) then return bite[3] end
    end
  end
  return PATH + row * ACROSS + column
end

-- The sea, with rocks where it ends: above, and to the left.
local SEA, SEA_TOP, SEA_CORNER, SEA_LEFT = 0x12B, 0x123, 0x122, 0x12A
-- The grass below it, with the rocks on its upper edge.
local BANK = 0x133

local ROCK, ROCK_TOP = 0x110, 0x108 -- a rock, and one under the rocks of the edge
local SEA_TIP = 0x10A -- the point of a tree, over the sea

local function sea(grid, x, y)
  if grid:letter(x, y) == "r" then
    local top = grid:ground(x, y - 1) ~= "sea"
    return (top and ROCK_TOP or ROCK + y % 2 * ACROSS) + x % 2
  end
  if grid:letter(x, y + 1) == "t" then return SEA_TIP + x % 2 end
  local left, above = grid:ground(x - 1, y) == "sea", grid:ground(x, y - 1) == "sea"
  if above then return left and SEA or SEA_LEFT end
  return left and SEA_TOP or SEA_CORNER
end

-- Trees are two by two, from the even cells on.  A side with no tree beside
-- it, and a foot with none below, are other blocks.
local CROWN, FOOT, ALONE, LAST = 0x01C, 0x014, 2, 0x010
local TIP = 0x00E -- the point of a tree, over the grass behind it

local function tree(grid, x, y)
  local beside = grid:letter(x + (x % 2 == 0 and -1 or 1), y) == "t"
  local block = (y % 2 == 0 and CROWN or FOOT) + x % 2 + (beside and 0 or ALONE)
  if y % 2 == 1 and grid:letter(x, y + 1) ~= "t" then block = block + LAST end
  return block
end

local PLANTS = { f = 0x004, i = 0x003 } -- flowers, a sign

function GroundBlocks.at(grid, x, y)
  if grid.blockAt then return grid:blockAt(x, y) end
  local letter, ground = grid:letter(x, y), grid:ground(x, y)
  if letter == "t" then return tree(grid, x, y) end
  if ground == "path" then return path(grid, x, y) end
  if ground == "sea" then return sea(grid, x, y) end
  if PLANTS[letter] then return PLANTS[letter] end
  if grid:letter(x, y + 1) == "t" then return TIP + x % 2 end
  if grid:ground(x, y - 1) == "sea" then return BANK end
  return grass(x, y)
end

return GroundBlocks
