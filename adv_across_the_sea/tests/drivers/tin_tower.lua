-- The TIN TOWER by the buttons: its keeper, SUICUNE, the gaps and the plates
-- of its floors, the RAINBOW WING, and HO-OH on the roof.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/tin_tower.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, flag, look = J.Kit, J.flag, J.look
local U, M = Kit.U, Kit.M
local Story = require("tests.drivers.em_story_util")
local TOWN, TOWER = "JO_ECRUTEAK_CITY", "JO_TIN_TOWER_"
local FIRST, ROOF = TOWER .. "1F", TOWER .. "ROOF"
local STILL = 30 -- frames for a picture to settle

local function setUp() J.begin(TOWN, 46, 18) end

local function give(item)
  M.Bag.add(M.Session.bag, require("mods.adv_across_the_sea.src.JohtoItems").numbers()[item], 1)
end

local function keeper()
  J.meets(TOWN, "keeper", "keeper")
  Kit.check(not flag("TIN_KEEPER_ASIDE"), "nobody goes in without the bell")
  give("ITEM_CLEAR_BELL")
  J.meets(TOWN, "keeper", "keeper-bell")
  Kit.check(flag("TIN_KEEPER_ASIDE"), "the bell opens the tower")
  J.through(TOWN, 46, 16, "up", FIRST, "into the tower")
  U.wait(STILL)
  Kit.shot("inside")
end

local function suicune()
  Story.setLevel(M.Session.party[1], 100)
  Kit.go(FIRST, 7, 17, "up")
  U.wait(STILL)
  Kit.shot("beasts")
  Kit.step("up")
  Kit.waitFor(function() return M.Message.isOpen() end, 1500)
  Kit.shot("suicune")
  Kit.press("a", M.Battle.isActive, 600)
  U.wait(400)
  Kit.shot("suicune-battle")
  Story.settle(Kit.game, { limit = 20000 })
  Kit.waitFor(function() return M.Message.isOpen() end, 900)
  U.wait(60)
  Kit.shot("eusine")
  Kit.finish("a")
  Kit.waitFor(function() return flag("EUSINE_OFF_TIN") end, 600)
  Kit.equal(J.var("TIN_TOWER"), 1, "SUICUNE was met")
  Kit.check(flag("RAIKOU_OFF_TIN") and flag("ENTEI_OFF_TIN"), "RAIKOU and ENTEI ran")
  Kit.check(flag("SUICUNE_OFF_TIN") and flag("EUSINE_OFF_TIN"), "and nobody is left")
end

local function wing()
  J.setVar("TIN_TOWER", 1)
  for _, name in ipairs({ "RAIKOU_OFF_TIN", "ENTEI_OFF_TIN", "SUICUNE_OFF_TIN", "TIN_WATCHERS_OFF" }) do
    Kit.setFlag(J.flagId(name))
  end
  Kit.setFlag(J.flagId("TIN_WISE_OFF"), false)
  J.meets(FIRST, "elder", "elder")
  Kit.equal(J.has("ITEM_RAINBOW_WING"), 0, "nothing for who is no CHAMPION")
  Kit.go(FIRST, 8, 5, "up")
  Kit.step("up")
  Kit.equal(Kit.where(), FIRST .. " 8,5", "the hatch is shut")
  Kit.setFlag(J.flagId("CHAMPION"))
  J.meets(FIRST, "elder", "elder-wing")
  Kit.equal(J.has("ITEM_RAINBOW_WING"), 1, "the RAINBOW WING")
  U.wait(STILL)
  Kit.shot("hatch-open")
  J.through(FIRST, 8, 5, "up", TOWER .. "2F", "the stairs are open")
end

-- A hop over each kind of gap, and none back.  A long press may walk one cell
-- more.
local BACK = { right = "left", left = "right", down = "up" }

local function beyond(hop)
  local x, y = M.Player.cellX, M.Player.cellY
  return hop[4] == "right" and x >= hop[5] or hop[4] == "left" and x <= hop[5] or hop[4] == "down" and y >= hop[5]
end

local function gaps()
  for _, hop in ipairs({ { "3F", 2, 6, "right", 4 }, { "3F", 3, 4, "left", 1 }, { "3F", 0, 12, "down", 14 },
    { "3F", 14, 8, "down", 10 } }) do
    Kit.go(TOWER .. hop[1], hop[2], hop[3], hop[4])
    U.wait(STILL)
    Kit.shot("gap-" .. hop[4])
    Kit.step(hop[4])
    U.wait(STILL)
    Kit.check(beyond(hop), "over the gap to " .. Kit.where())
    for _ = 1, 3 do Kit.step(BACK[hop[4]]) end
    Kit.check(beyond(hop), "and not back, from " .. Kit.where())
  end
end

-- Each way: from which side it is stepped on.
local WAYS = { { "2F", 8, 15, "down", "3F" }, { "3F", 14, 5, "up", "4F" }, { "4F", 0, 7, "up", "5F" },
  { "4F", 0, 15, "down", "5F" }, { "4F", 15, 16, "down", "5F" }, { "5F", 8, 17, "right", "6F" },
  { "6F", 1, 10, "down", "7F" }, { "7F", 8, 16, "down", "8F" }, { "7F", 4, 10, "down", "9F" },
  { "7F", 9, 9, "right", "7F" }, { "8F", 0, 8, "up", "7F" }, { "8F", 0, 12, "down", "9F" },
  { "8F", 14, 8, "down", "9F" }, { "8F", 8, 4, "down", "9F" }, { "8F", 12, 16, "down", "9F" },
  { "8F", 5, 11, "left", "9F" }, { "9F", 5, 10, "down", "ROOF" } }
local function ways()
  for _, way in ipairs(WAYS) do
    if way[1] ~= way[5] then
      J.through(TOWER .. way[1], way[2], way[3], way[4], TOWER .. way[5], way[1] .. " to " .. way[5])
    end
  end
end

local function floors()
  for number = 2, 9 do look(TOWER .. number .. "F", { { 9, 11 } }, "floor-" .. number) end
  look(TOWER .. "4F", { { 13, 4 } }, "floor-4-top")
  look(TOWER .. "5F", { { 1, 3 }, { 15, 16 } }, "floor-5-side")
  look(TOWER .. "7F", { { 13, 14 }, { 14, 3 } }, "floor-7-side")
  look(TOWER .. "9F", { { 7, 14 } }, "floor-9-pads")
end

local function hoOh()
  Story.setLevel(M.Session.party[1], 100)
  Kit.go(ROOF, 10, 12, "up")
  U.wait(STILL)
  Kit.shot("roof-empty")
  Kit.setFlag(J.flagId("HO_OH_OFF_ROOF"), false)
  Kit.go(ROOF, 11, 8, "up")
  U.wait(STILL)
  Kit.shot("roof")
  Kit.go(ROOF, 11, 6, "up")
  Kit.tap("a", 60)
  Kit.press("a", M.Battle.isActive, 300)
  U.wait(400)
  Kit.shot("ho-oh")
  Story.settle(Kit.game, { limit = 20000 })
  Kit.finish("a")
  Kit.check(flag("HO_OH_MET") and flag("HO_OH_OFF_ROOF"), "beaten, it is gone")
end

local PARTS = { keeper = keeper, suicune = suicune, wing = wing, gaps = gaps, ways = ways,
  floors = floors, hoOh = hoOh }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("tin tower", only and { setUp, only }
  or { setUp, keeper, suicune, wing, gaps, ways, floors, hoOh })
