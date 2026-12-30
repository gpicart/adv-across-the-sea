-- Which block of Kanto's towns (src/HostTiles.lua) each letter of a map is
-- seen as, by what is around it.
local folder = (...):gsub("[^.]+$", "")
local BeachBlocks = require(folder .. "BeachBlocks")
local CityBlocks = require(folder .. "CityBlocks")
local CurrentWays = require(folder .. "CurrentWays")
local FrostBlocks = require(folder .. "FrostBlocks")
local HedgeBlocks = require(folder .. "HedgeBlocks")
local HillShores = require(folder .. "HillShores")
local HostTiles = require(folder .. "HostTiles")
local TreeTips = require(folder .. "TreeTips")
local PlateauBlocks = require(folder .. "PlateauBlocks")
local RockBlocks = require(folder .. "RockBlocks")
local WaterEdges = require(folder .. "WaterEdges")
local WoodBlocks = require(folder .. "WoodBlocks")

local GroundBlocks = {}

local ACROSS = 8 -- blocks between a row of them and the next one

-- Grass repeats two by two.
local function grass(x, y) return 0x008 + x % 2 + y % 2 * ACROSS end

-- A path's nine blocks, and the four with a bite of grass in a corner.
local MIDDLE = 1
local PATHS = {
  path = { first = 0x0D3, bites = { 0x102, 0x103, 0x104, 0x105 } },
  paving = { first = 0x165, bites = { 0x195, 0x196, 0x19D, 0x19E } },
  slabs = { first = 0x1B8, bites = { 0x1BB, 0x1BC, 0x1C3, 0x1C4 } },
  soil = { first = 0x0D0, bites = { 0x0FE, 0x0FF, 0x106, 0x107 } },
}
local CORNERS = { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }

local function side(before, after)
  return not before and 0 or not after and 2 or MIDDLE
end

-- What a cell of a path has besides its first block: where it is one cell wide,
-- the edge on its other side, and else a corner of grass that is not in it.
local function secondEdge(on, blocks, first)
  local isThin, isLow = not on(-1, 0) and not on(1, 0), not on(0, -1) and not on(0, 1)
  if isThin or isLow then return first + (isThin and 2 or 0) + (isLow and 2 * ACROSS or 0) end
  for i, corner in ipairs(CORNERS) do
    local isBite = on(corner[1], 0) and on(0, corner[2]) and not on(corner[1], corner[2])
    if isBite and blocks.bites[i] ~= first then return blocks.bites[i] end
  end
end

local function firstEdge(on, blocks)
  local column, row = side(on(-1, 0), on(1, 0)), side(on(0, -1), on(0, 1))
  if column == MIDDLE and row == MIDDLE then
    for i, corner in ipairs(CORNERS) do
      if not on(corner[1], corner[2]) then return blocks.bites[i] end
    end
  end
  return blocks.first + row * ACROSS + column
end

local function path(grid, x, y, ground)
  local blocks = PATHS[ground]
  local function on(dx, dy)
    local other = grid:ground(x + dx, y + dy)
    return other == ground or ground == "path" and other == "sand"
  end
  local first = firstEdge(on, blocks)
  local second = ground == "path" and secondEdge(on, blocks, first)
  return second and HostTiles.shore(first, second) or first
end

local SIGN = 0x003

-- The sea and a pond, with rocks where they end: above, and at the sides.
local WATERS = { sea = 0x122, pond = 0x1A5 }

local ROCK, ROCK_TOP = 0x110, 0x108 -- a rock, and one under the rocks of the edge
local SEA_TIP = 0x10A -- the point of a tree, over the sea
local OPEN_SEA = 0x12B

-- `column`: on which side the sea ends there, as `side` says it.
local function rock(x, y, column, isTop)
  local reef = column == 0 and HostTiles.REEF or column == 2 and HostTiles.REEF_RIGHT or 0
  return reef + (isTop and ROCK_TOP or ROCK + y % 2 * ACROSS) + x % 2
end

-- A beach comes down to the sea without an edge of the sea's, and so does a
-- hill that is not on the bank.
local SHORES = { sea = true, sand = true }

local function water(grid, x, y, ground)
  if grid:letter(x, y) == "%" then return HostTiles.RAPID + CurrentWays.at(grid, x, y) end
  local function on(dx, dy)
    local other = grid:ground(x + dx, y + dy)
    return other == ground or ground == "sea" and (SHORES[other] or HillShores.isOpen(grid, x + dx, y + dy))
  end
  local column, isTop = side(on(-1, 0), on(1, 0)), not on(0, -1)
  if grid:letter(x, y) == "r" then return rock(x, y, column, isTop) end
  local block = WATERS[ground] + (isTop and 0 or ACROSS) + column
  if block == OPEN_SEA and grid:letter(x, y + 1) == "t" then return SEA_TIP + x % 2 end
  if ground == "pond" then return (on(-1, 0) or on(1, 0)) and block or HostTiles.NARROW + block end
  return (CityBlocks.isShore(grid, x, y) and HostTiles.PAVED or 0) + block
end

-- A ledge ends in a point where whoever walks can go round it.  That of a
-- beach has sand all around, and not the grass that a path ends in.
local LEDGES = { v = { 0x0B0, 0x087, 0x0B1 }, V = { 0x0C0, 0x097, 0x0C1 } }
local BEACH_LEDGE = { HostTiles.SANDY + 0x0B0, HostTiles.SANDY + 0x087, HostTiles.SANDY + 0x0B1 }

local function ledge(grid, x, y)
  local onBeach = grid:letter(x, y) == "V" and grid:ground(x, y + 1) == "sand"
  local blocks = onBeach and BEACH_LEDGE or LEDGES[grid:letter(x, y)]
  if grid:isOpen(x - 1, y) then return blocks[1] end
  return grid:isOpen(x + 1, y) and blocks[3] or blocks[2]
end

-- A ledge across a path, where the path ends beside it: its block has sand from
-- side to side, so it goes over the edge of the path.  A painted map has it in
-- its own block.
function GroundBlocks.ledgeAt(grid, x, y)
  if grid.blockAt then return nil end
  if grid:letter(x, y) ~= "V" or ledge(grid, x, y) ~= LEDGES.V[2] then return nil end
  local isMiddle = grid:ground(x - 1, y) == "path" and grid:ground(x + 1, y) == "path"
  return not isMiddle and LEDGES.V[2] or nil
end

-- Those of the sides: where they begin, and further down.
local SIDE_LEDGES = { ["<"] = { 0x083, 0x085 }, [">"] = { 0x084, 0x086 } }

local function sideLedge(grid, x, y)
  local letter = grid:letter(x, y)
  return SIDE_LEDGES[letter][grid:letter(x, y - 1) == letter and 2 or 1]
end

-- Trees are two by two, from the even cells on.  A side with no tree beside
-- it, and a foot with none below, are other blocks.
local CROWN, FOOT, ALONE, LAST = 0x01C, 0x014, 2, 0x010

-- The set of a tree by its letter, and by that of the one in front of it.
local AUTUMN = {
  a = { HostTiles.GOLD, A = HostTiles.GOLD_SCARLET }, A = { HostTiles.SCARLET, a = HostTiles.SCARLET_GOLD },
  D = { HostTiles.DEEP },
}

local function isTree(grid, x, y) return grid:ground(x, y) == "trees" end

local function autumn(grid, x, y, front)
  local sets = AUTUMN[grid:letter(x, y)]
  return sets and (sets[front] or sets[1]) or 0
end

local function tree(grid, x, y)
  local beside = isTree(grid, x + (x % 2 == 0 and -1 or 1), y)
  local block = (y % 2 == 0 and CROWN or FOOT) + x % 2 + (beside and 0 or ALONE)
  if y % 2 == 1 and not isTree(grid, x, y + 1) then block = block + LAST end
  return block + autumn(grid, x, y, y % 2 == 1 and grid:letter(x, y + 1))
end

-- Flowers, a sign, a bush, a fence, tall grass, a ledge that turns.
local PLANTS = { f = 0x004, i = SIGN, b = 0x005, F = 0x0E7, g = 0x00D, L = 0x08D, J = 0x08E,
  ["["] = 0x0F4, ["]"] = 0x0F5 }

local function floor(grid, x, y)
  local letter, ground = grid:letter(x, y), grid:ground(x, y)
  local other = FrostBlocks.at(grid, x, y) or RockBlocks.at(grid, x, y) or PlateauBlocks.at(grid, x, y)
    or WoodBlocks.at(grid, x, y) or CityBlocks.at(grid, x, y) or HedgeBlocks.at(grid, x, y)
  if other then return other end
  if LEDGES[letter] and not GroundBlocks.ledgeAt(grid, x, y) then return ledge(grid, x, y) end
  if SIDE_LEDGES[letter] then return sideLedge(grid, x, y) end
  if ground == "sand" then return BeachBlocks.at(grid, x, y) end
  if PATHS[ground] then return path(grid, x, y, ground) end
  if WATERS[ground] then return water(grid, x, y, ground) end
  if PLANTS[letter] then return PLANTS[letter] end
  return grass(x, y)
end

-- The sea with the point of a tree on it is a block already.
local function isSeaTip(block) return block == SEA_TIP or block == SEA_TIP + 1 end

function GroundBlocks.at(grid, x, y)
  if grid.blockAt then return grid:blockAt(x, y) end
  if isTree(grid, x, y) then return WaterEdges.at(grid, x, y, tree(grid, x, y)) end
  local block = floor(grid, x, y)
  return WaterEdges.at(grid, x, y, isSeaTip(block) and block or GroundBlocks.withTip(grid, x, y, block))
end

-- Any block with the tip of the tree that is before it, if there is one.
function GroundBlocks.withTip(grid, x, y, block)
  if grid.blockAt or not isTree(grid, x, y + 1) then return block end
  return TreeTips.over(block, x % 2, autumn(grid, x, y + 1))
end

return GroundBlocks
