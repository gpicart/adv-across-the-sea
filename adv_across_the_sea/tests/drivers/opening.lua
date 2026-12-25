-- Plays each region from NEW GAME to its first badge with the buttons: the
-- choice, the professor's speech, the starter, the first rival, and the way
-- to Brock or to Roxanne.  On the way it saves and continues.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=2 tools/driver.sh adv_across_the_sea/tests/drivers/opening.lua
--
-- Copy 1 plays Kanto and copy 2 Hoenn.  gen1recomp's own drivers know how to
-- find the way, talk and fight (em_story_util.lua).  Only the starter is
-- helped: it gets levels and is healed, so that no battle is lost.
local U = require("tests.drivers.util")
local S = require("tests.drivers.em_story_util")

local SHARD = tonumber((os.getenv("SHARD") or "0/2"):match("^%d+")) + 1
local KANTO_FLAGS, KANTO_VARS = 0x2000, 0x20000 -- where Emerald keeps Kanto's
local LONG = { limit = 40000 }
local M, said, fought = {}, {}, {}

local SHOTS = SHARD == 1 and "kanto_" or "hoenn_"
local d = S.new("opening " .. (SHARD == 1 and "Kanto" or "Hoenn"), os.getenv("SHOT_DIR") or "/tmp")

-- What has to be true to go on.
local function must(ok, what)
  if not d.check(ok, what) then error(what .. " (" .. tostring(S.mapNow()) .. ", " .. S.vmWhere() .. ")", 0) end
end

local function load()
  io.stdout:setvbuf("line") -- both copies tell as they go
  for name, path in pairs({
    Battle = "core.game3.battle", Boot = "ui.game3.boot", BootModules = "ui.game3.boot_modules",
    Bridge = "core.game3.battle_bridge", Message = "ui.game3.message", Naming = "ui.game3.naming",
    Player = "core.game3.player", SaveData = "core.SaveData", Space = "core.game3.scripting.space",
    Starter = "ui.game3.rse.starter_choose", TextIR = "core.game3.scripting.text_ir",
    Truck = "core.game3.truck_sequence", Clock = "ui.game3.rse.wall_clock",
  }) do M[name] = require("src." .. path) end
end

local function waitFor(test, frames)
  for _ = 1, frames or 2500 do
    if test() then return true end
    coroutine.yield()
  end
  return false
end

-- Everything that is said, and the names of those who fight.
local function listen()
  local show, start = M.Message.show, M.Bridge.start
  function M.Message.show(text, ...)
    said[#said + 1] = type(text) == "table" and M.TextIR.toAscii(text, {}) or tostring(text)
    return show(text, ...)
  end
  function M.Bridge.start(mod, game, foe, opts, ...)
    fought[#fought + 1] = tostring(foe and foe.trainerName)
    S.healParty() -- the power points too: without them it hurts itself
    return start(mod, game, foe, opts, ...)
  end
end

local function wasSaid(text)
  for _, line in ipairs(said) do
    if line:find(text, 1, true) then return true end
  end
  return false
end

local function hasFought(name)
  for _, foe in ipairs(fought) do
    if foe:find(name, 1, true) then return true end
  end
  return false
end

-- A name of `letters` times the letter that is `right` steps after A.
local function writeName(game, right, letters)
  U.wait(40)
  for _ = 1, 10 do U.tap(game, "b") U.wait(4) end
  for _ = 1, right do U.tap(game, "right") U.wait(8) end
  for _ = 1, letters do U.tap(game, "a") U.wait(8) end
  U.tap(game, "start")
  U.wait(20)
  U.tap(game, "a")
  waitFor(function() return not M.Naming.isOpen() end)
end

-- NEW GAME, a region's card, and its professor until the player can walk.
local function newGame(game, right, names)
  must(waitFor(function() return game.phase == "boot" and game.boot end), "the game starts")
  M.BootModules.startNewGame(M.Boot, game.boot)
  U.wait(60)
  U.tap(game, "b")
  must(waitFor(function() return game.boot.custom.menu and not game.boot.custom.newGame end), "B goes back to the menu")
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
      writeName(game, unpack(names[written]))
    elseif i % 20 == 0 then U.tap(game, "a") else coroutine.yield() end
  end
  must(game.phase == "field" and written == #names, "the professor's speech ends")
  U.wait(60)
end

local function continue(game)
  local map, x, y, rival = S.mapNow(), M.Player.cellX, M.Player.cellY, S.session().rivalName
  must(game:saveGame() ~= false, "saves on " .. map)
  game:_handleBootAction({ action = "continue" })
  U.wait(60)
  S.settle(game)
  must(S.mapNow() == map and M.Player.cellX == x and M.Player.cellY == y, "and continues there")
  d.check(S.session().rivalName == rival, "with the rival's name: " .. tostring(rival))
end

local function strengthen()
  S.setLevel(S.session().party[1], 50)
end

local function talkTo(game, localId, settle)
  S.talkTo(game, S.object(localId))
  S.settle(game, settle or LONG)
end

-- `pred` and nothing going on.
local function untilDone(game, pred, opts)
  opts = opts or {}
  opts.limit = opts.limit or LONG.limit
  opts.until_ = function() return pred() and not S.busy() end
  return S.settle(game, opts)
end

local function go(game, ...)
  local chain = { ... }
  must(S.travel(game, chain, { settle = LONG }), "walks to " .. tostring(chain[#chain]))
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

local function kantoVar(id) return M.Space.store.vars[KANTO_VARS + id] or 0 end
local function kantoFlag(id) return M.Space.store.flags[KANTO_FLAGS + id] == true end
local LAB_SCENE, BOULDER = 0x4055, 0x820
local OAK, SQUIRTLE_BALL, BROCK = 4, 6, 1

local function kantoStarter(game)
  must(S.mapNow() == "FR_PLAYERS_HOUSE_2F", "starts in the bedroom in Pallet")
  d.check(S.session().name == "AAA" and S.session().rivalName == "CC", "with the names as written")
  go(game, "FR_PLAYERS_HOUSE_1F", "FR_PALLET_TOWN")
  S.goTo(game, { 12, 1 }, { settle = LONG })
  must(untilDone(game, function() return S.mapNow() == "FR_OAKS_LAB" end), "Oak takes the player to his lab")
  d.check(wasSaid("CC"), "the texts have the rival's name")
  talkTo(game, SQUIRTLE_BALL, { limit = 40000, choice = function()
    return #S.session().party == 0 and "yes" or "no"
  end })
  must(#S.session().party == 1 and S.session().party[1].species == 7, "SQUIRTLE is the starter")
  strengthen()
end

local function kantoRival(game)
  S.goTo(game, { 6, 8 }, { settle = LONG })
  S.settle(game, LONG)
  must(hasFought("CC"), "the rival fights with his name: " .. table.concat(fought, ", "))
  d.check(not hasFought("TERRY"), "and not with his game's own")
  go(game, "FR_PALLET_TOWN")
  continue(game)
end

local function kantoParcel(game)
  go(game, "FR_ROUTE_1", "FR_VIRIDIAN_CITY", "FR_VIRIDIAN_CITY_MART")
  S.settle(game, LONG)
  go(game, "FR_VIRIDIAN_CITY", "FR_ROUTE_1", "FR_PALLET_TOWN", "FR_OAKS_LAB")
  talkTo(game, OAK)
  must(kantoVar(LAB_SCENE) == 6, "the parcel gets to Oak, who gives the POKéDEX")
end

local function kantoBadge(game)
  go(game, "FR_PALLET_TOWN", "FR_ROUTE_1", "FR_VIRIDIAN_CITY", "FR_ROUTE_2",
    "FR_ROUTE_2_VIRIDIAN_FOREST_SOUTH_ENTRANCE", "FR_VIRIDIAN_FOREST", "FR_ROUTE_2_VIRIDIAN_FOREST_NORTH_ENTRANCE",
    "FR_ROUTE_2", "FR_PEWTER_CITY", "FR_PEWTER_CITY_GYM")
  talkTo(game, BROCK)
  must(kantoFlag(BOULDER), "Brock gives the BOULDERBADGE")
  d.shot(game, SHOTS .. "badge")
  go(game, "FR_PEWTER_CITY")
  continue(game)
end

-- Hoenn ---------------------------------------------------------------------

local LITTLEROOT, LAB = "EM_LITTLEROOT_TOWN", "EM_LITTLEROOT_TOWN_PROFESSOR_BIRCHS_LAB"
local HOME, NEIGHBOUR = LITTLEROOT .. "_BRENDANS_HOUSE", LITTLEROOT .. "_MAYS_HOUSE"

local function reaches(game, name, value)
  must(untilDone(game, function() return S.var(name) >= value end), name .. " is " .. value)
end

local function setClock(game)
  S.goTo(game, { 5, 2 }, { settle = LONG })
  S.face(game, "up")
  U.tap(game, "a")
  S.settle(game, { limit = 3000, until_ = M.Clock.isOpen })
  waitFor(function()
    if M.Clock.isOpen() then U.tap(game, "a") U.wait(20) end
    return not M.Clock.isOpen()
  end, 100)
  reaches(game, "VAR_LITTLEROOT_INTRO_STATE", 6)
end

local function hoennHouses(game)
  must(S.mapNow() == "EM_INSIDE_OF_TRUCK", "starts in the truck")
  waitFor(function() return not M.Truck.isRunning() end, 4000)
  for _ = 1, 6 do
    if S.mapNow() == "EM_INSIDE_OF_TRUCK" then S.step(game, "right") end
  end
  reaches(game, "VAR_LITTLEROOT_INTRO_STATE", 4)
  go(game, HOME .. "_2F")
  setClock(game)
  go(game, HOME .. "_1F")
  reaches(game, "VAR_LITTLEROOT_INTRO_STATE", 7)
  go(game, LITTLEROOT, NEIGHBOUR .. "_1F")
  reaches(game, "VAR_LITTLEROOT_HOUSES_STATE_BRENDAN", 2)
  go(game, NEIGHBOUR .. "_2F")
  S.goTo(game, { 5, 3 }, { settle = LONG })
  S.face(game, "down")
  U.tap(game, "a")
  reaches(game, "VAR_LITTLEROOT_TOWN_STATE", 1)
  d.check(wasSaid("MAY"), "the neighbour is MAY")
end

local function hoennStarter(game)
  go(game, NEIGHBOUR .. "_1F", LITTLEROOT)
  S.goTo(game, { 11, 1 }, { settle = LONG })
  reaches(game, "VAR_LITTLEROOT_TOWN_STATE", 2)
  S.exitTo(game, "EM_ROUTE101", { settle = LONG })
  for _ = 1, 4 do
    if S.var("VAR_ROUTE101_STATE") < 1 then S.step(game, "up") S.settle(game, LONG) end
  end
  reaches(game, "VAR_ROUTE101_STATE", 2)
  S.goTo(game, { 7, 15 }, { settle = LONG })
  S.face(game, "up")
  U.tap(game, "a")
  S.settle(game, { limit = 3000, until_ = M.Starter.isOpen })
  waitFor(function()
    if not M.Battle.isActive() then U.tap(game, "a") U.wait(20) end
    return M.Battle.isActive()
  end, 200)
  must(untilDone(game, function() return S.var("VAR_BIRCH_LAB_STATE") == 3 end, { choice = noNickname() }),
    "Birch gives the starter")
  strengthen()
end

local function hoennRival(game)
  go(game, LITTLEROOT, "EM_ROUTE101", "EM_OLDALE_TOWN", "EM_ROUTE103")
  S.talkTo(game, S.objectByScript("Route103_EventScript_Rival"))
  must(untilDone(game, function() return S.flag("FLAG_DEFEATED_RIVAL_ROUTE103") end), "MAY loses on Route 103")
  d.check(hasFought("MAY"), "with her own name: " .. table.concat(fought, ", "))
  go(game, "EM_OLDALE_TOWN", "EM_ROUTE101", LITTLEROOT, LAB)
  reaches(game, "VAR_BIRCH_LAB_STATE", 5)
  go(game, LITTLEROOT)
  continue(game)
end

local function hoennBadge(game)
  go(game, "EM_ROUTE101", "EM_OLDALE_TOWN", "EM_ROUTE102", "EM_PETALBURG_CITY", "EM_PETALBURG_CITY_GYM")
  S.talkTo(game, S.objectByScript("PetalburgCity_Gym_EventScript_Norman"))
  must(untilDone(game, function()
    return S.var("VAR_PETALBURG_GYM_STATE") >= 2 and S.mapNow() == "EM_PETALBURG_CITY_GYM"
  end), "Norman and Wally")
  go(game, "EM_PETALBURG_CITY", "EM_ROUTE104", "EM_PETALBURG_WOODS")
  S.goTo(game, { 26, 23 }, { settle = LONG })
  reaches(game, "VAR_PETALBURG_WOODS_STATE", 1)
  go(game, "EM_ROUTE104", "EM_RUSTBORO_CITY", "EM_RUSTBORO_CITY_GYM")
  S.talkTo(game, S.objectByScript("RustboroCity_Gym_EventScript_Roxanne"), { settle = LONG })
  must(untilDone(game, function() return S.flag("FLAG_BADGE01_GET") end), "Roxanne gives the STONE BADGE")
  d.shot(game, SHOTS .. "badge")
  go(game, "EM_RUSTBORO_CITY")
  continue(game)
end

local REGIONS = {
  { right = false, names = { { 0, 3 }, { 2, 2 } }, kantoStarter, kantoRival, kantoParcel, kantoBadge },
  { right = true, names = { { 0, 3 } }, hoennHouses, hoennStarter, hoennRival, hoennBadge },
}

return function(game)
  local region = REGIONS[SHARD]
  if not region then os.exit(0) end
  load()
  listen()
  local ok, why = xpcall(function()
    newGame(game, region.right, region.names)
    for _, part in ipairs(region) do part(game) end
  end, function(e) return type(e) == "string" and e:find("%(") and e or debug.traceback(e) end)
  if not ok then d.check(false, why) d.shot(game, SHOTS .. "failed") end
  d.finish()
end
