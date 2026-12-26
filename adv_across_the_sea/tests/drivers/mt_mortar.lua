-- MT. MORTAR by the buttons: its three mouths, the ways between its floors, the
-- waterfall, who battles in it, its boulder, and the TYROGUE of its master.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/mt_mortar.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, flag, look, beat = J.Kit, J.flag, J.look, J.beat
local U, M = Kit.U, Kit.M
local Story = require("tests.drivers.em_story_util")
local ROAD, HALL, MAZE = "JO_ROUTE_42", "JO_MT_MORTAR_1F", "JO_MT_MORTAR_1F_INSIDE"
local TOP, BOTTOM = "JO_MT_MORTAR_2F", "JO_MT_MORTAR_B1F"
local STILL, STRENGTH, WATERFALL = 30, 70, 127 -- frames for a picture to settle, and the numbers of two moves
local BADGES = { "ZEPHYR_BADGE", "HIVE_BADGE", "PLAIN_BADGE", "FOG_BADGE", "RISING_BADGE" }

local function setUp()
  J.begin(ROAD, 18, 10)
  for _, badge in ipairs(BADGES) do Kit.setFlag(J.flagId(badge)) end
end

local function mouths()
  beat(ROAD, "shane") -- who sees whoever stands at the third
  for i, at in ipairs({ { 18, 10 }, { 36, 14 }, { 54, 12 } }) do
    Kit.go(ROAD, at[1], at[2], "up")
    U.wait(STILL)
    Kit.shot("mouth-" .. i)
    J.through(ROAD, at[1], at[2], "up", HALL, "in by mouth " .. i)
    U.wait(STILL)
    Kit.shot("inside-" .. i)
    Kit.step("down")
    Kit.waitFor(function() return M.Map.current == ROAD and not M.Warp._busy end, 300)
    Kit.equal(Kit.where(), ("%s %d,%d"):format(ROAD, at[1], at[2]), "and out of it")
  end
end

-- From beside each way, into it: x, y, the step, and where it leads.
local WAYS = {
  { HALL, 17, 6, "up", TOP }, { HALL, 11, 22, "up", MAZE }, { HALL, 29, 22, "up", MAZE },
  { HALL, 16, 29, "right", BOTTOM }, { HALL, 8, 13, "left", MAZE }, { HALL, 32, 13, "right", MAZE },
  { MAZE, 11, 46, "down", HALL }, { MAZE, 29, 46, "down", HALL }, { MAZE, 6, 39, "left", HALL },
  { MAZE, 32, 41, "right", HALL }, { MAZE, 2, 19, "right", BOTTOM }, { MAZE, 8, 9, "right", TOP },
  { TOP, 17, 32, "down", HALL }, { TOP, 4, 5, "left", MAZE },
  { BOTTOM, 4, 3, "left", MAZE }, { BOTTOM, 20, 29, "left", HALL },
}
local function ways()
  for i, way in ipairs(WAYS) do
    J.through(way[1], way[2], way[3], way[4], way[5], ("way %d, %s to %s"):format(i, way[1], way[5]))
    U.wait(STILL)
    Kit.shot("way-" .. i)
  end
end

local function hall()
  look(HALL, { { 5, 29 }, { 12, 22 }, { 17, 32 }, { 8, 15 }, { 17, 7 }, { 30, 13 }, { 30, 24 }, { 36, 28 } }, "hall")
end

local function maze()
  look(MAZE, { { 12, 46 }, { 24, 42 }, { 33, 42 }, { 6, 40 }, { 24, 28 }, { 8, 31 }, { 32, 26 }, { 32, 13 }, { 24, 9 },
    { 9, 12 }, { 14, 18 }, { 3, 18 }, { 8, 3 } }, "maze")
end

local function floors()
  look(TOP, { { 17, 31 }, { 13, 25 }, { 8, 22 }, { 20, 17 }, { 28, 18 }, { 14, 3 }, { 29, 8 }, { 4, 5 } }, "top")
  look(BOTTOM, { { 5, 4 }, { 14, 4 }, { 10, 9 }, { 20, 29 }, { 34, 25 }, { 28, 12 }, { 32, 4 }, { 5, 32 } }, "bottom")
end

local function trainers()
  beat(MAZE, "miller")
  beat(MAZE, "markus")
  beat(TOP, "hugh")
end

-- With `move`, before what asks for it.
local function use(move, map, x, y, way)
  M.Session.party[1].moves[1] = { id = move, pp = 15, ppUps = 0 }
  Kit.go(map, x, y, way)
end

local function boulder()
  use(STRENGTH, MAZE, 22, 43, "left")
  U.wait(STILL)
  Kit.shot("boulder")
  Kit.tap("a", 60)
  Kit.finish("a")
  U.wait(240)
  Kit.step("left")
  U.wait(STILL)
  Kit.shot("boulder-pushed")
  Kit.equal(Kit.where(), MAZE .. " 21,43", "the boulder moves, and the player where it was")
end

local function fall()
  use(WATERFALL, HALL, 19, 24, "up")
  M.Player.surfing, M.Player.elevation, M.Player.currentElevation = true, 1, 1
  U.wait(STILL)
  Kit.shot("fall")
  Kit.tap("a", 60)
  Kit.finish("a")
  Kit.waitFor(function() return M.Player.cellY <= 17 end, 1200)
  U.wait(60)
  Kit.shot("fall-top")
  Kit.check(M.Player.cellY <= 17, "up the waterfall to " .. Kit.where())
end

local function talkToKiyo()
  J.meet(BOTTOM, "kiyo")
  Kit.tap("a", 60)
end

local function kiyo()
  Story.setLevel(M.Session.party[1], 100)
  local before = #M.Session.party
  talkToKiyo()
  Kit.shot("kiyo")
  Kit.press("a", M.Battle.isActive, 600)
  U.wait(400)
  Kit.shot("kiyo-battle")
  Story.settle(Kit.game, { limit = 20000 })
  Kit.shot("kiyo-gift")
  Kit.finish("a")
  Kit.check(flag("KIYO_BEATEN") and flag("TYROGUE_GIVEN"), "beaten, he gives his TYROGUE")
  Kit.equal(#M.Session.party, before + 1, "one more in the party")
  Kit.equal(M.Session.party[before + 1].level, 10, "at level 10")
  talkToKiyo()
  Kit.check(Kit.wasSaid("lost count"), "and goes on with his training")
  Kit.finish("a")
end

local PARTS = { mouths = mouths, ways = ways, hall = hall, maze = maze, floors = floors, trainers = trainers,
  boulder = boulder, fall = fall, kiyo = kiyo }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("mt mortar", only and { setUp, only }
  or { setUp, mouths, ways, hall, maze, floors, trainers, boulder, fall, kiyo })
