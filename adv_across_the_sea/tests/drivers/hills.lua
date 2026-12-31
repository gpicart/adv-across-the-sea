-- From Blackthorn City down to New Bark by the buttons: Routes 45 and 46, the
-- house between it and Route 29, and the DARK CAVE.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/hills.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, beat, flag, look, meets, cross = J.Kit, J.beat, J.flag, J.look, J.meets, J.cross
local U, M = Kit.U, Kit.M
local CITY, ROAD, FOOT = "JO_BLACKTHORN_CITY", "JO_ROUTE_45", "JO_ROUTE_46"
local GATE, SOUTH = "JO_ROUTE_46_GATE", "JO_ROUTE_29"
local WEST, EAST = "JO_DARK_CAVE_WEST", "JO_DARK_CAVE_EAST"
local STILL, ROCK_SMASH = 30, 249 -- frames for a picture to settle, and a move's number

local function setUp() J.begin(ROAD, 10, 6) end

local function roads()
  look(ROAD, { { 10, 6 }, { 4, 8 }, { 8, 20 }, { 6, 34 }, { 10, 48 }, { 8, 66 }, { 12, 76 }, { 15, 84 } }, "route-45")
  look(FOOT, { { 14, 8 }, { 8, 8 }, { 6, 15 }, { 12, 22 }, { 9, 30 }, { 7, 35 } }, "route-46")
  look(CITY, { { 10, 34 } }, "blackthorn-south")
  cross(CITY, ROAD)
  cross(ROAD, FOOT)
  cross(FOOT, GATE)
  U.wait(STILL)
  Kit.shot("gate")
  J.talkTo(GATE, 2, 5, "left", "gate-officer")
  J.through(GATE, 4, 8, "down", SOUTH, "out to Route 29")
  U.wait(STILL)
  Kit.shot("route-29-gate")
  cross(SOUTH, GATE)
  J.through(GATE, 4, 2, "up", FOOT, "and back to Route 46")
  meets(ROAD, "tough", "tough")
end

-- A jump over a ledge, and none back.
local function ledge(place, x, y, way, back, name)
  Kit.go(place, x, y, way)
  local before = Kit.where()
  Kit.tap(way, 60)
  local after = Kit.where()
  Kit.shot(name)
  Kit.check(before ~= after, name .. " jumped to " .. after)
  Kit.tap(back, 60)
  Kit.tap(back, 60)
  Kit.check(Kit.where() ~= before, name .. " has no way back")
end

-- The first ledge of each kind that has ground at both sides.
local function ledges()
  local Grid = require("mods.adv_across_the_sea.src.MapGrid")
  local place = require("mods.adv_across_the_sea.src.PlaceRoute45")
  local rows = {}
  for row in place.grid:gmatch("%S+") do rows[#rows + 1] = row end
  Kit.check(Grid ~= nil and #rows > 0, "Route 45 has " .. #rows .. " rows")
  local free = function(x, y) return ((rows[y + 1] or ""):sub(x + 1, x + 1)):match("[.,:]") ~= nil end
  for y = 1, #rows - 2 do
    for x = 1, #rows[1] - 2 do
      if rows[y + 1]:sub(x + 1, x + 1) == "v" and free(x, y - 1) and free(x, y + 1) then
        return ledge(ROAD, x, y - 1, "down", "up", "ledge")
      end
    end
  end
end

local function trainers()
  for _, name in ipairs({ "erik", "ryan", "parry", "kelly", "kenji" }) do beat(ROAD, name) end
end

local function others()
  for _, name in ipairs({ "timothy", "michael" }) do beat(ROAD, name) end
  for _, name in ipairs({ "erin", "ted", "bailey" }) do beat(FOOT, name) end
end

local function things()
  J.meet(ROAD, "tree")
  Kit.shot("fruit-tree")
  Kit.tap("a", 60)
  Kit.finish("a")
  Kit.equal(J.has("ITEM_LEPPA_BERRY"), 1, "the tree gave its berry")
  J.meet(ROAD, "ball1")
  Kit.tap("a", 60)
  Kit.finish("a")
  Kit.check(flag("ROUTE_45_NUGGET") and J.has("ITEM_NUGGET") == 1, "the NUGGET")
  J.meet(EAST, "startled")
  Kit.tap("a", 60)
  Kit.shot("startled")
  Kit.finish("a")
  Kit.check(flag("BLACK_GLASSES_GIVEN") and J.has("ITEM_BLACK_GLASSES") == 1, "the BLACKGLASSES")
end

local function dark()
  look(WEST, { { 3, 14 } }, "dark")
  Kit.check(M.Map.def == nil or M.Map.def.cave == 1, "nothing is seen in the cave")
end

local function cave()
  Kit.setFlag(M.Constants.of("emerald").flags.byName.FLAG_SYS_USE_FLASH)
  look(WEST, { { 3, 14 }, { 7, 12 }, { 17, 4 }, { 26, 5 }, { 34, 10 }, { 35, 21 }, { 35, 31 } }, "dark-cave-west")
  look(EAST, { { 23, 2 }, { 7, 5 }, { 3, 23 }, { 20, 23 } }, "dark-cave-east")
  cross(WEST, "JO_ROUTE_31")
  cross("JO_ROUTE_31", WEST)
  cross(WEST, FOOT)
  cross(FOOT, WEST)
  cross(EAST, ROAD)
  cross(ROAD, EAST)
  cross(EAST, WEST)
  U.wait(STILL)
  Kit.shot("dark-cave-between")
  cross(WEST, EAST)
end

local function rocks()
  Kit.setFlag(M.Constants.of("emerald").flags.byName.FLAG_SYS_USE_FLASH)
  Kit.setFlag(J.flagId("ZEPHYR_BADGE"))
  M.Session.party[1].moves[1] = { id = ROCK_SMASH, pp = 15, ppUps = 0 }
  J.meet(WEST, "rock1")
  Kit.shot("rock")
  Kit.tap("a", 60)
  Kit.shot("rock-asks")
  Kit.check(M.Message.isOpen(), "the rock says something")
  Kit.finish("a")
  local before = Kit.where()
  U.wait(240)
  Kit.step("right")
  Kit.shot("rock-broken")
  Kit.check(Kit.where() ~= before, "and is broken: " .. Kit.where())
end

local PARTS = { roads = roads, ledges = ledges, trainers = trainers, others = others, things = things, dark = dark,
  cave = cave, rocks = rocks }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("hills", only and { setUp, only }
  or { setUp, roads, ledges, trainers, others, things, dark, cave, rocks })
