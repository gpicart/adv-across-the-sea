-- From New Bark Town to the gate of the LEAGUE by the buttons: the whirlpools,
-- Route 27, the TOHJO FALLS up and down, and Route 26.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/league_road.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, beat, flag, look, meets = J.Kit, J.beat, J.flag, J.look, J.meets
local U, M = Kit.U, Kit.M
local Story = require("tests.drivers.em_story_util")
local TOWN, SHORE, ROAD, FALLS = "JO_NEW_BARK_TOWN", "JO_ROUTE_27", "JO_ROUTE_26", "JO_TOHJO_FALLS"
local GATE = "JO_LEAGUE_GATE"
local STILL, SURF, WATERFALL = 30, 57, 127 -- frames for a picture to settle, and the numbers of two moves
local BADGES = { "ZEPHYR_BADGE", "HIVE_BADGE", "PLAIN_BADGE", "FOG_BADGE", "STORM_BADGE", "MINERAL_BADGE",
  "GLACIER_BADGE", "RISING_BADGE" }

local function setUp() J.begin(TOWN, 21, 20) end

local function swimmer()
  for _, badge in ipairs(BADGES) do Kit.setFlag(J.flagId(badge)) end
  M.Session.party[1].moves[1] = { id = SURF, pp = 15, ppUps = 0 }
  M.Session.party[1].moves[2] = { id = WATERFALL, pp = 15, ppUps = 0 }
end

-- Into the water in front, or up what falls.
local function dive(name)
  Kit.tap("a", 60)
  Kit.shot(name)
  Kit.finish("a")
  U.wait(240)
end

local function sea()
  look(TOWN, { { 33, 15 } }, "new-bark-shore")
  J.talkTo(TOWN, 35, 16, "right", "whirlpool")
  swimmer()
  Kit.go(TOWN, 33, 16, "right")
  U.wait(STILL)
  dive("surf")
  Kit.check(M.Player.surfing, "swimming")
  for _ = 1, 20 do
    if Kit.busy() then Kit.finish("a") end -- PROF. ELM calls about the eighth BADGE
    if M.Map.current == TOWN then Kit.step("right") end
  end
  Kit.equal(M.Map.current, SHORE, "over the sea to " .. Kit.where())
end

local function roads()
  J.through(SHORE, 78, 12, "right", ROAD, "over the bridge to Route 26")
  J.through(ROAD, 1, 101, "left", SHORE, "and back")
  J.through(ROAD, 7, 6, "up", GATE, "into the gate")
  U.wait(STILL)
  Kit.shot("gate")
  look(SHORE, { { 5, 7 }, { 20, 13 }, { 30, 12 }, { 37, 8 }, { 50, 9 }, { 60, 9 }, { 72, 12 }, { 58, 15 } }, "route-27")
  look(ROAD, { { 8, 7 }, { 15, 19 }, { 6, 30 }, { 7, 44 }, { 11, 57 }, { 14, 64 }, { 6, 73 }, { 10, 80 }, { 10, 90 },
    { 4, 100 } }, "route-26")
  meets(SHORE, "welcome", "welcome")
end

local function falls()
  swimmer()
  look(FALLS, { { 13, 14 }, { 25, 14 } }, "tohjo-falls")
  Kit.go(FALLS, 10, 14, "left")
  dive("tohjo-surf")
  -- One step too many and the current carries them back down.
  Kit.step("up")
  Kit.shot("tohjo-foot")
  dive("tohjo-asks")
  Kit.waitFor(function() return M.Player.cellY <= 7 end, 600)
  Kit.shot("tohjo-top")
  Kit.check(M.Player.cellY <= 7, "up the waterfall to " .. Kit.where())
  Kit.finish("a")
  for _ = 1, 3 do Kit.step("up") end
  for _ = 1, 11 do Kit.step("right") end
  for _ = 1, 3 do Kit.step("down") end
  U.wait(240)
  Kit.shot("tohjo-down")
  Kit.check(M.Player.cellX >= 18 and M.Player.cellY >= 10, "and down the other to " .. Kit.where())
end

-- That way until something stops them, or past a column.  In the water one
-- step may be of two cells.
local function swim(way, column)
  for _ = 1, 40 do
    if column and M.Player.cellX <= column or not Kit.step(way) then return end
  end
end

-- What is south of the bridge: down the water on its right, and to the shore.
local function south()
  swimmer()
  Kit.go(ROAD, 12, 87, "down")
  dive("south-surf")
  swim("down")
  swim("left", 11)
  swim("down")
  swim("left", 0)
  Kit.step("left")
  swim("left")
  swim("down")
  swim("left", 63)
  Kit.shot("south-sea")
  swim("up")
  Kit.step("left")
  U.wait(60)
  Kit.shot("south-shore")
  Kit.check(M.Map.current == SHORE and not M.Player.surfing, "ashore on Route 27 at " .. Kit.where())
end

local function houses()
  J.through(SHORE, 31, 10, "up", "JO_ROUTE_27_HOUSE", "into the house of Route 27")
  meets("JO_ROUTE_27_HOUSE", "granny", "granny")
  Kit.equal(J.has("ITEM_TM37"), flag("SANDSTORM_GIVEN") and 1 or 0, "her TM, for who has a friend")
  J.through(ROAD, 14, 57, "up", "JO_ROUTE_26_HEAL_HOUSE", "into the first of Route 26")
  meets("JO_ROUTE_26_HEAL_HOUSE", "host", "host")
  J.through(ROAD, 5, 72, "up", "JO_ROUTE_26_WEEK_HOUSE", "and the second")
  J.talkTo("JO_ROUTE_26_WEEK_HOUSE", 4, 5, "up", "letter")
  for _, name in ipairs({ "LEAGUE_GATE_OPEN", unpack(BADGES) }) do Kit.setFlag(J.flagId(name), false) end
  J.talkTo(GATE, 8, 3, "up", "guard-no")
  swimmer()
  J.talkTo(GATE, 8, 3, "up", "guard-yes")
end

local function ashore()
  J.into(SHORE, 25, 9, "left", "ashore")
  Kit.finish("a")
  Kit.equal(J.var("LEAGUE_ROAD"), 1, "and he says it once")
end

-- They are strong for a POKéMON that is all alone.
local function won(place, name)
  Story.setLevel(M.Session.party[1], 100)
  beat(place, name)
end

local function east()
  for _, name in ipairs({ "blake", "brian", "gilbert", "megan", "jose", "reena" }) do won(SHORE, name) end
end

local function north()
  for _, name in ipairs({ "scott", "richard", "joyce", "gaven", "jake", "beth" }) do won(ROAD, name) end
end

local PARTS = { sea = sea, roads = roads, falls = falls, south = south,
  houses = houses, ashore = ashore, east = east, north = north }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("league road", only and { setUp, only }
  or { setUp, sea, roads, falls, south, houses, ashore, east, north })
