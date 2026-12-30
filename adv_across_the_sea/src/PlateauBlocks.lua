-- The high floors of a cave, as those of Kanto's Victory Road and Seafoam
-- Islands: the floor up there, pale where it ends, the rock around it, which is
-- lower than the walls of the cave, and the stairs in it.  Which block
-- (src/HostTiles.lua) each cell is seen as.
local folder = (...):gsub("[^.]+$", "")
local CaveShores = require(folder .. "CaveShores")
local HostTiles = require(folder .. "HostTiles")

local PlateauBlocks = {}

local ACROSS = 8
local STAIRS = 0x284
local CORNERS = { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }

-- The nine blocks of each, from the upper left corner, and those with only a
-- corner that ends.  Those of a cave of ice have the same numbers in their own
-- set, but for some corners.
local FLOOR = { first = 0x2D0, bites = { 0x2D3, 0x2D4, 0x2DB, 0x2DC } }
local EDGE = { first = 0x288, bites = { 0x289, 0x289, 0x29C, 0x29B } }
local COLD_EDGE = { first = 0x288, bites = { 0x356, 0x355, 0x29C, 0x29B } }

local HIGH = { upper = true, top = true }

-- Whether a rock is that around a floor on top of another one: it ends at the
-- lower of the two.
local function isTop(grid, x, y)
  for dy = -1, 1 do
    for dx = -1, 1 do
      if grid:ground(x + dx, y + dy) == "top" then return true end
    end
  end
  return false
end

-- Whether a rock is the side of a high floor, with low ground on its other
-- side: where another part of that floor begins below it, that one ends there.
local ROCK = { edge = true, wall = true, stairs = true }

local function isSide(grid, x, y)
  local left, right = grid:ground(x - 1, y), grid:ground(x + 1, y)
  if ROCK[left] or ROCK[right] then return false end
  return (HIGH[left] or false) ~= (HIGH[right] or false)
end

-- A high floor goes on, without an end of its own, up to the foot of what is
-- higher.
local function floorOn(grid, x, y, dx, dy)
  local ground, here = grid:ground(x + dx, y + dy), grid:ground(x, y)
  if ground == "edge" then
    local isFoot = dy < 0 and not isSide(grid, x + dx, y + dy)
    return here == "upper" and (isFoot or isTop(grid, x + dx, y + dy))
  end
  return ground == here or ground == "stairs" or ground == "wall"
end

-- Two rocks side by side are one only along an end of a high floor: the sides
-- of two of these, back to back, are not.
local function alongEnd(grid, x, y)
  local above = grid:ground(x, y - 1)
  return HIGH[above] or above == "stairs" or HIGH[grid:ground(x, y + 1)]
end

-- What is seen from the front, also from another high floor: the rock below a
-- floor, and the foot of two sides back to back.
local function isFront(grid, x, y)
  if HIGH[grid:ground(x, y - 1)] then return true end
  for dx = -1, 1, 2 do
    if grid:ground(x + dx, y) == "edge" and HIGH[grid:ground(x + dx, y + 1)] then return true end
  end
  return false
end

-- Whether what is seen from the front of the rock below a high floor, or its
-- stairs, goes on in the front of a wall beside it, `x` + `dx`.
function PlateauBlocks.meetsWall(grid, x, y, dx)
  if grid.place.cold or not HIGH[grid:ground(x, y - 1)] then return false end
  local ground = grid:ground(x, y)
  return (ground == "edge" or ground == "stairs")
    and grid:ground(x + dx, y) == "wall" and grid:ground(x + dx, y + 1) ~= "wall"
end

local function edgeOn(grid, x, y, dx, dy)
  local ground = grid:ground(x + dx, y + dy)
  if ground == "edge" and dy == 0 then return alongEnd(grid, x, y) or alongEnd(grid, x + dx, y) end
  if ground == "wall" then
    if dy == 0 then return PlateauBlocks.meetsWall(grid, x, y, dx) end
    return dy < 0 and dx == 0
  end
  if dy > 0 and isFront(grid, x, y) then return false end
  if ground == "upper" then return not isTop(grid, x, y) end
  return ground == "edge" or ground == "top" or ground == "stairs"
end

local function side(before, after) return not before and 0 or not after and 2 or 1 end

local function block(grid, x, y, blocks, isOn)
  local function on(dx, dy) return isOn(grid, x, y, dx, dy) end
  local column, row = side(on(-1, 0), on(1, 0)), side(on(0, -1), on(0, 1))
  if column == 1 and row == 1 then
    for i, corner in ipairs(CORNERS) do
      if not on(corner[1], corner[2]) then return blocks.bites[i] end
    end
  end
  return blocks.first + row * ACROSS + column
end

-- The rock of a cave of ice, with ice at its foot where there is no floor.
local function coldEdge(grid, x, y)
  local set = HostTiles.FROST
  for dy = -1, 1 do
    for dx = -1, 1 do
      local ground = grid:ground(x + dx, y + dy)
      if ground == "cave" then return HostTiles.FROST + block(grid, x, y, COLD_EDGE, edgeOn) end
      if ground == "ice" then set = HostTiles.ICY end
    end
  end
  return set + block(grid, x, y, COLD_EDGE, edgeOn)
end

-- The block of a cell; nil when it is none of these.
function PlateauBlocks.at(grid, x, y)
  local ground, cold = grid:ground(x, y), grid.place.cold
  local set = cold and HostTiles.FROST or HostTiles.CAVE
  if ground == "stairs" then return set + STAIRS end
  if HIGH[ground] then return set + block(grid, x, y, FLOOR, floorOn) end
  if ground ~= "edge" then return nil end
  if cold then return coldEdge(grid, x, y) end
  return CaveShores.under(grid, x, y, set + block(grid, x, y, EDGE, edgeOn))
end

return PlateauBlocks
