-- The round trees of a forest, close together: which block (src/HostTiles.lua)
-- each cell is seen as.  A tree is three cells wide, from the columns that
-- three divides, and stands two rows above the next one: a wood begins and
-- ends on an even row.
local FOREST = require((...):gsub("[^.]+$", "") .. "HostTiles").FOREST

local WoodBlocks = {}

local CROWN = { 0x288, 0x299, 0x28A }
local TRUNK, LEAVES = { 0x290, 0x291, 0x292 }, { 0x298, 0x299, 0x29A }
local LAST_TRUNK, FOOT = { 0x290, 0x2A1, 0x2A2 }, { 0x2A3, 0x2A4, 0x2A5 }
local EDGE = 0x2A2 -- a trunk's right side with no tree beside it
local MUSHROOM = 0x281

local function blockOf(grid, x, y)
  local function on(dx, dy) return grid:ground(x + dx, y + dy) == "wood" end
  local column = x % 3 + 1
  if not on(0, -1) then return CROWN[column] end
  if not on(0, 1) then return FOOT[column] end
  if y % 2 == 0 then return LEAVES[column] end
  if not on(0, 2) then return LAST_TRUNK[column] end
  return column == 3 and not on(1, 0) and EDGE or TRUNK[column]
end

function WoodBlocks.at(grid, x, y)
  if grid:letter(x, y) == "m" then return FOREST + MUSHROOM end
  if grid:ground(x, y) == "wood" then return FOREST + blockOf(grid, x, y) end
end

return WoodBlocks
