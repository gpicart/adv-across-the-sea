-- The trainers of Hoenn who want to fight again before the fifth badge: with
-- one nobody does; with two LYDIA of Route 117 does, on the road and in a
-- call, fights with her second team and then only talks; her neighbour MARIA,
-- whose next team is stronger, waits for the third; and who calls the player
-- asks for a battle.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/hoennrematches.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local ROUTE, ELSEWHERE = "EM_ROUTE117", "EM_MAUVILLE_CITY"
local MARIA, LYDIA = 37, 54 -- of Emerald's list of rematches
local TRIES = 40 -- three in ten want to each time the player comes
local rematch, calls, Sight

local function flag(name) return require("src.core.game3.constants").of("emerald"):flag(name) end
local function first(number) return rematch.trainerIds(number)[1] end
local function isReady(number) return rematch.get(Kit.session(), number) ~= 0 end

local function setBadges(count)
  for number = 1, 8 do Kit.setFlag(flag(("FLAG_BADGE0%d_GET"):format(number)), number <= count) end
end

local function before()
  rematch, calls = require("src.core.game3.rse.rematch"), require("src.core.game3.rse.match_call")
  Sight = require("src.core.game3.trainer_sight")
  M.Party.giveMon(Kit.session(), 6, 60)
  for _, name in ipairs({ "FLAG_SYS_POKENAV_GET", "FLAG_HAS_MATCH_CALL", "FLAG_ADDED_MATCH_CALL_TO_POKENAV" }) do
    Kit.setFlag(flag(name))
  end
  for id = 1, 854 do Kit.setFlag(M.Flags.trainerFlagId(id), false) end
  for number = 0, 63 do
    Kit.setFlag(M.Flags.trainerFlagId(first(number)))
    Kit.setFlag(rematch.registeredFlagId(Kit.session(), number))
  end
end

-- Comes to the road as many times, with the steps for it walked.
local function visit(times, test)
  for _ = 1, times do
    Kit.go(ELSEWHERE, 20, 20)
    Kit.session().trainerRematchStepCounter = rematch.STEP_COUNTER_MAX
    Kit.go(ROUTE, 30, 10)
    if test() then return true end
  end
  return false
end

local function steps()
  setBadges(1)
  Kit.go("EM_LITTLEROOT_TOWN", 10, 10)
  local count = Kit.session().trainerRematchStepCounter
  if not Kit.step("left") then Kit.step("down") end
  check(Kit.session().trainerRematchStepCounter > count, "the steps count with one badge")
end

local function onTheRoad()
  check(not visit(TRIES, function() return isReady(LYDIA) or isReady(MARIA) end), "with one badge nobody asks")
  setBadges(2)
  check(visit(TRIES, function() return isReady(LYDIA) end), "with two LYDIA does")
  check(not isReady(MARIA), "MARIA does not")
end

local function trainer(id)
  for _, lid in ipairs(M.Objects.listActive()) do
    local person = M.Objects.find(lid)
    if person and Sight.getTrainerId(person) == id then return person end
  end
end

-- Beside a trainer of the route, looking at them.
local function stand(number)
  local id, def = first(number), nil
  for _, object in ipairs(Kit.game.data.maps[ROUTE].objects) do
    if Sight.getTrainerId({ def = object, scriptKey = object.scriptKey }) == id then def = object end
  end
  Kit.go(ROUTE, def.x, def.y + 2)
  local person = trainer(id)
  for _, side in ipairs({ { 1, 0, "left" }, { 0, 1, "up" }, { -1, 0, "right" }, { 0, -1, "down" } }) do
    local x, y = person.cellX + side[1], person.cellY + side[2]
    if M.Collision.canEnter(Kit.game, x, y, {}) and not M.Objects.at(x, y) then
      return Kit.go(ROUTE, x, y, side[3])
    end
  end
end

local function phone()
  local menu = require("src.ui.game3.start_menu")
  Kit.finish()
  Kit.tap("start", 30)
  for index, entry in ipairs(menu.ENTRIES) do
    if entry.id == "phone" then menu.cursor = index end
  end
  Kit.tap("a", 20)
  Kit.tap("right", 10)
  Kit.shot("hoennrematches-1-battle")
  Kit.tap("b", 20)
  Kit.tap("b", 20)
end

local function fight()
  stand(LYDIA)
  Kit.press("a", function() return M.Battle.isActive() end)
  local state = M.Battle.getState()
  if not check(state, "she fights when talked to") then return end
  equal(state.trainerId, rematch.trainerIds(LYDIA)[2], "with her second team")
  U.wait(400)
  Kit.shot("hoennrematches-2-fight")
  M.Battle.abort("win")
  Kit.waitFor(function() return not M.Battle.isActive() end)
  Kit.finish()
  check(not isReady(LYDIA), "she does not wait any more")
  Kit.tap("a", 60)
  Kit.finish()
  check(not M.Battle.isActive(), "and only talks")
end

-- Whether somebody asks in a call, on any of many days.
local function asks(number)
  local session = Kit.session()
  session.gameStats = session.gameStats or {}
  local own = session.gameStats[rematch.GAME_STAT_TRAINER_BATTLES]
  local does = false
  for battles = 1, 400 do
    session.gameStats[rematch.GAME_STAT_TRAINER_BATTLES] = battles
    does = does or calls.shouldTrainerRequestBattle(session, number)
  end
  session.gameStats[rematch.GAME_STAT_TRAINER_BATTLES] = own
  return does
end

local function inCalls()
  Kit.go(ELSEWHERE, 20, 20)
  local TRENT = 61
  check(asks(TRENT), "with two badges TRENT asks in a call")
  check(not asks(LYDIA), "LYDIA, beaten twice, does not")
  check(not asks(MARIA), "nor does MARIA")
  setBadges(3)
  check(asks(LYDIA) and asks(MARIA), "with three they do")
  check(visit(TRIES, function() return isReady(MARIA) end), "on the road too")
  local count = 0
  for number = 0, 63 do
    if not rematch.isForbidden(Kit.session(), number) then count = count + 1 end
  end
  print("[hoennrematches]", "with three badges: " .. count .. " of 64")
end

local function call() return require("src.ui.game3.rse.pokenav.call_window").active() end

-- Whoever calls on the street, without a word of the PHONE.
local function theyCall()
  setBadges(2)
  for number = 0, 63 do rematch.set(Kit.session(), number, 0) end
  local own = Kit.game.mods.exports.adv_across_the_sea.tests.calls
  own.list, own.steps = {}, own.GAP
  Kit.go("EM_LITTLEROOT_TOWN", 10, 10)
  local state = calls.state(Kit.session())
  for number = 1, 200 do
    if call() then break end
    state.minutes, state.stepCounter = math.huge, 10
    if not Kit.step(number % 2 == 1 and "left" or "right") then Kit.step(number % 2 == 1 and "down" or "up") end
    U.wait(4)
  end
  if not check(call(), "somebody calls") then return end
  Kit.waitFor(function() return call().phase == "talk" end, 900)
  U.wait(330)
  Kit.shot("hoennrematches-3-call")
  Kit.press("a", function() return not call() end, 200)
  local ready = 0
  for number = 0, 63 do ready = ready + (isReady(number) and 1 or 0) end
  return ready
end

local function battleCalls()
  local ready = 0
  for _ = 1, 4 do ready = ready + (theyCall() or 0) end
  check(ready >= 1, "of four calls some are for a battle: " .. ready)
end

return Kit.run("hoennrematches", { before, steps, onTheRoad, phone, fight, inCalls, battleCalls })
