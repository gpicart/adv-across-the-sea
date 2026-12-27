-- The calls that come in: MOM's first one, one of ours in Kanto and in Johto,
-- one of a script and one of a trainer of Hoenn, and where nobody calls.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/calls.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local GAP_LEFT = 2 -- steps
local HAS_MATCH_CALL, FIRST_TRAINER = "FLAG_HAS_MATCH_CALL", 0
local calls

local function match() return require("src.core.game3.rse.match_call") end
local function call() return require("src.ui.game3.rse.pokenav.call_window").active() end

local function setup()
  calls = Kit.game.mods.exports.adv_across_the_sea.tests.calls
  if calls.own.radio then calls.own.radio.give() end -- nobody calls about it
end

-- Walks up and down until it rings.
local function walk(steps)
  calls.steps = calls.GAP - GAP_LEFT
  for number = 1, steps do
    if call() then return true end
    Kit.step(number % 2 == 1 and "left" or "right")
    U.wait(10)
  end
  return call() ~= nil
end

local function phase(name) return Kit.waitFor(function() return call() and call().phase == name end, 900) end

-- The third line pushes the first one up: nothing of it outside the box.
-- Its picture is best with DRIVER_SPEED=1.
local function scroll(shot)
  local printer = call().printer
  check(Kit.waitFor(function() return printer.state == "scroll_start" end, 600), "a third line waits for A")
  U.tap(Kit.game, "a")
  Kit.waitFor(function() return printer.state == "scroll" end, 20)
  U.wait(2)
  Kit.shot(shot .. "-3-scroll")
end

-- To the end, with a picture of the ring, of the first page and of the last.
local function listen(name, shot, scrolls)
  if not check(call(), "it rings: " .. name) then return end
  equal(call().name, name, "the tab says")
  phase("ring")
  U.wait(3)
  Kit.shot(shot .. "-1-ring")
  phase("talk")
  U.wait(150)
  Kit.shot(shot .. "-2-words")
  if scrolls then scroll(shot) end
  check(Kit.press("a", function() return not call() end, 120), "and it ends")
  Kit.finish()
  local x = M.Player.cellX
  Kit.step("left")
  check(M.Player.cellX ~= x, "the player walks on")
end

-- The first of src/CallList.lua, once OAK gives the POKéDEX.
local function story()
  Kit.go("FR_PALLET_TOWN", 12, 9)
  check(not walk(4), "nobody calls before the story begins")
  for _, row in ipairs(Kit.game.mods.exports.adv_across_the_sea.regions()) do
    if row.id == "kanto" then
      Kit.setFlag(row.flag("FLAG_SYS_POKEDEX_GET"))
      M.Space.store.vars[row.var("VAR_MAP_SCENE_PALLET_TOWN_PROFESSOR_OAKS_LAB")] = 6
    end
  end
  check(walk(8), "and then MOM does")
  listen("MOM", "calls-0-mom")
  check(not walk(4), "once")
  calls.list = {}
end

local function ours()
  local list = calls.list
  list[1] = { id = "driver.kanto", region = "kanto", name = "PROF. OAK", daily = true,
    words = "Hello, {PLAYER}? I found something\nabout that EGG.\\lCome by the LAB!\\pI will be waiting." }
  Kit.go("FR_PALLET_TOWN", 12, 9)
  check(walk(8), "a call of ours, outside in Kanto")
  listen("PROF. OAK", "calls-1-kanto", true)
  check(not walk(4), "and no other on the same day")
  Kit.saveAndContinue()
  check(not walk(4), "nor after CONTINUE")
  list[1].id = "driver.inside"
  Kit.go("FR_PALLET_TOWN_PLAYERS_HOUSE_1F", 6, 6)
  check(not walk(4), "nobody calls inside")
  list[1] = nil
end

local function anywhere()
  local list = calls.list
  list[1] = { id = "driver.anywhere", region = "kanto", name = "PROF. OAK", daily = true, words = "Hello, {PLAYER}?" }
  list[1].anywhere = true
  Kit.go("JO_NEW_BARK_TOWN", 13, 12)
  check(walk(8), "one that rings anywhere, in Johto")
  listen("PROF. OAK", "calls-2-johto")
  list[1] = nil
end

local function script()
  Kit.go("EM_PETALBURG_CITY", 10, 16)
  M.Space.startScript(M.Space.scriptKey("MauvilleCity_EventScript_RegisterWallyCall"))
  Kit.waitFor(call, 300)
  listen("WALLY", "calls-3-script")
end

local function trainer()
  local session = Kit.session()
  local rematch = require("src.core.game3.rse.rematch")
  local id = rematch.trainerIds(FIRST_TRAINER)[1]
  local C = require("src.core.game3.constants").of("emerald")
  Kit.setFlag(C:flag(HAS_MATCH_CALL))
  rematch.setFlag(session, rematch.registeredFlagId(session, FIRST_TRAINER), true)
  match().rng = function() return 0 end
  match().state(session).minutes = 0
  check(walk(24), "a trainer of Hoenn calls by Emerald's own rule")
  listen(match().trainerName(session, match().matchCallId(id)), "calls-4-trainer")
end

return Kit.run("calls", { setup, story, ours, Kit.inJohto(anywhere), script, trainer })
