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
local LIFT, CELLAR = "JO_GOLDENROD_STORE_LIFT", "JO_GOLDENROD_CELLAR"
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
  local spots = { { 31, 6 }, { 14, 20 }, { 22, 18 }, { 38, 9 }, { 44, 14 }, { 37, 21 }, { 24, 27 },
    { 26, 36 }, { 39, 36 }, { 45, 38 }, { 30, 44 }, { 18, 39 }, { 12, 33 } }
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
  talks("JO_GOLDENROD_BILLS_HOUSE", 7, 4, "right", "bills-mother")
  talks("JO_GOLDENROD_STATION", 7, 8, "up", "station")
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

-- The items of the clerk of 4F in front of that column, with the list open.
local function stock(x)
  local shop = require("src.ui.game3.shop_menu")
  Kit.go(STORE .. "4F", x, 11, "down")
  Kit.tap("a", 90)
  Kit.press("a", function() return shop.state == "list" end, 20)
  local sold = {}
  for _, id in ipairs(shop._items) do sold[id] = true end
  return shop._items, sold
end

local function leavesShop() for _ = 1, 12 do Kit.tap("b", 20) end end

-- The six stones have a clerk of their own, also beside Advance Evolutions, and
-- the MOON STONE, which has no price in the games, costs what the others do.
local STONES, STONE_PRICE, MONEY = { 95, 97, 96, 98, 93, 94 }, 2100, 5000

local function stones()
  local _, vitamins = stock(3)
  leavesShop()
  Kit.session().money = MONEY
  local items = stock(5)
  Kit.equal(table.concat(items, " "), table.concat(STONES, " "), "the clerk of the stones")
  for _, id in ipairs(STONES) do Kit.check(not vitamins[id], "stone " .. id .. " is only there") end
  for _ = 2, #STONES do Kit.tap("down", 10) end
  Kit.shot("store-stones")
  Kit.press("a", function() return has("ITEM_MOON_STONE") == 1 end, 20)
  Kit.equal(Kit.session().money, MONEY - STONE_PRICE, "what a MOON STONE costs")
  leavesShop()
  U.wait(STILL)
  Kit.shot("store-clerks")
end

local function store()
  talks(STORE .. "1F", 6, 12, "up", "store-1F")
  talkTo(STORE .. "2F", 6, 7, "up")
  Kit.equal(has("ITEM_QUICK_CLAW"), 1, "something to hold")
  buys("2F", 3, 8, "left")
  buys("3F", 10, 7, "down")
  buys("4F", 3, 11, "down")
  stones()
  buys("5F", 3, 7, "left")
  talks(STORE .. "ROOF", 11, 4, "up", "store-roof")
end

-- Out by the mat, onto the floor where it is.
local function leaves(to)
  J.through(LIFT, 2, 4, "down", to, "out on " .. to)
  U.wait(STILL)
  Kit.shot("lift-out-" .. to:match("_(%w+)$"))
end

-- The panel of the lift: it begins at the line of the floor where it is.
local function panel(line, name)
  local Choice = require("src.ui.game3.choice")
  Kit.tap("a", 20)
  Kit.press("a", Choice.isOpen, 20)
  Kit.equal(Choice.cursor, line, "it is at " .. name)
  Kit.shot("lift-at-" .. name)
end

-- Into the lift from a floor, `moves` lines up or down, and out of it.
local function rides(from, way, moves, line, to)
  J.climb(from, 6, 2, "up", LIFT, "into the lift")
  Kit.go(LIFT, 0, 3, "up")
  panel(line, from:match("_(%w+)$"))
  for _ = 1, moves do Kit.tap(way, 10) end
  Kit.tap("a", 30)
  Kit.shot("lift-moves")
  Kit.finish("a")
  leaves(to)
end

local function lift()
  rides(STORE .. "1F", "up", 4, 5, STORE .. "5F")
  rides(STORE .. "5F", "down", 2, 1, STORE .. "3F")
  rides(STORE .. "3F", "up", 1, 3, STORE .. "4F")
  rides(STORE .. "4F", "down", 2, 2, STORE .. "2F")
  rides(STORE .. "2F", "down", 2, 4, CELLAR)
  J.through(CELLAR, 9, 8, "up", LIFT, "from the cellar")
  leaves(CELLAR)
  J.climb(STORE .. "3F", 6, 2, "up", LIFT, "in, and nothing is chosen")
  Kit.go(LIFT, 0, 3, "up")
  panel(3, "3F")
  Kit.tap("b", 30)
  Kit.check(not require("src.ui.game3.elevator_window").isVisible(), "no window is left")
  Kit.saveAndContinue()
  leaves(STORE .. "3F")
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

local PARTS = { city = city, insides = insides, store = store, lift = lift, gym = gym }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("goldenrod", only and { setUp, only } or { setUp, city, insides, store, lift, gym })
