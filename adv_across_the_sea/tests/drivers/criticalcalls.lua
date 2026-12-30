-- The professor of each region explains critical captures as soon as the
-- player has caught five species: once in a save, and only with Advance Battle
-- there and its CRITICAL CATCH on.
--
--   tools/driver.sh adv_across_the_sea/tests/drivers/criticalcalls.lua [../adv-challenge/adv_battle]
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local ENOUGH, PAGES = 5, 4
local OAKS_LAB, LEFT_WITH_POKEDEX = "VAR_MAP_SCENE_PALLET_TOWN_PROFESSOR_OAKS_LAB", 6
local calls, battle

local function call() return require("src.ui.game3.rse.pokenav.call_window").active() end

-- Only these calls, so that the others do not get in between.
local function setup()
  local exports = Kit.game.mods.exports
  calls, battle = exports.adv_across_the_sea.tests.calls, exports.adv_battle
  print(battle and "with Advance Battle" or "without Advance Battle")
  for number = #calls.list, 1, -1 do
    if calls.list[number].needs ~= "criticals" then table.remove(calls.list, number) end
  end
  equal(#calls.list, 3, "a call in each region")
end

local function region(id)
  for _, row in ipairs(Kit.game.mods.exports.adv_across_the_sea.regions()) do
    if row.id == id then return row end
  end
end

local function setCaught(count)
  local Dex, dex = require("src.core.game3.dex"), Kit.session().dex
  for id = 1, 386 do
    if Dex.countCaught(dex, "national") >= count then return end
    Dex.setCaught(dex, id)
  end
end

local function walk(steps)
  calls.steps = calls.GAP - 2
  for number = 1, steps do
    if call() then return true end
    Kit.step(number % 2 == 1 and "left" or "right")
    U.wait(10)
  end
  return call() ~= nil
end

-- To the end, with a picture of each page.
local function listen(name, shot)
  if not check(call(), "it rings: " .. name) then return end
  equal(call().name, name, "the tab says")
  Kit.waitFor(function() return call() and call().phase == "talk" end, 900)
  for page = 1, PAGES do
    U.wait(450) -- the page whole
    Kit.shot(("%s-%d"):format(shot, page))
    if page < PAGES then U.tap(Kit.game, "a") end
  end
  check(Kit.press("a", function() return not call() end, 60), "and it ends")
  Kit.finish()
end

-- Told in one region it is told in all: forgotten, to hear the next one.
local function forget() calls.own.save:set("calls", {}) end

local function kanto()
  local row = region("kanto")
  Kit.setFlag(row.flag("FLAG_SYS_POKEDEX_GET"))
  M.Space.store.vars[row.var(OAKS_LAB)] = LEFT_WITH_POKEDEX
  Kit.go("FR_PEWTER_CITY", 17, 27)
  setCaught(ENOUGH - 1)
  check(not walk(4), "nobody calls with four species")
  setCaught(ENOUGH)
  if not battle then return check(not walk(4), "nor with five: no critical captures") end
  battle.setOption("critical", "off")
  check(not walk(4), "nor with five and CRITICAL CATCH off")
  battle.setOption("critical", "on")
  check(walk(8), "with the fifth")
  listen("PROF. OAK", "criticalcalls-kanto")
  Kit.saveAndContinue()
  check(not walk(4), "once, also after CONTINUE")
end

local function hoenn()
  local row = region("hoenn")
  Kit.go("EM_RUSTBORO_CITY", 16, 40)
  Kit.setFlag(row.flag("FLAG_HAS_MATCH_CALL"))
  check(not walk(4), "PROF. BIRCH does not repeat it")
  if not battle then return end
  forget()
  Kit.setFlag(row.flag("FLAG_HAS_MATCH_CALL"), false)
  check(not walk(4), "and waits for the POKéNAV's calls")
  Kit.setFlag(row.flag("FLAG_HAS_MATCH_CALL"))
  check(walk(8), "and then calls")
  listen("PROF. BIRCH", "criticalcalls-hoenn")
end

local function johto()
  local Johto = require("mods.adv_across_the_sea.src.Johto")
  M.Space.store.vars[Johto.vars + Johto.story.vars.ELM] = 2
  Kit.go("JO_VIOLET_CITY", 31, 43)
  check(not walk(4), "PROF. ELM does not repeat it")
  if not battle then return end
  forget()
  check(walk(8), "but is the one to call in Johto")
  listen("PROF. ELM", "criticalcalls-johto")
end

return Kit.run("criticalcalls", { setup, kanto, hoenn, Kit.inJohto(johto) })
