-- From Violet City to BUGSY's BADGE, by the buttons: who stops the player on
-- Route 32, its pier, Union Cave, KURT and TEAM ROCKET in the SLOWPOKE's
-- well, Silver in Azalea Town, and the GYM.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/azalea.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, beat, cross, flag, var, has = J.Kit, J.beat, J.cross, J.flag, J.var, J.has
local U, M = Kit.U, Kit.M
local ROAD, CAVE, TOWN, WELL = "JO_ROUTE_32", "JO_UNION_CAVE_1F", "JO_AZALEA_TOWN", "JO_SLOWPOKE_WELL_B1F"
local KURTS, GYM = "JO_KURTS_HOUSE", "JO_AZALEA_GYM"
local STILL = 30 -- frames for a picture to settle

local function setUp() J.begin(ROAD, 18, 3) end

-- The first words of a scene, seen whole.
local function said(name)
  Kit.waitFor(function() return M.Message.isOpen() end, 900)
  M.Message.skipReveal()
  U.wait(STILL)
  Kit.shot(name)
end

local function guard()
  Kit.go(ROAD, 22, 9, "down")
  Kit.step("down")
  said("guard")
  Kit.finish("a")
  Kit.equal(Kit.where(), ROAD .. " 22,8", "without the BADGE nobody goes on")
  Kit.setFlag(J.flagId("ZEPHYR_BADGE"))
  Kit.step("down")
  Kit.step("down")
  Kit.finish("a")
  Kit.equal(has("ITEM_MIRACLE_SEED"), 1, "with it there is a present")
  Kit.equal(var("ROUTE_32"), 1, "and the way is open")
  cross("JO_VIOLET_CITY", ROAD)
  cross(ROAD, "JO_VIOLET_CITY")
end

local function road()
  beat(ROAD, "albert")
  beat(ROAD, "liz")
  beat(ROAD, "justin")
  beat(ROAD, "ralph")
  beat(ROAD, "henry")
  beat(ROAD, "peter")
  Kit.go("JO_ROUTE_32_CENTER", 9, 6, "right")
  Kit.tap("a", 20)
  Kit.finish("a")
  Kit.equal(has("ITEM_OLD_ROD"), 1, "an old rod")
end

local function cave()
  Kit.go(ROAD, 10, 82, "up")
  Kit.step("up")
  Kit.waitFor(function() return M.Map.current == CAVE and not M.Warp._busy end, 600)
  Kit.equal(M.Map.current, CAVE, "into UNION CAVE")
  U.wait(STILL)
  Kit.shot("cave-in")
  beat(CAVE, "daniel")
  beat(CAVE, "larry")
  beat(CAVE, "ray")
  Kit.go(CAVE, 20, 34, "down")
  Kit.shot("cave-out")
  for _ = 1, 3 do Kit.step("down") end
  Kit.waitFor(function() return M.Map.current == "JO_ROUTE_33" and not M.Warp._busy end, 600)
  Kit.equal(M.Map.current, "JO_ROUTE_33", "and out on the other side")
  Kit.shot("route-33")
  beat("JO_ROUTE_33", "anthony")
  cross("JO_ROUTE_33", TOWN)
  cross(TOWN, "JO_ROUTE_33")
end

local function well()
  Kit.go(TOWN, 37, 12, "up")
  Kit.shot("well-guard")
  Kit.go(KURTS, 4, 4, "up")
  Kit.tap("a", 20)
  said("kurt")
  Kit.finish("a")
  Kit.equal(var("WELL"), 1, "KURT goes to the well")
  Kit.check(flag("WELL_OPEN") and flag("KURT_OUT"), "and nobody guards it")
  Kit.go(TOWN, 37, 11, "up")
  Kit.step("up")
  Kit.waitFor(function() return M.Map.current == WELL and not M.Warp._busy end, 600)
  Kit.equal(M.Map.current, WELL, "down the well")
  Kit.shot("well")
  beat(WELL, "rocket1")
  beat(WELL, "rocket2")
  beat(WELL, "rocket3")
  beat(WELL, "rocket4", KURTS)
  Kit.shot("kurts-house")
  Kit.equal(has("ITEM_NET_BALL"), 3, "KURT gives three of his BALLS")
  Kit.equal(var("WELL"), 3, "once")
  Kit.check(not flag("SLOWPOKE_AWAY"), "and the SLOWPOKE are back")
end

local function silver()
  J.setVar("AZALEA", 1)
  Kit.go(TOWN, 12, 12, "left")
  Kit.step("left")
  said("silver")
  J.win("silver2")
  Kit.equal(var("AZALEA"), 2, "Silver goes away")
  Kit.check(flag("SILVER_OFF_AZALEA"), "and is not seen")
end

local function gym()
  beat(GYM, "benny")
  beat(GYM, "al")
  beat(GYM, "amymay")
  beat(GYM, "josh")
  beat(GYM, "bugsy")
  Kit.check(flag("HIVE_BADGE"), "the HIVEBADGE")
  Kit.equal(has("ITEM_TM43"), 1, "and SECRET POWER")
  Kit.tap("a", 20)
  Kit.finish("a")
  Kit.equal(has("ITEM_TM43"), 1, "only once")
end

local function town()
  Kit.setFlag(J.flagId("SLOWPOKE_AWAY"), false)
  Kit.setFlag(J.flagId("ROCKETS_GONE"))
  for i, at in ipairs({ { 14, 8 }, { 22, 12 }, { 17, 20 }, { 27, 18 }, { 37, 12 } }) do
    Kit.go(TOWN, at[1], at[2], "down")
    Kit.shot("town-" .. i)
  end
  Kit.go(ROAD, 15, 50, "down")
  Kit.shot("pier")
end

local PARTS = { guard = guard, road = road, cave = cave, well = well, silver = silver, gym = gym, town = town }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("azalea", only and { setUp, only } or { setUp, guard, road, cave, well, silver, gym, town })
