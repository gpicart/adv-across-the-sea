-- The woods around a painted place (src/PaintedGrid.lua) whose edge is a row
-- of trees: whole trees go on past it, and its own are joined to them.  The
-- place asks for it with
--
--   woods = { rows = <how many rows of the map have trees beside them>,
--             odd = <whether the trees of its sides begin on odd rows> }
--
-- Below those rows the ground of the edge goes on as it is.  The engine draws
-- what is around a map as a pattern that repeats: here one of the size of the
-- map and MARGIN cells more on each side, so that each has its own.
local WoodsAround = {}

WoodsAround.MARGIN = 12

-- Kanto's trees (src/GroundBlocks.lua): two by two, the crown over the foot.
local TIP, CROWN, FOOT, LAST, WIDE = 0x00E, 0x01C, 0x014, 0x010, 2
-- Those of a tree with none beside it, and how far the joined one is.
local ALONE = { [0x016] = true, [0x017] = true, [0x01E] = true, [0x01F] = true, [0x026] = true, [0x027] = true }
local JOINED = 2

local function isSide(grid, x) return x < WIDE or x >= grid.width - WIDE end

-- The block past the edges of `grid`; nil where its own ground goes on.
function WoodsAround.at(grid, x, y)
  local woods = grid.place.woods
  if not woods or y >= woods.rows then return nil end
  local begins = woods.odd and isSide(grid, x) and 1 or 0
  if y % 2 == begins then return CROWN + x % 2 end
  return FOOT + x % 2 + (y == woods.rows - 1 and LAST or 0)
end

-- A block of the map's own, joined to the woods if it is a tree of its sides:
-- one that began there is before another now.
function WoodsAround.joined(grid, x, y, block)
  if not grid.place.woods then return block end
  if y == 0 and isSide(grid, x) and block == TIP + x % 2 then return FOOT + x % 2 end
  local isEdge = x == 0 or x == grid.width - 1
  return isEdge and ALONE[block] and block - JOINED or block
end

-- What the engine repeats: { width, height, at(column, row) = x, y }, from 0.
function WoodsAround.pattern(grid)
  local width, height = grid.width + 2 * WoodsAround.MARGIN, grid.height + 2 * WoodsAround.MARGIN
  local function past(at, size, whole) return at < size + WoodsAround.MARGIN and at or at - whole end
  return { width = width, height = height, at = function(column, row)
    return past(column, grid.width, width), past(row, grid.height, height)
  end }
end

return WoodsAround
