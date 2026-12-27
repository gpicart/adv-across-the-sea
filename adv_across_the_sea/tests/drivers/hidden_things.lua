-- What Johto hides, by the ways that lead to it: the clearing in the trees of
-- Route 32, the gap in the hedge of the NATIONAL PARK, the grass by the LAKE
-- OF RAGE, the pocket of Route 28, the port of OLIVINE and Route 34's beach.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/hidden_things.lua
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit = J.Kit
local M, check, equal = Kit.M, Kit.check, Kit.equal

-- By these cells, one after the other, each in line with the one before it.
local function walk(cells)
  for _, cell in ipairs(cells) do
    for _ = 1, 40 do
      local x, y = M.Player.cellX, M.Player.cellY
      if x == cell[1] and y == cell[2] then break end
      Kit.U.hold(Kit.game, x < cell[1] and "right" or x > cell[1] and "left" or y < cell[2] and "down" or "up", 6)
      Kit.U.wait(24)
    end
  end
end

-- Taken from the cell where one stands, looking to it.
local function takes(name, item, where, facing)
  equal(Kit.where(), where, "the way to it: " .. name)
  M.Player.facing = facing
  local before = J.has(item)
  Kit.shot("hidden-" .. name)
  Kit.tap("a", 30)
  Kit.finish("a")
  equal(J.has(item), before + 1, "found: " .. name)
end

local function clearing()
  J.begin("JO_ROUTE_32", 12, 72)
  walk({ { 12, 69 }, { 15, 69 } })
  takes("clearing", "ITEM_GREAT_BALL", "JO_ROUTE_32 15,69", "right")
  walk({ { 16, 69 } })
  M.Player.facing = "right"
  Kit.tap("a", 30)
  check(Kit.wasSaid("FRIEDA"), "who is there")
  Kit.finish("a")
  Kit.go("JO_ROUTE_32", 20, 15, "left")
  Kit.tap("a", 30)
  Kit.finish("a")
  equal(J.has("ITEM_TM05"), 1, "ROAR, from who shouts")
end

local function park()
  Kit.go("JO_NATIONAL_PARK", 28, 6, "up")
  walk({ { 28, 4 } })
  Kit.shot("hidden-gap")
  walk({ { 28, 3 }, { 31, 3 }, { 31, 5 }, { 33, 5 }, { 33, 7 }, { 35, 7 }, { 35, 9 }, { 37, 9 }, { 37, 11 } })
  takes("park-east", "ITEM_PARALYZE_HEAL", "JO_NATIONAL_PARK 37,11", "down")
  Kit.go("JO_NATIONAL_PARK", 2, 40, "down")
  walk({ { 2, 43 } })
  takes("park-west", "ITEM_TM28", "JO_NATIONAL_PARK 2,43", "down")
  Kit.go("JO_NATIONAL_PARK", 6, 45, "down")
  walk({ { 6, 47 } })
  takes("park-south", "ITEM_FULL_HEAL", "JO_NATIONAL_PARK 6,47", "down")
end

local function roads()
  Kit.go("JO_LAKE_OF_RAGE", 7, 30, "right")
  walk({ { 10, 30 } })
  takes("lake", "ITEM_FULL_RESTORE", "JO_LAKE_OF_RAGE 10,30", "right")
  Kit.go("JO_ROUTE_28", 20, 6, "up")
  walk({ { 20, 4 }, { 24, 4 } })
  takes("route28", "ITEM_RARE_CANDY", "JO_ROUTE_28 24,4", "right")
  Kit.go("JO_ROUTE_34", 15, 28, "down")
  walk({ { 15, 29 } })
  takes("route34", "ITEM_NUGGET", "JO_ROUTE_34 15,29", "down")
  Kit.go("JO_OLIVINE_PORT", 12, 7, "right")
  walk({ { 13, 7 } })
  takes("port", "ITEM_PROTEIN", "JO_OLIVINE_PORT 13,7", "right")
end

-- The three sisters, and what the eldest gives once.
local function beach()
  local ROAD = "JO_ROUTE_34"
  for _, sister in ipairs({ "irene", "jenn", "kate" }) do J.beat(ROAD, sister) end
  for _ = 1, 2 do
    J.meet(ROAD, "kate")
    Kit.tap("a", 30)
    Kit.finish("a")
  end
  equal(J.has("ITEM_SOFT_SAND"), 1, "KATE's present, once")
  Kit.go(ROAD, 15, 46, "down")
  Kit.U.wait(200)
  Kit.shot("hidden-beach")
end

return Kit.run("hidden_things", { clearing, park, roads, beach })
