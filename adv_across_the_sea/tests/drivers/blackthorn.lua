-- From Mahogany Town to the badge of Blackthorn City by the buttons: Route 44,
-- the ICE PATH and its boulders, the GYM over the lava, CLAIR, and what the
-- MASTER of the DRAGON'S DEN asks.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/blackthorn.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, beat, flag, var, has = J.Kit, J.beat, J.flag, J.var, J.has
local look, meets, talkTo, into, climb, through = J.look, J.meets, J.talkTo, J.into, J.climb, J.through
local U, M = Kit.U, Kit.M
local Story = require("tests.drivers.em_story_util")
local TOWN, ROAD, CITY = "JO_MAHOGANY_TOWN", "JO_ROUTE_44", "JO_BLACKTHORN_CITY"
local TOP, UNDER, WEST = "JO_ICE_PATH_1F", "JO_ICE_PATH_B1F", "JO_ICE_PATH_B2F_WEST"
local EAST, DEEP = "JO_ICE_PATH_B2F_EAST", "JO_ICE_PATH_B3F"
local GYM, ABOVE = "JO_BLACKTHORN_GYM_1F", "JO_BLACKTHORN_GYM_2F"
local CAVE, LAKE, SHRINE = "JO_DRAGONS_DEN_1F", "JO_DRAGONS_DEN_B1F", "JO_DRAGON_SHRINE"
local DELETER = "JO_BLACKTHORN_DELETERS_HOUSE"
local STRENGTH, STILL = 70, 30 -- a move's number, and frames for a picture to settle

local function setUp() J.begin(ROAD, 4, 14) end

local function road()
  J.setVar("RADIO", 5)
  Kit.go(TOWN, 17, 15, "right")
  for _ = 1, 2 do
    Kit.step("right")
    Kit.finish("a")
  end
  for _ = 1, 4 do Kit.step("right") end
  Kit.equal(M.Map.current, ROAD, "the road is open")
  J.cross(ROAD, TOP)
  look(ROAD, { { 5, 14 }, { 10, 8 }, { 48, 9 }, { 55, 11 }, { 34, 3 }, { 30, 14 } }, "route-44")
end

local function trainers()
  for _, name in ipairs({ "wilton", "edgar", "phil", "zach", "vance", "allen", "cybil" }) do beat(ROAD, name) end
end

local function cave()
  look(TOP, { { 4, 18 }, { 9, 6 }, { 27, 6 }, { 36, 9 }, { 26, 20 }, { 36, 24 } }, "ice-path-1f")
  look(UNDER, { { 4, 16 }, { 13, 8 }, { 8, 14 }, { 19, 7 }, { 7, 27 }, { 18, 27 } }, "ice-path-b1f")
  look(EAST, { { 5, 16 }, { 5, 6 }, { 9, 9 } }, "ice-path-b2f-east")
  look(DEEP, { { 3, 8 }, { 14, 8 } }, "ice-path-b3f")
  climb(TOP, 37, 6, "up", UNDER, "down the ladder")
  climb(DEEP, 15, 8, "up", EAST, "and up the other one")
  Kit.go(TOP, 13, 17, "right")
  Kit.tap("right", 90)
  Kit.equal(Kit.where(), TOP .. " 15,17", "sliding to the wall")
  Kit.step("down")
  U.wait(90)
  Kit.check(M.Player.cellY > 18, "and down to " .. Kit.where())
end

-- By where each stretch ends; a boulder gives way at the second push.
local function walk(place, way)
  for _, row in ipairs(way) do
    for _ = 1, 24 do
      if M.Player.cellX ~= row[2] or M.Player.cellY ~= row[3] then Kit.tap(row[1], STILL) end
    end
    Kit.equal(Kit.where(), place .. " " .. row[2] .. "," .. row[3], "walking " .. row[1])
  end
end

-- In front of a boulder, that they all move from now on.
local function strong(place, x, y, way)
  M.Session.party[1].moves[1] = { id = STRENGTH, pp = 30, ppUps = 0 }
  Kit.setFlag(J.flagId("PLAIN_BADGE"))
  Kit.go(place, x, y, way)
  Kit.tap("a", 40)
  Kit.finish("a")
end

local function boulders()
  strong(UNDER, 9, 11, "right")
  walk(UNDER, { { "right", 10, 11 }, { "up", 10, 10 }, { "right", 11, 10 }, { "down", 11, 13 }, { "right", 12, 13 },
    { "down", 12, 15 }, { "left", 11, 15 }, { "up", 11, 14 }, { "right", 12, 14 }, { "up", 12, 13 },
    { "left", 7, 13 }, { "right", 9, 13 }, { "down", 9, 15 }, { "left", 6, 15 }, { "up", 6, 14 }, { "left", 5, 14 },
    { "up", 5, 12 }, { "right", 6, 12 }, { "down", 6, 13 }, { "left", 5, 13 }, { "down", 5, 14 } })
  Kit.shot("ice-boulder")
  for _ = 1, 3 do if not flag("ICE_BOULDER_3") then Kit.tap("right", STILL) end end
  U.wait(60)
  Kit.shot("ice-boulder-fell")
  Kit.check(flag("ICE_BOULDER_3") and not flag("ICE_STONE_3"), "the boulder fell to the floor below")
  if M.Map.current == UNDER then Kit.step("right") end
  Kit.waitFor(function() return M.Map.current == WEST and not M.Warp._busy end, 400)
  U.wait(90)
  Kit.shot("ice-stone")
  Kit.equal(M.Map.current, WEST, "and the player, too, at " .. Kit.where())
end

local function across()
  for number = 1, 4 do Kit.setFlag(J.flagId("ICE_STONE_" .. number), false) end
  look(WEST, { { 19, 4 }, { 10, 12 }, { 5, 13 } }, "ice-path-b2f-west")
  climb(WEST, 11, 12, "down", DEEP, "to the last floor")
  J.cross(TOP, CITY)
end

local function city()
  look(CITY, { { 18, 12 }, { 13, 23 }, { 22, 31 }, { 34, 20 }, { 6, 28 }, { 22, 26 }, { 20, 3 } }, "blackthorn")
  meets(CITY, "guard", "den-closed")
  into(CITY, 10, 33, "down", "road-45-closed")
  Kit.finish("a")
  Kit.equal(Kit.where(), CITY .. " 10,33", "back from the road to the south")
  meets(CITY, "santos", "santos")
  meets(CITY, "fan", "fan")
  J.cross(CITY, "JO_ICE_PATH_1F")
end

local function houses()
  talkTo("JO_BLACKTHORN_CENTER", 9, 5, "right", "blackthorn-center")
  talkTo("JO_BLACKTHORN_MART", 7, 6, "up", "blackthorn-mart")
  meets("JO_BLACKTHORN_DRAGON_HOUSE", "granny", "dragon-house")
  meets("JO_BLACKTHORN_DRAGON_HOUSE", "dratini", "dragon-house-dratini")
  meets("JO_BLACKTHORN_EMYS_HOUSE", "emy", "emys-house")
  climb(CITY, 9, 33, "up", DELETER, "at the MOVE DELETER's")
  U.wait(STILL)
  Kit.shot("move-deleter")
  Kit.step("up")
  for _ = 1, 3 do
    if M.Map.current == DELETER and not M.Warp._busy then Kit.step("down") end
  end
  Kit.waitFor(function() return M.Map.current == CITY and not M.Warp._busy end, 300)
  Kit.equal(Kit.where(), CITY .. " 9,33", "and out of his house")
end

local function steps()
  J.cross(CITY, GYM)
  look(GYM, { { 4, 15 }, { 1, 9 } }, "gym")
  climb(GYM, 1, 8, "up", ABOVE, "up the steps")
  beat(ABOVE, "cody")
  beat(ABOVE, "fran")
  strong(ABOVE, 2, 3, "down")
  Kit.shot("gym-boulder")
  walk(ABOVE, { { "down", 2, 4 } })
  for _ = 1, 3 do if not flag("GYM_BOULDER_2") then Kit.tap("down", STILL) end end
  Kit.check(flag("GYM_BOULDER_2") and not flag("GYM_STEP_2"), "the boulder fell into the lava")
  Kit.go(ABOVE, 2, 5, "down")
  Kit.step("down")
  Kit.waitFor(function() return M.Map.current == GYM and not M.Warp._busy end, 400)
  U.wait(60)
  Kit.shot("gym-step")
  Kit.equal(Kit.where(), GYM .. " 2,6", "down the hole after it")
  walk(GYM, { { "up", 2, 4 } })
  for number = 1, 3 do Kit.setFlag(J.flagId("GYM_STEP_" .. number), false) end
  Kit.go(GYM, 7, 6, "right")
  walk(GYM, { { "right", 9, 6 }, { "up", 9, 3 } })
  Kit.shot("gym-steps")
end

local function clair()
  for _, name in ipairs({ "mike", "paul", "lola" }) do beat(GYM, name) end
  Story.setLevel(M.Session.party[1], 100)
  beat(GYM, "clair")
  Kit.equal(var("DRAGONS"), 1, "CLAIR sends the player to the DEN")
  Kit.check(not flag("RISING_BADGE"), "and keeps the badge")
  talkTo(CITY, 20, 2, "right", "den-open")
  J.cross(CITY, CAVE)
end

local function swim(place, x, y, way)
  Kit.go(place, x, y, way)
  M.Player.surfing, M.Player.elevation, M.Player.currentElevation = true, 1, 1
  U.wait(STILL)
end

local function den()
  look(CAVE, { { 4, 5 }, { 6, 15 } }, "den-cave")
  climb(CAVE, 4, 5, "up", CAVE, "down the ladder of the den")
  J.cross(CAVE, LAKE)
  look(LAKE, { { 20, 5 }, { 10, 6 }, { 20, 24 }, { 19, 31 }, { 32, 28 }, { 34, 18 } }, "den")
  for _, name in ipairs({ "darin", "cara", "lea" }) do
    if name == "lea" then
      J.meet(LAKE, name)
      Kit.shot(name)
      Kit.tap("a", 20)
      J.win(name)
    else
      beat(LAKE, name)
    end
  end
  Kit.setFlag(J.flagId("GLACIER_BADGE"))
  M.Bag.add(M.Session.bag, require("mods.adv_across_the_sea.src.JohtoItems").numbers().ITEM_SEA_CHARM, 1)
  swim(LAKE, 10, 19, "down")
  Kit.shot("whirlpool")
  Kit.tap("a", 60)
  Kit.finish("a")
  Kit.check(flag("DEN_WHIRLPOOL_CALM"), "the whirlpool is calm")
  Kit.step("down")
  Kit.check(M.Player.cellX == 10 and M.Player.cellY >= 20, "and one swims over it, to " .. Kit.where())
  M.Player.surfing = false
end

-- What the MASTER hopes to hear.
local ANSWERS = { "b", "a", "b", "a", "b" }

local function shrine()
  J.setVar("DRAGONS", 1)
  Kit.setFlag(J.flagId("DEN_OPEN"))
  J.cross(LAKE, SHRINE)
  Kit.go(SHRINE, 5, 4, "up")
  U.wait(STILL)
  Kit.shot("shrine")
  Kit.tap("a", 60)
  for i, button in ipairs(ANSWERS) do
    Kit.press("a", M.Boxes.isOpen, 60)
    U.wait(120)
    Kit.shot("quiz-" .. i)
    Kit.tap(button, 40)
  end
  Kit.press("a", function() return Kit.wasSaid("So how did") end, 200)
  U.wait(STILL)
  Kit.shot("clair-shrine")
  Kit.press("a", function() return var("DRAGONS") == 2 end, 400)
  Kit.finish("a")
  Kit.check(flag("RISING_BADGE"), "the RISINGBADGE")
end

local function sorry()
  J.setVar("DRAGONS", 2)
  Kit.setFlag(J.flagId("CLAIR_OFF_GYM"))
  through(SHRINE, 4, 8, "down", LAKE, "out of the shrine")
  Kit.waitFor(M.Message.isOpen, 900)
  Kit.shot("clair-sorry")
  Kit.press("a", function() return var("DRAGONS") == 3 end, 400)
  Kit.finish("a")
  Kit.equal(has("ITEM_TM02"), 1, "DRAGON CLAW")
  Kit.check(not flag("CLAIR_OFF_GYM"), "CLAIR is back in her GYM")
  Kit.go(SHRINE, 5, 4, "up")
  Kit.tap("a", 60)
  Kit.finish("a")
  Kit.equal(#M.Session.party, 2, "a DRATINI")
  Kit.equal(var("DRAGONS"), 4, "of the MASTER's")
  Kit.setFlag(J.flagId("RISING_BADGE"))
  talkTo("JO_ELMS_LAB", 8, 5, "up", "elm-master-ball")
  Kit.equal(has("ITEM_MASTER_BALL"), 1, "and ELM's MASTER BALL")
end

local PARTS = { road = road, trainers = trainers, cave = cave, boulders = boulders, across = across, city = city,
  houses = houses, steps = steps, clair = clair, den = den, shrine = shrine, sorry = sorry }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("blackthorn", only and { setUp, only }
  or { setUp, road, trainers, cave, boulders, across, city, houses, steps, clair, den, shrine, sorry })
