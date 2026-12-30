-- The rocks at the edge of a pond or of the sea that no block of the ground
-- has: the corner of the land that is seen in the water, and the rim on what
-- lies below it.  A block with one of them is one number, as one with the tip
-- of a tree is (src/TreeTips.lua), and src/HostTiles.lua puts them together.
local folder = (...):gsub("[^.]+$", "")
local HillShores = require(folder .. "HillShores")
local Picture = require(folder .. "Picture")

local WaterEdges = {}

local STEP = 0x200000 -- above the sets of src/HostTiles.lua, below the tips
local CORNERS = { left = 1, right = 2, both = 3 } -- of the land, over water
local BANKS = { middle = 4, left = 5, right = 6, both = 7 } -- where the water ends, over land

-- The open water, and the two corners in it.
local SEA = { open = 0x12B, left = 0x131, right = 0x130 }
local POND = { open = 0x1AE, left = 0x1B4, right = 0x1B3 }
local PONDS = 0x1A0 -- those of a pond are from here on
local RIMS = { [4] = { 0x133 }, [5] = { 0x132 }, [6] = { 0x134 }, [7] = { 0x132, 0x134 } }

local STONES = { [0x3] = true, [0x14] = true } -- the sets of src/HostTiles.lua with a city's

local WATER = { sea = true, pond = true }
-- The sea has an edge of its own with these.
local SHORES = { sand = true, pier = true }
-- And these an own one with a pond.
local CURBS = { slabs = true }

-- "left", "right" or "both"; nil for none.
function WaterEdges.which(left, right) return left and right and "both" or left and "left" or right and "right" end

local function corner(grid, x, y, ground)
  local function on(dx, dy)
    local other = grid:ground(x + dx, y + dy)
    return other == ground or ground == "sea" and (other == "sand" or HillShores.isOpen(grid, x + dx, y + dy))
  end
  if grid:letter(x, y) == "%" or not on(0, -1) then return nil end
  return CORNERS[WaterEdges.which(on(-1, 0) and not on(-1, -1), on(1, 0) and not on(1, -1))]
end

-- Only grass gets a rim, and a hill by the sea has none of it around.
local function bank(grid, x, y, ground)
  local water = grid:ground(x, y - 1)
  if not WATER[water] or (water == "sea" and SHORES or CURBS)[ground] then return nil end
  return BANKS[WaterEdges.which(grid:ground(x - 1, y) == water, grid:ground(x + 1, y) == water) or "middle"]
end

-- `block`, that of a cell, with the edge it needs, if any.
function WaterEdges.at(grid, x, y, block)
  local ground = grid:ground(x, y)
  local edge = (WATER[ground] and corner or bank)(grid, x, y, ground)
  return edge and block + edge * STEP or block
end

-- The block, and its edge, if there is any.
function WaterEdges.split(block)
  local edge = math.floor(block / STEP)
  return block % STEP, edge > 0 and edge or nil
end

-- The corners an edge has, as the blocks of `water` they are in.
local function corners(edge, water)
  local out = {}
  for _, name in ipairs({ "left", "right" }) do
    if edge == CORNERS[name] or edge == CORNERS.both then out[#out + 1] = water[name] end
  end
  return out
end

-- Grass and what is as green, but not leaves, which are yellower.
local function isGrass(color)
  local r, g, b = Picture.rgb(color)
  return g > r and g >= b and b >= g * 0.6
end

-- Of a city's stones all of it is under the rim.
local function withRim(colors, edge, seen, isStone)
  local out = {}
  for at, color in pairs(colors) do out[at] = color end
  for _, block in ipairs(RIMS[edge]) do
    for at, color in pairs(seen(block)) do
      if not isGrass(color) and (isStone or isGrass(colors[at])) then out[at] = color end
    end
  end
  return out
end

-- The blocks of the corners in one of water, and that of the open water.
local function cornersIn(block, edge)
  local water = block % 0x1000 >= PONDS and POND or SEA
  return corners(edge, water), water.open
end

-- The colours of a block with its edge.  `seen(block)` gives those of another.
function WaterEdges.over(colors, block, edge, seen)
  if RIMS[edge] then return withRim(colors, edge, seen, STONES[math.floor(block / 0x10000)]) end
  local blocks, open = cornersIn(block, edge)
  local out, plain = {}, seen(open)
  for at, color in pairs(colors) do out[at] = color end
  for _, each in ipairs(blocks) do
    for at, color in pairs(seen(each)) do
      if color ~= plain[at] then out[at] = color end
    end
  end
  return out
end

-- The blocks whose rocks a block of water has besides its own.
function WaterEdges.rocks(block, edge)
  if not edge or RIMS[edge] then return {} end
  return (cornersIn(block, edge))
end

return WaterEdges
