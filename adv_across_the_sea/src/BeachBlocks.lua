-- The sand of a beach: which block (src/HostTiles.lua) each cell of it is seen
-- as.  It ends in foam where the sea is and in grass where that is; where it
-- ends in both, it is a block of the two.  A path of sand goes on into it
-- without an edge, and a hill comes down to it without one either.
local HostTiles = require((...):gsub("[^.]+$", "") .. "HostTiles")

local BeachBlocks = {}

local ACROSS = 8 -- blocks between a row of them and the next one
local SIGN = 0x003
local MIDDLE = 4 -- of the nine shapes from the upper left corner, from 0

-- By where it ends: the first of its nine blocks, and the four with a bite in
-- a corner, which are the shapes from 9 on.
local GRASS = { first = 0x0D3, bites = { 0x102, 0x103, 0x104, 0x105 } }
local FOAM = { first = 0x10C, bites = { 0x125, 0x126, 0x12D, 0x12E } }
local CORNERS = { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }

local SANDS = { sand = true, path = true, hill = true }

local function side(before, after) return before and 0 or after and 2 or 1 end

-- The shape of a cell that ends wherever `ends(dx, dy)` says.
local function shapeOf(ends)
  local shape = side(ends(0, -1), ends(0, 1)) * 3 + side(ends(-1, 0), ends(1, 0))
  if shape ~= MIDDLE then return shape end
  for i, corner in ipairs(CORNERS) do
    if ends(corner[1], corner[2]) then return 8 + i end
  end
  return MIDDLE
end

local function blockOf(set, shape)
  return set.bites[shape - 8] or set.first + math.floor(shape / 3) * ACROSS + shape % 3
end

function BeachBlocks.at(grid, x, y)
  if grid:letter(x, y) == "j" then return HostTiles.SANDY + SIGN end
  local foam = shapeOf(function(dx, dy) return grid:ground(x + dx, y + dy) == "sea" end)
  local grass = shapeOf(function(dx, dy)
    local ground = grid:ground(x + dx, y + dy)
    return ground ~= "sea" and not SANDS[ground]
  end)
  if foam == MIDDLE then return blockOf(GRASS, grass) end
  if grass == MIDDLE then return blockOf(FOAM, foam) end
  return HostTiles.shore(blockOf(FOAM, foam), blockOf(GRASS, grass))
end

return BeachBlocks
