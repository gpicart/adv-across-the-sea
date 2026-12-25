-- One save for both regions: saves in several places of Kanto and Hoenn,
-- closes the game and continues, each time in a new process; then loses and
-- wakes up, resting in one region and in the other.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/saves.lua
--
-- The driver ends with AGAIN and tools/driver.sh starts it again: which part
-- is next is kept in the save itself.  FIRST=<n> starts after place n (99:
-- only the losses).
local U = require("tests.drivers.util")

local AGAIN = 75
local KANTO_FLAGS, KANTO_VARS = 0x2000, 0x20000 -- where Emerald keeps Kanto's
local BOULDER, LORELEI, LEAGUE_SCENE = KANTO_FLAGS + 0x820, KANTO_FLAGS + 0x4B8, KANTO_VARS + 0x4068
local STONE, SIDNEY = 0x867, 0x4FB -- Hoenn's first badge and first of its Elite Four
local POTION = 13
local KANTO_HEALS = 1000

-- Where it is saved.  `as` is how the player stands there; `rests`: the map
-- makes itself the place to wake up.
local PLACES = {
  { map = "FR_PALLET_TOWN", x = 6, y = 8, facing = "left" },
  { map = "EM_LITTLEROOT_TOWN", x = 10, y = 10, facing = "right" },
  { map = "FR_MT_MOON_1F", x = 18, y = 36, facing = "up" },
  { map = "FR_ROUTE_1", x = 12, y = 20, facing = "up", as = "biking" },
  { map = "FR_PALLET_TOWN", x = 9, y = 18, facing = "down", as = "surfing" },
  { map = "FR_TWO_ISLAND_POKEMON_CENTER_1F", x = 7, y = 5, facing = "up", rests = true },
  { map = "EM_PETALBURG_CITY", x = 20, y = 17, facing = "down" },
}

-- Where the player last rested and loses.
local LOSSES = {
  { heal = KANTO_HEALS + 1, at = "FR_ROUTE_1", x = 12, y = 20, wakes = "FR_PLAYERS_HOUSE_1F", battle = true },
  { heal = KANTO_HEALS + 3, at = "FR_ROUTE_3", x = 17, y = 7, wakes = "FR_PEWTER_CITY_POKEMON_CENTER_1F" },
  { heal = KANTO_HEALS + 10, at = "FR_POKEMON_LEAGUE_BRUNOS_ROOM", x = 6, y = 8,
    wakes = "FR_INDIGO_PLATEAU_POKEMON_CENTER_1F" },
  { heal = 3, at = "EM_ROUTE_102", x = 30, y = 8, wakes = "EM_PETALBURG_CITY", battle = true },
  { heal = 3, at = "FR_ROUTE_1", x = 12, y = 20, wakes = "EM_PETALBURG_CITY" },
}

local M, session = {}, nil

local function check(ok, what)
  if not ok then session.modData.saves.failures = session.modData.saves.failures + 1 end
  print("[saves]", ok and "ok  " or "FAIL", what)
end

local function waitFor(test, frames)
  for _ = 1, frames or 900 do
    if test() then return true end
    coroutine.yield()
  end
  return false
end

local function load()
  for name, path in pairs({
    Bag = "core.game3.bag", Bridge = "core.game3.battle_bridge", Field = "core.game3.field",
    Heals = "core.game3.heal_locations", Map = "core.game3.map", Message = "ui.game3.message",
    Party = "core.game3.party", Player = "core.game3.player", Runtime = "core.game3.runtime",
    Rush = "ui.game3.whiteout_rush", SaveData = "core.SaveData", Space = "core.game3.scripting.space",
    Warp = "core.game3.warp",
  }) do M[name] = require("src." .. path) end
end

local function enter(game, action)
  game:_handleBootAction(action)
  assert(waitFor(function() return M.Runtime.getSession() and game.phase == "field" end, 2500), "no field")
  U.wait(60)
  session = M.Runtime.getSession()
end

local function go(game, id, x, y, facing)
  waitFor(function() return not M.Warp._busy end)
  M.Warp.request(M.Runtime._mod, game, id, x, y, facing or "down")
  U.wait(20)
  waitFor(function() return not M.Warp._busy and M.Map.current == id end)
  U.wait(60)
end

local function saveAndClose(game)
  M.Party.healAll(session.party)
  local saved = game:saveGame()
  if saved == false then check(false, "the game saves") end
  os.exit(AGAIN)
end

local function prepare(game)
  enter(game, { action = "new_game", name = "MAY", gender = 1 })
  M.Party.giveMon(session, 25, 40)
  M.Bag.add(session.bag, POTION, 3)
  local store = M.Space.store
  store.flags[BOULDER], store.flags[STONE] = true, true
  store.vars[KANTO_VARS + 0x4055] = 6
  session.modData.saves = { part = tonumber(os.getenv("FIRST")) or 0, failures = 0 }
end

-- Goes to the next place and leaves the game there.
local function leaveAt(game, place)
  go(game, place.map, place.x, place.y, place.facing)
  M.Player.biking = place.as == "biking"
  M.Player.surfing = place.as == "surfing"
  M.Heals.applyToSession(session, KANTO_HEALS + 3)
end

local function describe()
  local as = M.Player.surfing and "surfing" or M.Player.biking and "biking" or "on foot"
  return ("%s %s,%s %s %s"):format(M.Map.current, M.Player.cellX, M.Player.cellY, M.Player.facing, as)
end

local function checkPlace(place)
  local want = ("%s %s,%s %s %s"):format(place.map, place.x, place.y, place.facing, place.as or "on foot")
  check(describe() == want, "continues at " .. want .. (describe() == want and "" or "; it is " .. describe()))
  local flags, vars = M.Space.store.flags, M.Space.store.vars
  check(flags[BOULDER] and flags[STONE] and vars[KANTO_VARS + 0x4055] == 6, "with both regions' badges and story")
  check(M.Bag.get(session.bag, POTION) == 3 and #session.party == 1, "the same bag and Pokemon")
  local nurse = place.rests and place.map or "FR_PEWTER_CITY_POKEMON_CENTER_1F"
  check(session.healMap == nurse, "and will wake up at " .. tostring(session.healMap))
end

local function walkOneStep(game)
  local x, y = M.Player.cellX, M.Player.cellY
  local moved = false
  for _, dir in ipairs({ "up", "down", "left", "right" }) do
    moved = moved or waitFor(function()
      U.hold(game, dir, 1)
      return M.Player.cellX ~= x or M.Player.cellY ~= y
    end, 40)
  end
  waitFor(function() return not M.Warp._busy end)
  U.wait(60)
  check(moved, "and can walk")
end

local function loseBattle(game, wakes)
  local mon = session.party[1]
  mon.hp = 1
  M.Bridge.start(M.Runtime._mod, game, { species = 6, level = 90 }, { wild = true })
  return waitFor(function()
    U.tap(game, "a")
    return M.Map.current == wakes
  end, 4000)
end

-- `healer`: someone still has to talk.
local function talkUntilFree(game, said, healer)
  return waitFor(function()
    if M.Rush.isActive() and not said[1] then said[1] = M.Rush.text() end
    if M.Message.isOpen() then said[2] = true end
    if (said[2] or not healer) and not M.Rush.isActive() and not M.Space.vm:isRunning() and not M.Message.isOpen()
      and not M.Field.isLocked() then return true end
    U.tap(game, "a")
    return false
  end, 1500)
end

local function lose(game, loss)
  local kanto = loss.heal > KANTO_HEALS
  go(game, loss.at, loss.x, loss.y)
  local store = M.Space.store
  store.flags[LORELEI], store.flags[SIDNEY], store.vars[LEAGUE_SCENE] = true, true, 2
  M.Heals.applyToSession(session, loss.heal)
  session.healHealerLocalId = nil -- as after continuing
  if loss.battle then loseBattle(game, loss.wakes) else
    session.party[1].hp = 0
    M.Bridge._whiteoutHook()
  end
  local said = {}
  waitFor(function() return M.Rush.isActive() end, 10)
  local free = talkUntilFree(game, said, kanto)
  store = M.Space.store
  check(M.Map.current == loss.wakes, ("loses at %s and wakes up at %s"):format(loss.at, M.Map.current))
  check(free and session.party[1].hp > 1, "with the Pokemon healed, free to walk")
  check((said[1] ~= nil) == kanto, "told as in its own game: " .. tostring(said[1]))
  if kanto then check(said[2], "and the healer talks") end
  check(not store.flags[LORELEI] and not store.flags[SIDNEY] and store.vars[LEAGUE_SCENE] == 0,
    "both Leagues start again")
  check(store.flags[BOULDER] and store.flags[STONE], "the badges stay")
end

local function next(game)
  local progress = session.modData.saves
  local part = progress.part
  if part > 0 and part <= #PLACES then
    checkPlace(PLACES[part])
    walkOneStep(game)
  end
  progress.part = part + 1
  if PLACES[part + 1] then
    leaveAt(game, PLACES[part + 1])
    saveAndClose(game)
  end
  for _, loss in ipairs(LOSSES) do lose(game, loss) end
  return progress.failures
end

return function(game)
  load()
  waitFor(function() return game.phase == "boot" and game.boot end, 2500)
  local saved = select(2, pcall(M.SaveData.load))
  local going = type(saved) == "table" and saved.modData and saved.modData.saves
  if going and going.part <= #PLACES and going.run == os.getenv("ADV_DRIVER_RUN") then
    local offered = game.boot.hasContinue
    enter(game, { action = "continue" })
    check(offered, "the title offered CONTINUE")
  else
    prepare(game)
    session.modData.saves.run = os.getenv("ADV_DRIVER_RUN")
  end
  local ok, failures = xpcall(next, debug.traceback, game)
  print("[saves]", ok and (failures == 0 and "passed" or failures .. " FAILED") or failures)
  os.exit(ok and failures == 0 and 0 or 1)
end
