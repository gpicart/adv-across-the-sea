-- The woods around the yards of the houses: past their edges there are whole
-- trees, and the engine is given a pattern as big as the map for them.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
Kit.constants() -- finds the engine
local MapGrid, MapBlocks, Homes = Kit.module("MapGrid"), Kit.module("MapBlocks"), Kit.module("Homes")
local GroundBlocks, MapThings = Kit.module("GroundBlocks"), Kit.module("MapThings")
local MARGIN = Kit.module("WoodsAround").MARGIN
local CROWN, FOOT, LAST = 0x01C, 0x014, 0x010

-- Whether a cell has the half of a tree whose other half is where it should be.
local function isWhole(grid, x, y)
  local block = GroundBlocks.at(grid, x, y) - x % 2
  local below = GroundBlocks.at(grid, x, y + 1) - x % 2
  if block == CROWN then return below == FOOT or below == FOOT + LAST end
  return block == FOOT and below == CROWN or block == FOOT + LAST
end

local seen = 0
for _, place in ipairs(Homes.places) do
  if place.woods then
    seen = seen + 1
    local grid = MapGrid.new(place, {})
    local cut = {}
    for y = -MARGIN, place.woods.rows - 1 do
      for x = -MARGIN, grid.width + MARGIN - 1 do
        local isOut = x < 0 or y < 0 or x >= grid.width
        if isOut and not isWhole(grid, x, y) then cut[#cut + 1] = x .. "," .. y end
      end
    end
    t.equal(table.concat(cut, " "), "", place.id .. " has no tree cut past its edges")

    local blocks = MapBlocks.new(grid, MapThings)
    local layout = blocks:layout()
    t.equal(#layout.borderMids, layout.borderWidth * layout.borderHeight, "as many blocks as the pattern has")
    local function past(x, y)
      local number = layout.borderMids[y % layout.borderHeight * layout.borderWidth + x % layout.borderWidth + 1]
      return blocks.list[number].ground
    end
    for _, at in ipairs({ { -1, -1 }, { -MARGIN, 5 }, { grid.width, 3 }, { 7, -2 }, { 4, grid.height } }) do
      t.equal(past(at[1], at[2]), GroundBlocks.at(grid, at[1], at[2]), "the engine finds that of each cell")
    end
  end
end
t.check(seen > 0, "a yard among trees")
t.finish()
