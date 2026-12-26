-- The high floors of a cave, as those of Kanto's Victory Road: the floor up
-- there, pale where it ends, the rock around it, which is lower than the walls
-- of the cave, and the stairs in it.  Which block (src/HostTiles.lua) each
-- cell is seen as.
local folder = (...):gsub("[^.]+$", "")
local HostTiles = require(folder .. "HostTiles")

local PlateauBlocks = {}

local ACROSS, CAVE = 8, HostTiles.CAVE
local STAIRS = CAVE + 0x284
local CORNERS = { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }

-- The nine blocks of each, from the upper left corner, and those with only a
-- corner that ends.
local FLOOR = { first = CAVE + 0x2D0, bites = { CAVE + 0x2D3, CAVE + 0x2D4, CAVE + 0x2DB, CAVE + 0x2DC } }
local EDGE = { first = CAVE + 0x288, bites = { CAVE + 0x289, CAVE + 0x289, CAVE + 0x29C, CAVE + 0x29B } }

-- What the high floor goes on into without an end of its own.
local INSIDE = { upper = true, stairs = true, wall = true }

local function floorOn(grid, x, y, dx, dy) return INSIDE[grid:ground(x + dx, y + dy)] end

-- Two rocks side by side are one only along an end of a high floor: the sides
-- of two of these, back to back, are not.
local function alongEnd(grid, x, y)
  return INSIDE[grid:ground(x, y - 1)] or grid:ground(x, y + 1) == "upper"
end

local function edgeOn(grid, x, y, dx, dy)
  local ground = grid:ground(x + dx, y + dy)
  if ground == "edge" and dy == 0 then return alongEnd(grid, x, y) or alongEnd(grid, x + dx, y) end
  if ground == "wall" then return dx == 0 end
  return ground == "edge" or ground == "upper" or ground == "stairs"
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

-- The block of a cell; nil when it is none of these.
function PlateauBlocks.at(grid, x, y)
  local ground = grid:ground(x, y)
  if ground == "stairs" then return STAIRS end
  if ground == "upper" then return block(grid, x, y, FLOOR, floorOn) end
  if ground == "edge" then return block(grid, x, y, EDGE, edgeOn) end
end

return PlateauBlocks
