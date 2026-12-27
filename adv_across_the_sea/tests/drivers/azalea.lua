-- From Violet City to BUGSY's BADGE, by the buttons: who stops the player on
-- Route 32, its pier, Union Cave, KURT and TEAM ROCKET in the SLOWPOKE's
-- well, Silver in Azalea Town, and the GYM.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/azalea.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone:
-- `uturn` only so, with <adv_movesets> after the driver.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, beat, cross, flag, var, has = J.Kit, J.beat, J.cross, J.flag, J.var, J.has
local U, M = Kit.U, Kit.M
local ROAD, CAVE, TOWN, WELL = "JO_ROUTE_32", "JO_UNION_CAVE_1F", "JO_AZALEA_TOWN", "JO_SLOWPOKE_WELL_B1F"
local DEEP = "JO_SLOWPOKE_WELL_B2F"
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
  Kit.go(WELL, 9, 8, "up")
  U.wait(STILL)
  Kit.shot("proton-well")
  beat(WELL, "protonWell", KURTS)
  Kit.shot("kurts-house")
  Kit.equal(has("ITEM_LURE_BALL"), 1, "KURT gives one of his BALLS")
  Kit.equal(var("WELL"), 3, "once")
  Kit.check(not flag("SLOWPOKE_AWAY"), "and the SLOWPOKE are back")
end

-- KURT comes to whoever beats PROTON, from below him or from his side, and
-- looks at both SLOWPOKE.
local function kurtLooks(x, y, way)
  Kit.setFlag(J.flagId("ROCKETS_GONE"), false)
  Kit.setFlag(J.flagId("KURT_IN_WELL"), false)
  J.setVar("WELL", 1)
  Kit.go(WELL, x, y, way)
  Kit.press("a", M.Battle.isActive, 300)
  M.Bridge.finishPending("win")
  for i, words in ipairs({ "We'll be back", "Well done", "is yawning", "my friend", "all thanks to you" }) do
    Kit.check(Kit.press("a", function() return Kit.wasSaid(words) end, 200), "KURT: " .. words)
    M.Message.skipReveal()
    U.wait(STILL)
    Kit.shot("kurt-looks-" .. way .. "-" .. i)
    if i == 1 then Kit.said = {} end
  end
  Kit.equal(Kit.where(), WELL .. " 9,7", "beside the SLOWPOKE")
  Kit.finish("a")
  Kit.equal(M.Map.current, KURTS, "and home")
  Kit.setFlag(M.Flags.trainerFlagId(J.trainerId("protonWell")), false)
end

local function kurt()
  kurtLooks(9, 7, "up")
  kurtLooks(8, 6, "right")
end

-- Up to a row, or down to one.
local function climbTo(row)
  local way = row < M.Player.cellY and "up" or "down"
  local function there() return way == "up" and M.Player.cellY <= row or way == "down" and M.Player.cellY >= row end
  for _ = 1, 6 do
    if not there() then Kit.step(way) end
  end
  return there()
end

-- Up the stairs of a high floor, down again and back.
local function climb(place, x, y, top, name)
  Kit.go(place, x, y, "up")
  Kit.check(climbTo(top), name .. ": up the stairs")
  Kit.check(climbTo(y), name .. ": and down")
  climbTo(top)
  Kit.shot(name)
end

-- Under it, over the water, once nobody of TEAM ROCKET is there.
local function deep()
  Kit.setFlag(J.flagId("ROCKETS_GONE"))
  climb(WELL, 15, 10, 7, "well-up")
  climb(WELL, 11, 18, 17, "well-room")
  J.through(WELL, 10, 15, "right", DEEP, "down to the lake")
  Kit.shot("well-deep")
  J.meet(DEEP, "waiter")
  Kit.tap("a", 60)
  Kit.shot("waiter")
  Kit.finish("a")
  Kit.equal(has("ITEM_KINGS_ROCK"), 1, "a KING'S ROCK")
  J.meet(DEEP, "waiter")
  Kit.tap("a", 60)
  Kit.check(Kit.wasSaid("yawned"), "and only one")
  Kit.finish("a")
  Kit.go(DEEP, 14, 5, "right")
  Kit.shot("well-ball")
  Kit.tap("a", 60)
  Kit.finish("a")
  Kit.equal(has("ITEM_TM18"), 1, "RAIN DANCE")
  climb(DEEP, 5, 8, 5, "well-high")
  climb(DEEP, 11, 8, 4, "well-pond")
  Kit.check(not Kit.step("up"), "nobody surfs down from there")
  Kit.tap("a", 60)
  Kit.check(not M.Player.surfing and not Kit.busy(), "nor is asked to")
  climb(DEEP, 9, 14, 12, "well-ladder")
  J.through(DEEP, 7, 12, "right", WELL, "and up again")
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

-- With Advance Movesets beside this mod: U-TURN for who beats BUGSY, and for
-- who has SECRET POWER since before.
local U_TURN = 768
local function machines() return M.Bag.get(M.Session.bag, U_TURN) end
local function asked(words, shot)
  J.meet(GYM, "bugsy")
  Kit.press("a", function() return Kit.wasSaid(words) end, 60)
  M.Message.skipReveal()
  Kit.shot(shot)
  Kit.finish("a")
end

local function uturn()
  beat(GYM, "bugsy")
  Kit.equal(machines(), 1, "BUGSY gives U-TURN")
  Kit.equal(has("ITEM_TM43"), 0, "and not SECRET POWER")
  asked("There is so much", "bugsy-after")
  Kit.equal(machines(), 1, "only once")
  Kit.setFlag(J.flagId("BUGSY_U_TURN"), false)
  asked("something new", "bugsy-u-turn")
  Kit.equal(machines(), 2, "and gives it to who had the other")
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

local PARTS = { guard = guard, road = road, cave = cave, well = well, kurt = kurt, deep = deep, silver = silver,
  gym = gym, uturn = uturn, town = town }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("azalea", only and { setUp, only }
  or { setUp, guard, road, cave, well, kurt, deep, silver, gym, town })
