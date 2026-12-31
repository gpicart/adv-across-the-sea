-- The professor of the region whose LEAGUE was just won calls to say that the
-- others know: once for each, and not when there is no LEAGUE left to win.
--
--   tools/driver.sh adv_across_the_sea/tests/drivers/famecalls.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local PAGES = 3
local OAKS_LAB, LEFT_WITH_POKEDEX = "VAR_MAP_SCENE_PALLET_TOWN_PROFESSOR_OAKS_LAB", 6
local calls

local function call() return require("src.ui.game3.rse.pokenav.call_window").active() end

-- Only these calls, so that the others do not get in between.
local function setup()
  calls = Kit.game.mods.exports.adv_across_the_sea.tests.calls
  for number = #calls.list, 1, -1 do
    if not calls.list[number].beyond then table.remove(calls.list, number) end
  end
  equal(#calls.list, 3, "a call in each region")
end

local function region(id)
  for _, row in ipairs(Kit.game.mods.exports.adv_across_the_sea.regions()) do
    if row.id == id then return row end
  end
end

local function win(id, isWon) Kit.setFlag(region(id).flag("FLAG_SYS_GAME_CLEAR"), isWon) end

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

local function kanto()
  local row = region("kanto")
  Kit.setFlag(row.flag("FLAG_SYS_POKEDEX_GET"))
  M.Space.store.vars[row.var(OAKS_LAB)] = LEFT_WITH_POKEDEX
  Kit.go("FR_PEWTER_CITY", 17, 27)
  check(not walk(4), "nobody calls before the LEAGUE")
  win("kanto", true)
  check(walk(8), "and with it won")
  listen("PROF. OAK", "famecalls-kanto")
  Kit.saveAndContinue()
  check(not walk(4), "once, also after CONTINUE")
end

local function hoenn()
  Kit.go("EM_RUSTBORO_CITY", 16, 40)
  Kit.setFlag(region("hoenn").flag("FLAG_HAS_MATCH_CALL"))
  check(not walk(4), "nor in Hoenn before its own")
  win("hoenn", true)
  if not Kit.hasJohto() then
    check(not walk(4), "nor when no LEAGUE is left")
    win("kanto", false)
  end
  check(walk(8), "PROF. BIRCH calls when one is")
  listen("PROF. BIRCH", "famecalls-hoenn")
end

local function johto()
  local Johto = require("mods.adv_across_the_sea.src.Johto")
  M.Space.store.vars[Johto.vars + Johto.story.vars.ELM] = 2
  Kit.go("JO_VIOLET_CITY", 31, 43)
  Kit.setFlag(Johto.flags + Johto.story.flags.CHAMPION)
  check(not walk(4), "nobody calls with the three won")
  win("hoenn", false)
  check(walk(8), "PROF. ELM calls when one is left")
  listen("PROF. ELM", "famecalls-johto")
end

return Kit.run("famecalls", { setup, kanto, hoenn, Kit.inJohto(johto) })
