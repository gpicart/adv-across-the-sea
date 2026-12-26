-- Route 28 and MT. SILVER by the buttons: the gate that lets a CHAMPION
-- through, the house and the CENTER, the cave with its falls and its high
-- floors, what is lost in it, and RED at the top.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/mt_silver.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, flag, look = J.Kit, J.flag, J.look
local U, M = Kit.U, Kit.M
local Story = require("tests.drivers.em_story_util")
local GATE, ROAD, FOOT = "JO_LEAGUE_GATE", "JO_ROUTE_28", "JO_MT_SILVER"
local HALL, FALLS, TOP, ROOMS = "JO_MT_SILVER_1F", "JO_MT_SILVER_2F", "JO_MT_SILVER_TOP", "JO_MT_SILVER_ROOMS"
local STILL, STRONG = 30, 100 -- frames for a picture to settle, and a level
local SURF, WATERFALL = 57, 127 -- the numbers of two moves
local HOENNS_LEAGUE, KANTOS = 0x864, 0x282C -- FLAG_SYS_GAME_CLEAR of each game
local BADGES = { "FOG_BADGE", "RISING_BADGE" }

local function setUp()
  J.begin(GATE, 8, 8)
  for _, badge in ipairs(BADGES) do Kit.setFlag(J.flagId(badge)) end
end

local function gate()
  J.talkTo(GATE, 3, 5, "left", "gate-closed")
  Kit.check(Kit.wasSaid("too dangerous"), "the way is closed")
  for _, won in ipairs({ J.flagId("CHAMPION"), HOENNS_LEAGUE, KANTOS }) do Kit.setFlag(won) end
  J.talkTo(GATE, 3, 5, "left", "gate-pass")
  Kit.check(flag("SILVER_ROAD_OPEN"), "open for the CHAMPION of the three regions")
  U.wait(STILL)
  Kit.shot("gate-open")
  J.through(GATE, 2, 5, "left", ROAD, "out to Route 28")
  U.wait(STILL)
  Kit.shot("route-28-gate")
  J.through(ROAD, 33, 8, "up", GATE, "and back")
  U.wait(STILL)
  Kit.shot("gate-again")
  J.through(GATE, 8, 9, "down", "JO_ROUTE_26", "down to Route 26")
end

local function road()
  look(ROAD, { { 33, 9 }, { 27, 11 }, { 18, 9 }, { 10, 8 }, { 7, 6 }, { 2, 14 }, { 24, 16 } }, "route-28")
  J.through(ROAD, 7, 6, "up", "JO_ROUTE_28_HOUSE", "into the house")
  U.wait(STILL)
  Kit.shot("house")
  J.meets("JO_ROUTE_28_HOUSE", "star", "star")
  Kit.check(flag("STEEL_WING_GIVEN") and J.has("ITEM_TM47") == 1, "STEEL WING, for a secret")
  J.meets("JO_ROUTE_28_HOUSE", "fearow", "fearow")
  J.cross(ROAD, FOOT)
end

local function foot()
  look(FOOT, { { 24, 20 }, { 18, 13 }, { 16, 16 }, { 28, 23 }, { 12, 25 }, { 8, 28 }, { 36, 30 }, { 16, 28 } }, "foot")
  J.through(FOOT, 24, 20, "up", "JO_MT_SILVER_CENTER", "into the CENTER")
  U.wait(STILL)
  Kit.shot("center")
  J.talkTo("JO_MT_SILVER_CENTER", 9, 5, "right", "climber")
end

-- From beside each way, into it: x, y, the step, and where it leads.
local WAYS = {
  { FOOT, 18, 12, "up", HALL }, { HALL, 9, 32, "down", FOOT }, { HALL, 15, 2, "up", FALLS },
  { FALLS, 17, 30, "down", HALL }, { FALLS, 11, 6, "up", TOP }, { TOP, 9, 32, "down", FALLS },
  { FALLS, 13, 22, "up", ROOMS }, { FALLS, 23, 4, "up", ROOMS },
  { ROOMS, 13, 2, "down", FALLS }, { ROOMS, 7, 14, "down", FALLS },
}
local function ways()
  for i, way in ipairs(WAYS) do
    J.through(way[1], way[2], way[3], way[4], way[5], ("way %d, %s to %s"):format(i, way[1], way[5]))
    U.wait(STILL)
    Kit.shot("way-" .. i)
  end
end

local function cave()
  look(FALLS, { { 18, 29 }, { 18, 21 }, { 12, 17 }, { 6, 9 }, { 11, 7 }, { 22, 5 }, { 13, 23 }, { 5, 21 }, { 8, 30 } },
    "falls")
  look(HALL, { { 9, 31 }, { 14, 28 }, { 4, 21 }, { 12, 18 }, { 12, 9 }, { 5, 3 }, { 15, 3 } }, "hall")
  look(TOP, { { 9, 31 }, { 9, 22 }, { 9, 15 } }, "top")
  look(ROOMS, { { 12, 2 }, { 7, 13 } }, "rooms")
end

local FOUND = {
  { HALL, "ball1", "SILVER_1F_MAX_ELIXIR" }, { HALL, "ball2", "SILVER_1F_PROTEIN" },
  { HALL, "ball3", "SILVER_1F_ESCAPE_ROPE" }, { HALL, "ball4", "SILVER_1F_ULTRA_BALL" },
  { FALLS, "ball1", "SILVER_2F_CALCIUM" }, { FALLS, "ball2", "SILVER_2F_ULTRA_BALL" },
  { FALLS, "ball3", "SILVER_2F_PP_UP" }, { ROOMS, "ball1", "SILVER_ROOMS_REVIVE" },
  { ROOMS, "ball2", "SILVER_ROOMS_RESTORE" },
}
local function balls()
  for _, row in ipairs(FOUND) do
    J.meet(row[1], row[2])
    Kit.tap("a", 60)
    Kit.finish("a")
    Kit.check(flag(row[3]), row[3] .. " is found")
  end
end

-- Up the two falls, each to the stairs behind it.
local function climbFall(x, y, over, name)
  Kit.go(FALLS, x, y, "up")
  M.Player.surfing, M.Player.elevation, M.Player.currentElevation = true, 1, 1
  U.wait(STILL)
  Kit.shot(name)
  Kit.tap("a", 60)
  Kit.finish("a")
  Kit.waitFor(function() return M.Player.cellY <= over end, 1200)
  U.wait(60)
  Kit.check(M.Player.cellY <= over, "up the waterfall to " .. Kit.where())
  Kit.shot(name .. "-top")
end

local function falls()
  for i, move in ipairs({ SURF, WATERFALL }) do M.Session.party[1].moves[i] = { id = move, pp = 15, ppUps = 0 } end
  climbFall(9, 30, 27, "fall")
  climbFall(20, 14, 9, "high-fall")
end

-- Up to who waits there, and beaten.  `name`: of the pictures.
local function summit(name)
  Story.setLevel(M.Session.party[1], STRONG)
  Kit.setFlag(J.flagId("RED_GONE"), false)
  Kit.go(TOP, 9, 14, "up")
  for _ = 1, 3 do Kit.step("up") end
  U.wait(STILL)
  Kit.shot(name)
  Kit.equal(Kit.where(), TOP .. " 9,11", "up the last stairs, before " .. name)
  Kit.tap("a", 60)
  Kit.shot(name .. "-speaks")
  Kit.press("a", M.Battle.isActive, 600)
  U.wait(400)
  Kit.shot(name .. "-battle")
  Story.settle(Kit.game, { limit = 30000 })
  Kit.finish("a")
  Kit.waitFor(function() return flag("RED_GONE") end, 900)
  U.wait(120)
  Kit.shot(name .. "-gone")
  Kit.check(flag("RED_GONE"), "and is not there anymore")
  Kit.step("up")
  Kit.check(M.Player.cellY <= 10, "one walks where " .. name .. " was: " .. Kit.where())
end

local function red()
  for _ = 1, 3 do M.Party.giveMonToPlayer(M.Session, 248, STRONG) end -- TYRANITAR
  summit("red")
  local own = M.Session.modData.adv_across_the_sea
  local played = own.character
  own.character = "red"
  M.Party.healAll(M.Session.party)
  summit("leaf")
  own.character = played
end

local PARTS = { gate = gate, road = road, foot = foot, ways = ways, cave = cave, balls = balls, falls = falls,
  red = red }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("mt silver", only and { setUp, only } or { setUp, gate, road, foot, ways, cave, balls, falls, red })
