-- What the drivers that play the story share: it finds the way, talks, fights
-- and writes names with the buttons, over the engine's own drivers
-- (em_story_util.lua).  Only the first Pokemon is helped: it gets levels and
-- is healed, so that no battle is lost.
local U = require("tests.drivers.util")
local S = require("tests.drivers.em_story_util")

local KANTO_FLAGS, KANTO_VARS = 0x2000, 0x20000 -- where Emerald keeps Kanto's
local LONG = { limit = 40000 }
local M, said, fought = {}, {}, {}
local BOULDER, BROCK = 0x820, 1

-- `d`: the driver's own checks and pictures (S.new).
local Play = { M = M, LONG = LONG, said = said, fought = fought }
local d

function Play.start(checks)
  d = checks
  Play.load()
  Play.listen()
end

-- What has to be true to go on.
function Play.must(ok, what)
  if not d.check(ok, what) then error(what .. " (" .. tostring(S.mapNow()) .. ", " .. S.vmWhere() .. ")", 0) end
end

function Play.load()
  io.stdout:setvbuf("line") -- both copies tell as they go
  for name, path in pairs({
    Battle = "core.game3.battle", Boot = "ui.game3.boot", BootModules = "ui.game3.boot_modules",
    Bridge = "core.game3.battle_bridge", Message = "ui.game3.message", Naming = "ui.game3.naming",
    Player = "core.game3.player", SaveData = "core.SaveData", Space = "core.game3.scripting.space",
    Starter = "ui.game3.rse.starter_choose", TextIR = "core.game3.scripting.text_ir",
    Stack = "ui.game3.stack", Truck = "core.game3.truck_sequence", Clock = "ui.game3.rse.wall_clock",
  }) do M[name] = require("src." .. path) end
end

function Play.waitFor(test, frames)
  for _ = 1, frames or 2500 do
    if test() then return true end
    coroutine.yield()
  end
  return false
end

-- Everything that is said, and the names of those who fight.
function Play.listen()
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

function Play.wasSaid(text)
  for _, line in ipairs(said) do
    if line:find(text, 1, true) then return true end
  end
  return false
end

function Play.hasFought(name)
  for _, foe in ipairs(fought) do
    if foe:find(name, 1, true) then return true end
  end
  return false
end

-- A name of `letters` times the letter that is `right` steps after A.
function Play.writeName(game, right, letters)
  U.wait(40)
  for _ = 1, 10 do U.tap(game, "b") U.wait(4) end
  for _ = 1, right do U.tap(game, "right") U.wait(8) end
  for _ = 1, letters do U.tap(game, "a") U.wait(8) end
  U.tap(game, "start")
  U.wait(20)
  U.tap(game, "a")
  Play.waitFor(function() return not M.Naming.isOpen() end)
end

-- Waits for the screen of the three regions and goes `trio` steps to the right
-- on it; with `slot`, as many to one of the three.
function Play.chooseTrio(game, trio, slot, shot)
  local function asking() return M.Stack.has("across_the_sea_trio") end
  Play.must(S.settle(game, { limit = 6000, until_ = asking }), "asks for the region of the first POKéMON")
  U.wait(60)
  for _ = 1, 3 do U.tap(game, "b") U.wait(30) end
  Play.must(asking(), "and B does not close it")
  for _, steps in ipairs({ trio, slot }) do
    for _ = 1, steps do U.tap(game, "right") U.wait(30) end
    if shot then d.shot(game, shot) end
    U.tap(game, "a")
    U.wait(30)
  end
  Play.must(Play.waitFor(function() return not asking() end), "and it is chosen")
end

-- To `watch` while settling: the map that the mapmaker shows by the boat.
function Play.closeMap(game)
  return function()
    if require("src.ui.game3.rse.region_map").active() then U.tap(game, "b") end
  end
end

function Play.continue(game)
  local map, x, y, rival = S.mapNow(), M.Player.cellX, M.Player.cellY, S.session().rivalName
  Play.must(game:saveGame() ~= false, "saves on " .. map)
  game:_handleBootAction({ action = "continue" })
  U.wait(60)
  S.settle(game)
  Play.must(S.mapNow() == map and M.Player.cellX == x and M.Player.cellY == y, "and continues there")
  d.check(S.session().rivalName == rival, "with the rival's name: " .. tostring(rival))
end

function Play.strengthen()
  S.setLevel(S.session().party[1], 50)
end

function Play.talkTo(game, localId, settle)
  S.talkTo(game, S.object(localId))
  S.settle(game, settle or LONG)
end

-- `pred` and nothing going on.
function Play.untilDone(game, pred, opts)
  opts = opts or {}
  opts.limit = opts.limit or LONG.limit
  opts.until_ = function() return pred() and not S.busy() end
  return S.settle(game, opts)
end

function Play.go(game, ...)
  local chain = { ... }
  Play.must(S.travel(game, chain, { settle = LONG }), "walks to " .. tostring(chain[#chain]))
end

function Play.kantoVar(id) return M.Space.store.vars[KANTO_VARS + id] or 0 end
function Play.kantoFlag(id) return M.Space.store.flags[KANTO_FLAGS + id] == true end
function Play.reaches(game, name, value)
  Play.must(Play.untilDone(game, function() return S.var(name) >= value end), name .. " is " .. value)
end

-- From Pallet Town or a house of it.
function Play.kantoBadge(game)
  Play.go(game, "FR_PALLET_TOWN", "FR_ROUTE_1", "FR_VIRIDIAN_CITY", "FR_ROUTE_2",
    "FR_ROUTE_2_VIRIDIAN_FOREST_SOUTH_ENTRANCE", "FR_VIRIDIAN_FOREST", "FR_ROUTE_2_VIRIDIAN_FOREST_NORTH_ENTRANCE",
    "FR_ROUTE_2", "FR_PEWTER_CITY", "FR_PEWTER_CITY_GYM")
  Play.talkTo(game, BROCK)
  Play.must(Play.kantoFlag(BOULDER), "Brock gives the BOULDERBADGE")
  d.shot(game, "badge_" .. S.mapNow())
  Play.go(game, "FR_PEWTER_CITY")
  Play.continue(game)
end

-- From a neighbour of Petalburg's gym.
function Play.hoennBadge(game)
  Play.go(game, "EM_PETALBURG_CITY_GYM")
  S.talkTo(game, S.objectByScript("PetalburgCity_Gym_EventScript_Norman"))
  Play.must(Play.untilDone(game, function()
    return S.var("VAR_PETALBURG_GYM_STATE") >= 2 and S.mapNow() == "EM_PETALBURG_CITY_GYM"
  end), "Norman and Wally")
  Play.go(game, "EM_PETALBURG_CITY", "EM_ROUTE104", "EM_PETALBURG_WOODS")
  S.goTo(game, { 26, 23 }, { settle = LONG })
  Play.reaches(game, "VAR_PETALBURG_WOODS_STATE", 1)
  Play.go(game, "EM_ROUTE104", "EM_RUSTBORO_CITY", "EM_RUSTBORO_CITY_GYM")
  S.talkTo(game, S.objectByScript("RustboroCity_Gym_EventScript_Roxanne"), { settle = LONG })
  Play.must(Play.untilDone(game, function() return S.flag("FLAG_BADGE01_GET") end), "Roxanne gives the STONE BADGE")
  d.shot(game, "badge_" .. S.mapNow())
  Play.go(game, "EM_RUSTBORO_CITY")
  Play.continue(game)
end

return Play
