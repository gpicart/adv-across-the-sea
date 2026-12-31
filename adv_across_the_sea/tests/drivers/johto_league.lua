-- The LEAGUE of Johto by the buttons: its gate, VICTORY ROAD, INDIGO PLATEAU,
-- the ELITE FOUR, LANCE and the Hall of Fame, and losing on the way.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/johto_league.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Songs = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "lib/songs.lua")
local Kit, flag, look = J.Kit, J.flag, J.look
local U, M = Kit.U, Kit.M
local Story = require("tests.drivers.em_story_util")
M.HallOfFame = require("src.ui.game3.hall_of_fame")
local GATE, CAVE, PLATEAU, CENTER = "JO_LEAGUE_GATE", "JO_VICTORY_ROAD", "JO_LEAGUE_PLATEAU", "JO_LEAGUE_CENTER"
local LANCES, HALL, HOME = "JO_LANCES_ROOM", "JO_LEAGUE_HALL", "JO_NEW_BARK_TOWN"
local STILL, STRONG, WEAK = 30, 100, 3 -- frames for a picture to settle, and levels
local SECOND, WEAKLING = 248, 129 -- TYRANITAR, for who takes the first one down with them, and MAGIKARP
local BADGES = { "ZEPHYR_BADGE", "HIVE_BADGE", "PLAIN_BADGE", "FOG_BADGE", "STORM_BADGE", "MINERAL_BADGE",
  "GLACIER_BADGE", "RISING_BADGE" }
local ROOMS = {
  { "JO_WILLS_ROOM", "will" }, { "JO_KOGAS_ROOM", "koga" }, { "JO_BRUNOS_ROOM", "bruno" },
  { "JO_KARENS_ROOM", "karen" },
}

local function setUp()
  J.begin(GATE, 8, 8)
  Songs.listen()
  for _, badge in ipairs(BADGES) do Kit.setFlag(J.flagId(badge)) end
end

local function arrives(place, name)
  Kit.waitFor(function() return M.Map.current == place and not M.Warp._busy end, 900)
  Kit.equal(M.Map.current, place, name)
end

local function gate()
  J.talkTo(GATE, 8, 3, "up", "gate-guard")
  U.wait(STILL)
  Kit.shot("gate-open")
  J.through(GATE, 8, 2, "up", CAVE, "through the gate to VICTORY ROAD")
  J.through(CAVE, 11, 64, "down", GATE, "and back")
  Kit.shot("gate-again")
end

local function cave()
  look(CAVE, { { 11, 62 }, { 6, 54 }, { 15, 48 }, { 5, 40 }, { 15, 31 }, { 6, 26 }, { 15, 18 }, { 6, 9 }, { 15, 8 } },
    "victory-road")
end

local function silver()
  J.into(CAVE, 15, 7, "up", "silver")
  J.win("silver5")
  Kit.waitFor(function() return J.var("VICTORY_ROAD") == 1 end, 900)
  Kit.equal(J.var("VICTORY_ROAD"), 1, "SILVER was fought")
  J.through(CAVE, 15, 4, "up", PLATEAU, "out to the plateau")
end

local function plateau()
  look(PLATEAU, { { 11, 17 }, { 11, 9 } }, "plateau")
  J.through(PLATEAU, 11, 18, "down", CAVE, "back into VICTORY ROAD")
  J.through(PLATEAU, 11, 7, "up", CENTER, "into the CENTER")
  U.wait(STILL)
  Kit.shot("center")
  J.talkTo(CENTER, 13, 12, "up", "nurse")
  J.talkTo(CENTER, 5, 5, "right", "cooltrainer")
  for name, at in pairs({ clerk = { 2, 7, "left" }, teleporter = { 17, 15, "up" } }) do
    Kit.go(CENTER, unpack(at))
    Kit.tap("a", 60)
    Kit.shot(name)
    Kit.finish("b")
  end
  Kit.equal(M.Map.current, CENTER, "staying, at")
  J.through(CENTER, 11, 15, "down", PLATEAU, "and out of it")
end

-- In a room, once the way back is closed.
local function shut(number, name)
  Kit.waitFor(function() return J.var("LEAGUE_ROOM") == number end, 900)
  U.wait(STILL)
  Kit.shot(name .. "-room")
  Kit.equal(J.var("LEAGUE_ROOM"), number, "in the room of " .. name)
end

local function climb(times) for _ = 1, times do Kit.step("up") end end

local function challenge(name)
  Story.setLevel(M.Session.party[1], STRONG)
  Kit.press("right", function() return M.Player.cellX == 5 end, 4)
  climb(5)
  Kit.tap("a", 60)
  Kit.shot(name)
end

-- Past who lost, and out by the door behind them.
local function goOn(to, name)
  U.wait(STILL)
  Kit.shot(name .. "-open")
  Kit.press("left", function() return M.Player.cellX == 4 end, 4)
  climb(6)
  arrives(to, "after " .. name)
end

local function enter()
  Kit.go(CENTER, 4, 2, "up")
  Kit.step("up")
  arrives(ROOMS[1][1], "into the first room")
end

local function four()
  M.Party.giveMonToPlayer(M.Session, SECOND, STRONG)
  enter()
  for number, room in ipairs(ROOMS) do
    shut(number, room[2])
    challenge(room[2])
    J.win(room[2])
    Kit.check(flag(room[2]:upper() .. "_BEATEN"), room[2] .. " is beaten")
    goOn(ROOMS[number + 1] and ROOMS[number + 1][1] or LANCES, room[2])
  end
  shut(5, "lance")
end

local function champion()
  Kit.go(LANCES, 5, 23, "up")
  J.setVar("LEAGUE_ROOM", 4)
  Kit.go(LANCES, 5, 23, "up")
  shut(5, "lance")
  Story.setLevel(M.Session.party[1], STRONG)
  climb(13)
  Kit.waitFor(M.Message.isOpen, 900)
  U.wait(STILL)
  Kit.shot("lance")
  Kit.press("a", M.Battle.isActive, 300)
  U.wait(150)
  Kit.shot("lance-battle")
  M.Bridge.finishPending("win") -- by the buttons, in `four`
  Kit.waitFor(function() return not M.Battle.isActive() end, 900)
  local isGone, finale = false, nil
  for scene = 1, 14 do
    Kit.waitFor(function() return M.Message.isOpen() or M.Map.current ~= LANCES end, 900)
    if M.Map.current ~= LANCES then break end
    U.wait(STILL)
    Kit.shot("witness-" .. scene)
    if Kit.wasSaid("PROF. OAK: Ah") then finale = finale or Songs.current() end
    Kit.tap("a", 40)
  end
  Kit.press("a", function()
    isGone = isGone or M.Map.current == LANCES and not M.Player.isVisible()
    return M.Map.current == HALL
  end, 400)
  arrives(HALL, "LANCE leads the way")
  Kit.check(isGone, "and the player goes out after him")
  Kit.check(M.Player.isVisible() and finale and Songs.current() == finale, "to the song of the end, since PROF. OAK")
  Kit.waitFor(M.Message.isOpen, 1800)
  U.wait(STILL)
  Kit.shot("hall")
  Kit.press("a", M.HallOfFame.isOpen, 400)
  U.wait(400)
  Kit.shot("hall-of-fame")
  Kit.check(M.Map.current == HALL and Songs.current() == finale, "it goes on under the Hall of Fame")
  Kit.press("a", function() return not M.HallOfFame.isOpen() end, 4000)
  arrives(HOME, "home again")
  Kit.waitFor(function() return not M.Space.vm:isRunning() end, 600)
  Kit.shot("home")
  Kit.check(Songs.isTheMaps(), "with the song of home")
  Kit.check(flag("CHAMPION"), "CHAMPION of Johto")
  local stamps = M.Session.modData.adv_across_the_sea.leagues or {}
  local wins = M.Session.modData.adv_across_the_sea.wins or {}
  Kit.equal(#wins .. " " .. (wins[1] or {}).number .. (wins[1] or {}).region, "1 1johto", "written for the poster")
  Kit.check(stamps.johto and not stamps.hoenn, "with its stamp on the passport")
  Kit.check(not Kit.flag(M.Constants.of("emerald").flags.byName.FLAG_SYS_GAME_CLEAR), "and not of Hoenn")
  Kit.check(not flag("WILL_BEATEN") and flag("WILL_WAITS") and J.var("LEAGUE_ROOM") == 0, "they all wait again")
end

local function losing()
  Kit.go(CENTER, 4, 2, "up")
  U.wait(STILL)
  enter()
  shut(1, "will-again")
  for i = #M.Session.party, 2, -1 do table.remove(M.Session.party, i) end
  M.Party.giveMonToPlayer(M.Session, WEAKLING, WEAK)
  table.remove(M.Session.party, 1)
  climb(5)
  Kit.press("a", M.Battle.isActive, 300)
  Kit.press("a", function() return not M.Battle.isActive() end, 8000)
  arrives(CENTER, "losing leads back to the CENTER")
  Kit.finish("a")
  U.wait(STILL)
  Kit.shot("lost")
  Kit.equal(J.var("LEAGUE_ROOM"), 0, "it begins again")
  Kit.check(flag("WILL_WAITS"), "WILL waits")
end

local PARTS = { gate = gate, cave = cave, silver = silver, plateau = plateau, four = four, champion = champion,
  losing = losing }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("johto_league", only and { setUp, only }
  or { setUp, gate, cave, silver, plateau, four, champion, losing })
