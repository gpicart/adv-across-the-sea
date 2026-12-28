-- The MAGNET TRAIN by the buttons: the COPYCAT's doll and her PASS, Saffron
-- City's station, and a ride each way.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/train.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, has = J.Kit, J.has
local U, M = Kit.U, Kit.M
local SAFFRON, GOLDENROD = "FR_SAFFRON_STATION", "JO_GOLDENROD_STATION"
local COPYCATS, STILL = "FR_SAFFRON_CITY_COPYCATS_HOUSE_2F", 30
local PASS = 975

local function setUp() J.begin("JO_GOLDENROD_CITY", 24, 19) end

local function talk(name)
  U.wait(STILL)
  Kit.tap("a", 90)
  Kit.shot(name)
end

local function pass()
  Kit.go(COPYCATS, 9, 7, "up")
  talk("copycat-misses-it")
  Kit.finish("a")
  Kit.equal(has("ITEM_PASS"), 0, "she has nothing to give yet")
  Kit.go("FR_VERMILION_CITY_POKEMON_FAN_CLUB", 9, 8, "right")
  talk("fan-club")
  Kit.finish("a")
  Kit.equal(has("ITEM_LOST_ITEM"), 1, "the doll")
  Kit.go(COPYCATS, 9, 7, "up")
  talk("copycat-has-it")
  Kit.finish("a")
  Kit.equal(has("ITEM_LOST_ITEM") .. has("ITEM_PASS"), "01", "the doll for the PASS")
  talk("copycat-after")
  Kit.finish("b")
  require("src.ui.game3.bag_menu").show(M.Session, {})
  U.wait(60)
  for i = 1, 5 do
    Kit.shot("bag-" .. i)
    Kit.tap("right", 40)
  end
  Kit.press("b", function() return not require("src.ui.game3.bag_menu").isOpen() end, 20)
end

-- Into a house: the leaf of its door is a picture of ours.
local function enter(from, x, y, to, name)
  Kit.go(from, x, y, "up")
  U.wait(STILL)
  local doors = require("src.core.game3.doors")
  local entry = doors.getDoorEntryAt(from, x, y - 1)
  Kit.tap("up", 1)
  for frame = 1, 5 do
    Kit.shot(name .. "-door-" .. frame)
    U.wait(1)
  end
  Kit.check(doors._sheets[entry.tile], "the door is drawn at " .. from)
  Kit.waitFor(function() return M.Map.current == to and not M.Warp._busy end, 300)
  U.wait(STILL)
  Kit.shot(name .. "-inside")
end

local function building()
  enter("JO_GOLDENROD_CITY", 24, 17, GOLDENROD, "goldenrod")
  Kit.go("FR_SAFFRON_CITY", 24, 33, "up")
  U.wait(STILL)
  Kit.shot("saffron")
  Kit.go("FR_SAFFRON_CITY", 26, 32, "up")
  talk("saffron-sign")
  Kit.finish("a")
  Kit.go("FR_SAFFRON_CITY", 24, 24, "down")
  U.wait(STILL)
  Kit.shot("saffron-behind")
  enter("FR_SAFFRON_CITY", 24, 31, SAFFRON, "saffron")
  Kit.step("down")
  Kit.waitFor(function() return M.Map.current == "FR_SAFFRON_CITY" and not M.Warp._busy end, 300)
  Kit.equal(M.Player.cellX .. "," .. M.Player.cellY, "24,31", "out by the same door")
end

-- Up to the officer, who says yes, and into the train, at an hour of the day.
local function ride(from, to, name, hour)
  Kit.go(from, 7, 8, "up")
  talk(name .. "-officer")
  local Ride = require("mods.adv_across_the_sea.src.TrainRide")
  local open, riding = Ride.open, false
  function Ride.open(self, east, done)
    riding, self.hour = true, function() return hour end
    return open(self, east, function() riding = false done() end)
  end
  Kit.press("a", function() return riding end, 200)
  for frame = 1, 16 do
    Kit.shot(name .. "-" .. frame)
    U.wait(52)
  end
  Kit.waitFor(function() return M.Map.current == to and not M.Warp._busy end, 900)
  Ride.open = open
  U.wait(60)
  Kit.shot(name .. "-arrives")
  Kit.finish("a")
  Kit.equal(M.Map.current .. " " .. M.Player.cellX .. "," .. M.Player.cellY, to .. " 7,8", "in the other station")
  Kit.equal(J.var("TRAIN"), 0, "and the ride is over")
end

local function rides()
  M.Bag.remove(M.Session.bag, PASS, 1)
  Kit.go(GOLDENROD, 7, 8, "up")
  talk("no-pass")
  Kit.finish("a")
  Kit.equal(M.Map.current, GOLDENROD, "nobody rides without a PASS")
  Kit.check(J.flag("SAW_GOLDENROD_STATION"), "the station is known from now on")
  M.Bag.add(M.Session.bag, PASS, 1)
  ride(GOLDENROD, SAFFRON, "east", 12)
  Kit.saveAndContinue()
  M.Session = Kit.session()
  Kit.equal(M.Map.current, SAFFRON, "a save made there goes on")
  ride(SAFFRON, GOLDENROD, "west", 12)
end

-- Who was never there does not go by train.
local function unseen()
  M.Flags.setFlag(M.Space.store, nil, J.flagId("SAW_GOLDENROD_STATION"), false)
  Kit.go(SAFFRON, 7, 8, "up")
  M.Bag.add(M.Session.bag, PASS, 1)
  talk("unseen")
  Kit.finish("a")
  Kit.equal(M.Map.current, SAFFRON, "the first trip is on foot")
end

local function night()
  M.Bag.add(M.Session.bag, PASS, 1)
  Kit.go(GOLDENROD, 7, 10, "up")
  ride(GOLDENROD, SAFFRON, "night", 22)
end

local PARTS = { pass = pass, building = building, rides = rides, unseen = unseen, night = night }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("train", only and { setUp, only } or { setUp, pass, building, rides, unseen, night })
