-- Violet City, played by the buttons after Elm's errand: a trainer of Route 31,
-- the sages of SPROUT TOWER, Silver at its top, the ELDER and his HM, then
-- the GYM and its BADGE, and the EGG that Elm's aide brings.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/violet.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, beat, cross, flag, var, has = J.Kit, J.beat, J.cross, J.flag, J.var, J.has
local U, M = Kit.U, Kit.M
local CITY, GYM = "JO_VIOLET_CITY", "JO_VIOLET_GYM"
local FLOORS = { "JO_SPROUT_TOWER_1F", "JO_SPROUT_TOWER_2F", "JO_SPROUT_TOWER_3F" }
local TOGEPI = 175
local STILL = 30 -- frames for a picture to settle

local function setUp() J.begin(CITY, 24, 27) end

local function road()
  cross("JO_ROUTE_30", "JO_ROUTE_31")
  cross("JO_ROUTE_31", "JO_ROUTE_31_GATE")
  cross("JO_ROUTE_31_GATE", CITY)
  Kit.shot("arrival")
  cross(CITY, "JO_ROUTE_31_GATE")
  cross("JO_ROUTE_31_GATE", "JO_ROUTE_31")
  cross("JO_ROUTE_31", "JO_ROUTE_30")
  beat("JO_ROUTE_31", "wade")
  J.meet("JO_ROUTE_31", "caver")
  Kit.shot("cave")
end

local function tower()
  Kit.go(CITY, 23, 27, "up")
  Kit.shot("lake")
  for _ = 1, 5 do Kit.step("up") end
  Kit.shot("bridge")
  for _ = 1, 20 do
    if M.Player.cellY > 10 then Kit.step("up") end
  end
  Kit.shot("tower")
  Kit.equal(Kit.where(), CITY .. " 23,10", "over the bridge to the tower")
  beat(FLOORS[1], "chow")
  beat(FLOORS[2], "nico")
  beat(FLOORS[2], "edmond")
  beat(FLOORS[3], "jin")
  beat(FLOORS[3], "troy")
  beat(FLOORS[3], "neal")
end

local function top()
  Kit.go(FLOORS[3], 9, 9, "up")
  Kit.step("up")
  Kit.waitFor(function() return M.Message.isOpen() end, 600)
  M.Message.skipReveal()
  U.wait(STILL)
  Kit.shot("silver")
  Kit.finish("a")
  Kit.check(flag("SILVER_LEFT_TOWER") and var("TOWER") == 1, "Silver leaves")
  beat(FLOORS[3], "li")
  Kit.equal(has("ITEM_HM05"), 1, "the ELDER gives FLASH")
  Kit.tap("a", 20)
  Kit.finish("a")
  Kit.equal(has("ITEM_HM05"), 1, "only once")
end

-- Off the walk, and back up in the lift.
local function fall()
  Kit.go(GYM, 11, 17, "up")
  Kit.press("right", function() return M.Player.cellX == 12 end, 60)
  for shot = 1, 6 do
    U.wait(8)
    Kit.shot("fall" .. shot)
  end
  Kit.waitFor(function() return M.Player.cellY == 20 and M.Player.isVisible() end, 300)
  U.wait(STILL)
  Kit.equal(Kit.where(), GYM .. " 11,20", "the lift brings back who falls")
  Kit.step("up")
  Kit.check(M.Player.cellY < 20, "and one can walk on")
  Kit.shot("lift")
end

local function gym()
  fall()
  beat(GYM, "abe")
  beat(GYM, "rod")
  beat(GYM, "falkner")
  Kit.check(flag("ZEPHYR_BADGE"), "the ZEPHYRBADGE")
  Kit.equal(has("ITEM_TM40"), 1, "and AERIAL ACE")
  Kit.tap("a", 20)
  Kit.finish("a")
  Kit.equal(has("ITEM_TM40"), 1, "only once")
end

local function egg()
  Kit.setFlag(J.flagId("AIDE_AWAY"), false)
  Kit.go("JO_VIOLET_CENTER", 6, 5, "up")
  Kit.shot("aide")
  Kit.tap("a", 20)
  Kit.finish("a")
  local mon = M.Session.party[2]
  Kit.check(mon and mon.species == TOGEPI and mon.isEgg, "an EGG with a TOGEPI in it")
  Kit.check(flag("AIDE_AWAY"), "and the aide goes back")
  Kit.shot("aide-gone")
  Kit.tap("a", 20)
  Kit.finish("a")
  Kit.equal(#M.Session.party, 2, "with no other EGG for who looks for him")
  Kit.setFlag(J.flagId("AIDE_AWAY"), false)
  Kit.go("JO_VIOLET_CENTER", 5, 4, "right")
  Kit.tap("a", 20)
  Kit.waitFor(function() return M.Message.isOpen() end, 200)
  Kit.finish("a")
  Kit.equal(#M.Session.party, 3, "the same from beside him")
  Kit.tap("a", 20)
  Kit.finish("a")
  Kit.equal(#M.Session.party, 3, "only once")
end

local function city()
  J.meet(CITY, "earl")
  Kit.tap("a", 20)
  Kit.finish("a")
  Kit.check(flag("EARL_INSIDE") and not flag("EARL_OUTSIDE"), "EARL goes to his academy")
  Kit.go("JO_VIOLET_ACADEMY", 3, 4, "up")
  Kit.shot("academy")
  Kit.tap("a", 20)
  Kit.finish("a")
  for i, at in ipairs({ { 10, 34 }, { 19, 34 }, { 30, 34 }, { 31, 42 }, { 21, 46 }, { 6, 28 } }) do
    Kit.go(CITY, at[1], at[2], "down")
    Kit.shot("city-" .. i)
  end
end

local PARTS = { road = road, tower = tower, top = top, gym = gym, fall = fall, egg = egg, city = city }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("violet", only and { setUp, only } or { setUp, road, tower, top, gym, egg, city })
