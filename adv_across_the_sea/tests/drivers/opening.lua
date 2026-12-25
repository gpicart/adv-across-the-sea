-- Plays each region from NEW GAME to its first badge with the buttons: the
-- choice, the professor's speech, the starter, the first rival, and the way
-- to Brock or to Roxanne.  On the way it saves and continues.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=2 tools/driver.sh adv_across_the_sea/tests/drivers/opening.lua
--
-- Copy 1 plays Kanto and copy 2 Hoenn.  gen1recomp's own drivers know how to
-- find the way, talk and fight (lib/play.lua).
local U = require("tests.drivers.util")
local S = require("tests.drivers.em_story_util")

local SHARD = tonumber((os.getenv("SHARD") or "0/2"):match("^%d+")) + 1
local Play = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_across_the_sea/tests/drivers/lib/play.lua")
local M, LONG, fought = Play.M, Play.LONG, Play.fought

local SHOTS = SHARD == 1 and "kanto_" or "hoenn_"
local d = S.new("opening " .. (SHARD == 1 and "Kanto" or "Hoenn"), os.getenv("SHOT_DIR") or "/tmp")

-- NEW GAME, a region's card, and its professor until the player can walk.
local function newGame(game, right, names)
  Play.must(Play.waitFor(function() return game.phase == "boot" and game.boot end), "the game starts")
  M.BootModules.startNewGame(M.Boot, game.boot)
  U.wait(60)
  U.tap(game, "b")
  Play.must(Play.waitFor(function() return game.boot.custom.menu and not game.boot.custom.newGame end),
    "B goes back to the menu")
  M.BootModules.startNewGame(M.Boot, game.boot)
  U.wait(60)
  if right then U.tap(game, "right") U.wait(20) end
  d.shot(game, SHOTS .. "choice")
  U.tap(game, "a")
  U.wait(80)
  U.tap(game, "a") -- the first of the region: Red or Brendan
  local written = 0
  for i = 1, 12000 do
    if game.phase == "field" then break end
    if M.Naming.isOpen() and names[written + 1] then
      written = written + 1
      Play.writeName(game, unpack(names[written]))
    elseif i % 20 == 0 then U.tap(game, "a") else coroutine.yield() end
  end
  Play.must(game.phase == "field" and written == #names, "the professor's speech ends")
  U.wait(60)
end

-- No nickname, and yes to the rest.
local function noNickname()
  local asked = false
  return function()
    if asked then return "yes" end
    asked = true
    return "no"
  end
end

-- Kanto ---------------------------------------------------------------------

local LAB_SCENE = 0x4055
local OAK, SQUIRTLE_BALL = 4, 6

local function kantoStarter(game)
  Play.must(S.mapNow() == "FR_PLAYERS_HOUSE_2F", "starts in the bedroom in Pallet")
  d.check(S.session().name == "AAA" and S.session().rivalName == "CC", "with the names as written")
  Play.go(game, "FR_PLAYERS_HOUSE_1F", "FR_PALLET_TOWN")
  S.goTo(game, { 12, 1 }, { settle = LONG })
  Play.chooseTrio(game, 0)
  Play.must(Play.untilDone(game, function() return S.mapNow() == "FR_OAKS_LAB" end), "Oak takes the player to his lab")
  d.check(Play.wasSaid("CC"), "the texts have the rival's name")
  Play.talkTo(game, SQUIRTLE_BALL, { limit = 40000, choice = function()
    return #S.session().party == 0 and "yes" or "no"
  end })
  Play.must(#S.session().party == 1 and S.session().party[1].species == 7, "SQUIRTLE is the starter")
  Play.strengthen()
end

local function kantoRival(game)
  S.goTo(game, { 6, 8 }, { settle = LONG })
  S.settle(game, LONG)
  Play.must(Play.hasFought("CC"), "the rival fights with his name: " .. table.concat(fought, ", "))
  d.check(not Play.hasFought("TERRY"), "and not with his game's own")
  Play.go(game, "FR_PALLET_TOWN")
  Play.continue(game)
end

local function kantoParcel(game)
  Play.go(game, "FR_ROUTE_1", "FR_VIRIDIAN_CITY", "FR_VIRIDIAN_CITY_MART")
  S.settle(game, LONG)
  Play.go(game, "FR_VIRIDIAN_CITY", "FR_ROUTE_1", "FR_PALLET_TOWN", "FR_OAKS_LAB")
  Play.talkTo(game, OAK)
  Play.must(Play.kantoVar(LAB_SCENE) == 6, "the parcel gets to Oak, who gives the POKéDEX")
end

-- Hoenn ---------------------------------------------------------------------

local LITTLEROOT, LAB = "EM_LITTLEROOT_TOWN", "EM_LITTLEROOT_TOWN_PROFESSOR_BIRCHS_LAB"
local HOME, NEIGHBOUR = LITTLEROOT .. "_BRENDANS_HOUSE", LITTLEROOT .. "_MAYS_HOUSE"

local function setClock(game)
  S.goTo(game, { 5, 2 }, { settle = LONG })
  S.face(game, "up")
  U.tap(game, "a")
  S.settle(game, { limit = 3000, until_ = M.Clock.isOpen })
  Play.waitFor(function()
    if M.Clock.isOpen() then U.tap(game, "a") U.wait(20) end
    return not M.Clock.isOpen()
  end, 100)
  Play.reaches(game, "VAR_LITTLEROOT_INTRO_STATE", 6)
end

local function hoennHouses(game)
  Play.must(S.mapNow() == "EM_INSIDE_OF_TRUCK", "starts in the truck")
  Play.waitFor(function() return not M.Truck.isRunning() end, 4000)
  for _ = 1, 6 do
    if S.mapNow() == "EM_INSIDE_OF_TRUCK" then S.step(game, "right") end
  end
  Play.reaches(game, "VAR_LITTLEROOT_INTRO_STATE", 4)
  Play.go(game, HOME .. "_2F")
  setClock(game)
  Play.go(game, HOME .. "_1F")
  Play.reaches(game, "VAR_LITTLEROOT_INTRO_STATE", 7)
  Play.go(game, LITTLEROOT, NEIGHBOUR .. "_1F")
  Play.reaches(game, "VAR_LITTLEROOT_HOUSES_STATE_BRENDAN", 2)
  Play.go(game, NEIGHBOUR .. "_2F")
  S.goTo(game, { 5, 3 }, { settle = LONG })
  S.face(game, "down")
  U.tap(game, "a")
  Play.reaches(game, "VAR_LITTLEROOT_TOWN_STATE", 1)
  d.check(Play.wasSaid("MAY"), "the neighbour is MAY")
end

local function hoennStarter(game)
  Play.go(game, NEIGHBOUR .. "_1F", LITTLEROOT)
  S.goTo(game, { 11, 1 }, { settle = LONG })
  Play.reaches(game, "VAR_LITTLEROOT_TOWN_STATE", 2)
  S.exitTo(game, "EM_ROUTE101", { settle = LONG })
  for _ = 1, 4 do
    if S.var("VAR_ROUTE101_STATE") < 1 then S.step(game, "up") S.settle(game, LONG) end
  end
  Play.reaches(game, "VAR_ROUTE101_STATE", 2)
  S.goTo(game, { 7, 15 }, { settle = LONG })
  S.face(game, "up")
  U.tap(game, "a")
  Play.chooseTrio(game, 0)
  S.settle(game, { limit = 3000, until_ = M.Starter.isOpen })
  Play.waitFor(function()
    if not M.Battle.isActive() then U.tap(game, "a") U.wait(20) end
    return M.Battle.isActive()
  end, 200)
  Play.must(Play.untilDone(game, function() return S.var("VAR_BIRCH_LAB_STATE") == 3 end, { choice = noNickname() }),
    "Birch gives the starter")
  Play.strengthen()
end

local function hoennRival(game)
  Play.go(game, LITTLEROOT, "EM_ROUTE101", "EM_OLDALE_TOWN", "EM_ROUTE103")
  S.talkTo(game, S.objectByScript("Route103_EventScript_Rival"))
  Play.must(Play.untilDone(game, function() return S.flag("FLAG_DEFEATED_RIVAL_ROUTE103") end),
    "MAY loses on Route 103")
  d.check(Play.hasFought("MAY"), "with her own name: " .. table.concat(fought, ", "))
  Play.go(game, "EM_OLDALE_TOWN", "EM_ROUTE101", LITTLEROOT, LAB)
  Play.reaches(game, "VAR_BIRCH_LAB_STATE", 5)
  Play.go(game, LITTLEROOT)
  Play.continue(game)
end

local function hoennBadge(game)
  Play.go(game, "EM_ROUTE101", "EM_OLDALE_TOWN", "EM_ROUTE102", "EM_PETALBURG_CITY")
  Play.hoennBadge(game)
end

local REGIONS = {
  { right = false, names = { { 0, 3 }, { 2, 2 } }, kantoStarter, kantoRival, kantoParcel, Play.kantoBadge },
  { right = true, names = { { 0, 3 } }, hoennHouses, hoennStarter, hoennRival, hoennBadge },
}

return function(game)
  local region = REGIONS[SHARD]
  if not region then os.exit(0) end
  Play.start(d)
  local ok, why = xpcall(function()
    newGame(game, region.right, region.names)
    for _, part in ipairs(region) do part(game) end
  end, function(e) return type(e) == "string" and e:find("%(") and e or debug.traceback(e) end)
  if not ok then d.check(false, why) d.shot(game, SHOTS .. "failed") end
  d.finish()
end
