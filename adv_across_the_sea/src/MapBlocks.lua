-- The blocks of a map of ours, by number.  Every cell has a block of its own,
-- numbered from the top left, so what a map is and does is known before
-- anything of it is painted.  Only the open sea repeats: sixteen blocks, four
-- by four.  Block 0 is left empty; after the cells come the sea's and the
-- four of the border.
local MapBlocks = {}
MapBlocks.__index = MapBlocks

local SEA = 4 -- blocks before the open sea repeats, each way
local BORDER = 2 -- the border's, each way

function MapBlocks.new(grid, things)
  return setmetatable({ grid = grid, solids = grid:solids(things), cells = grid.width * grid.height }, MapBlocks)
end

MapBlocks.SEA, MapBlocks.BORDER = SEA, BORDER

function MapBlocks:seaBlock(x, y) return self.cells + 1 + y % SEA * SEA + x % SEA end
function MapBlocks:borderBlock(x, y) return self.cells + SEA * SEA + 1 + y * BORDER + x end
function MapBlocks:count() return 1 + self.cells + SEA * SEA + BORDER * BORDER end

function MapBlocks:at(x, y)
  if self.grid:isOpenSea(x, y) then return self:seaBlock(x, y) end
  return y * self.grid.width + x + 1
end

-- As the engine keeps a map's blocks once read (native_pack.lua,
-- decodeMidLayout).
function MapBlocks:layout()
  local grid, cells, border = self.grid, {}, {}
  for y = 0, grid.height - 1 do
    for x = 0, grid.width - 1 do
      local cell = grid:cell(x, y, self.solids)
      cells[#cells + 1] = { mid = self:at(x, y), coll = cell.coll, elev = cell.elev }
    end
  end
  for y = 0, BORDER - 1 do
    for x = 0, BORDER - 1 do border[#border + 1] = self:borderBlock(x, y) end
  end
  return {
    width = grid.width, height = grid.height, trueWidth = grid.width, trueHeight = grid.height,
    borderWidth = BORDER, borderHeight = BORDER, borderMids = border, cells = cells,
  }
end

-- What each block does when stepped on.
function MapBlocks:behaviors()
  local grid, out = self.grid, {}
  for block = 0, self:count() - 1 do out[block] = 0 end
  for y = 0, grid.height - 1 do
    for x = 0, grid.width - 1 do out[self:at(x, y)] = grid:cell(x, y, self.solids).behavior end
  end
  return out
end

-- The blocks of the sea, which move: a list of { block, x, y }, the open
-- sea's sixteen once.
function MapBlocks:sea()
  local grid, out = self.grid, {}
  for y = 0, grid.height - 1 do
    for x = 0, grid.width - 1 do
      if grid:ground(x, y) == "sea" and not grid:isOpenSea(x, y) then
        out[#out + 1] = { block = self:at(x, y), x = x, y = y }
      end
    end
  end
  for y = 0, SEA - 1 do
    for x = 0, SEA - 1 do out[#out + 1] = { block = self:seaBlock(x, y), x = x, y = y, open = true } end
  end
  return out
end

return MapBlocks
