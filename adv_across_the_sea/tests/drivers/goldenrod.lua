-- Goldenrod City by the buttons: in from Route 34, its shops and its houses,
-- and the GYM, where WHITNEY cries before she gives her BADGE.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/goldenrod.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, beat, flag, var, has = J.Kit, J.beat, J.flag, J.var, J.has
local U, M = Kit.U, Kit.M
local TOWN, ROAD, GYM = "JO_GOLDENROD_CITY", "JO_ROUTE_34", "JO_GOLDENROD_GYM"
local STORE = "JO_GOLDENROD_STORE_"
local STILL = 30 -- frames for a picture to settle

local function setUp() J.begin(TOWN, 26, 36) end

local function talkTo(place, x, y, way)
  Kit.go(place, x, y, way)
  Kit.tap("a", 20)
  Kit.finish("a")
end

-- In front of somebody or something, with its picture, until it talks.
local function talks(place, x, y, way, name)
  Kit.go(place, x, y, way)
  Kit.tap("a", 60)
  Kit.shot(name)
  Kit.check(M.Message.isOpen(), name .. " says something")
  Kit.finish("b")
end

local function city()
  J.cross(ROAD, TOWN)
  J.cross(TOWN, ROAD)
  local spots = { { 31, 6 }, { 14, 20 }, { 24, 17 }, { 38, 9 }, { 44, 14 }, { 37, 21 }, { 24, 27 },
    { 26, 36 }, { 39, 36 }, { 47, 38 }, { 30, 44 }, { 15, 38 } }
  for i, at in ipairs(spots) do
    Kit.go(TOWN, at[1], at[2], "down")
    U.wait(STILL)
    Kit.shot("city-" .. i)
  end
end

local function insides()
  talkTo("JO_GOLDENROD_BIKE_SHOP", 7, 4, "up")
  Kit.equal(has("ITEM_BICYCLE"), 1, "a BICYCLE")
  Kit.shot("bike-shop")
  talks("JO_GOLDENROD_NAMES_HOUSE", 5, 3, "up", "name-rater")
  talks("JO_GOLDENROD_FRIENDS_HOUSE", 1, 5, "up", "friend")
  talks("JO_GOLDENROD_STATION", 7, 4, "up", "station")
  talks("JO_RADIO_TOWER_1F", 13, 5, "down", "radio-tower")
  talks("JO_GOLDENROD_FLOWER_SHOP", 3, 5, "up", "flower-shop")
  talks("JO_GOLDENROD_GAME_CORNER", 3, 4, "up", "game-corner")
end

-- A clerk opens the shop's own window, and the buttons close it.
local function buys(floor, x, y, way)
  Kit.go(STORE .. floor, x, y, way)
  Kit.tap("a", 90)
  Kit.shot("store-" .. floor)
  Kit.check(M.Message.isOpen() or M.Space.isBusy and M.Space.isBusy(), floor .. "'s clerk sells")
  for _ = 1, 12 do Kit.tap("b", 20) end
end

local function store()
  talks(STORE .. "1F", 6, 12, "up", "store-1F")
  talkTo(STORE .. "2F", 6, 7, "up")
  Kit.equal(has("ITEM_QUICK_CLAW"), 1, "something to hold")
  buys("2F", 3, 8, "left")
  buys("3F", 10, 7, "down")
  buys("4F", 3, 11, "down")
  buys("5F", 3, 7, "left")
  talks(STORE .. "ROOF", 11, 4, "up", "store-roof")
end

local function gym()
  Kit.go(GYM, 10, 20, "up")
  Kit.shot("gym")
  beat(GYM, "carrie")
  beat(GYM, "victoria")
  beat(GYM, "bridget")
  beat(GYM, "samantha")
  beat(GYM, "whitney")
  Kit.equal(var("WHITNEY"), 1, "she cries")
  Kit.check(not flag("PLAIN_BADGE"), "and gives no BADGE")
  Kit.tap("a", 20)
  Kit.shot("whitney-cries")
  Kit.finish("a")
  Kit.go(GYM, 15, 8, "down")
  Kit.step("down")
  Kit.waitFor(M.Message.isOpen, 300)
  Kit.shot("bridget-explains")
  Kit.finish("a")
  Kit.equal(var("WHITNEY"), 2, "until she stops")
  Kit.go(GYM, 15, 8, "up")
  Kit.tap("a", 20)
  Kit.finish("a")
  Kit.check(flag("PLAIN_BADGE"), "the PLAINBADGE")
  Kit.equal(has("ITEM_TM45"), 1, "and ATTRACT")
  Kit.tap("a", 20)
  Kit.finish("a")
  Kit.equal(has("ITEM_TM45"), 1, "only once")
end

local PARTS = { city = city, insides = insides, store = store, gym = gym }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("goldenrod", only and { setUp, only } or { setUp, city, insides, store, gym })
