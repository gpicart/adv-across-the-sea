-- The narrow way from Route 35 up to Route 36, beside the National Park: only
-- past the tree to CUT, and as far as the Park's gate.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Reach = dofile("adv_across_the_sea/tests/reach.lua")

local south, north = Kit.module("PlaceRoute35"), Kit.module("PlaceRoute36")
local GRASS, WAY_SOUTH, WAY_NORTH, GATE = { 18, 10 }, 19, 17, "19,8"

local function treeOf(place)
  for _, person in ipairs(place.people) do
    if person[1] == "OBJ_EVENT_GFX_CUT_TREE" then return person[2], person[3] end
  end
end

-- The same map with a tree grown on a cell.
local function shutAt(place, x, y)
  local rows = {}
  for row in place.grid:gmatch("%S+") do rows[#rows + 1] = row end
  rows[y + 1] = rows[y + 1]:sub(1, x) .. "t" .. rows[y + 1]:sub(x + 2)
  return setmetatable({ grid = table.concat(rows, "\n") }, { __index = place })
end

local open = Reach.reached(south, GRASS[1], GRASS[2])
t.check(open[WAY_SOUTH .. ",0"], "from the tall grass to the top of Route 35")
local shut = Reach.reached(shutAt(south, treeOf(south)), GRASS[1], GRASS[2])
t.check(not shut[WAY_SOUTH .. ",0"], "but not past the tree")

local _, rows = north.grid:gsub("%S+", "")
local up = Reach.reached(north, WAY_NORTH, rows - 1)
t.check(up[GATE], "from the foot of Route 36 to the Park's gate")

for _, side in ipairs(north.connections) do
  if side.map == south.id then t.equal(side.offset, WAY_NORTH - WAY_SOUTH, "both ends meet") end
end
t.finish()
