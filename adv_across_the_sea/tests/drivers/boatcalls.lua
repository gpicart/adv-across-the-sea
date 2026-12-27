-- ATLAS says that the boat can be taken, with the third badge of a region:
-- once, only before the first trip.  Whoever has not met him hears it from the
-- professor.
--
--   tools/driver.sh adv_across_the_sea/tests/drivers/boatcalls.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local GAP_LEFT = 2 -- steps
local OAKS_LAB, LEFT_WITH_POKEDEX = "VAR_MAP_SCENE_PALLET_TOWN_PROFESSOR_OAKS_LAB", 6
local STAGE = 0x2FF20 -- of ATLAS's story (src/Mapmaker.lua)
local calls, exports

local function call() return require("src.ui.game3.rse.pokenav.call_window").active() end

-- Only the calls about the boat, so that the others do not get in between.
local function setup()
  exports = Kit.game.mods.exports.adv_across_the_sea
  calls = exports.tests.calls
  for number = #calls.list, 1, -1 do
    if not calls.list[number].ashore then table.remove(calls.list, number) end
  end
end

local function region(id)
  for _, row in ipairs(exports.regions()) do
    if row.id == id then return row end
  end
end

local function meetAtlas(isMet) M.Space.store.vars[STAGE] = isMet and 1 or 0 end

local function forget() calls.own.save:set("calls", nil) end

-- Whether somebody calls in a few steps.
local function rings()
  calls.steps = calls.GAP - GAP_LEFT
  for number = 1, 8 do
    if call() then return true end
    Kit.step(number % 2 == 1 and "left" or "right")
    U.wait(10)
  end
  return call() ~= nil
end

-- To the end, with a picture of each page.
local function listen(name, shot)
  if not check(rings(), "it rings: " .. name) then return end
  equal(call().name, name, "the tab says")
  Kit.waitFor(function() return call() and call().phase == "talk" end, 900)
  for page = 1, 3 do
    U.wait(400) -- a page is written in less
    Kit.shot(("%s-%d"):format(shot, page))
    U.tap(Kit.game, "a")
  end
  check(Kit.press("a", function() return not call() end, 60), "and it ends")
  Kit.finish()
end

local function setBadges(row, count)
  for number = 1, 8 do row.setBadge(number, number <= count) end
end

-- The two that may call in a region, from two badges on.
local function hearBoth(row, professor)
  meetAtlas(true)
  setBadges(row, 2)
  check(not rings(), "nobody calls with two badges")
  setBadges(row, 3)
  listen("ATLAS", "boatcalls-" .. row.id .. "-atlas")
  check(not rings(), "once")
  forget()
  meetAtlas(false)
  listen(professor, "boatcalls-" .. row.id .. "-professor")
  forget()
end

local function kanto()
  local row = region("kanto")
  Kit.go("FR_PEWTER_CITY", 17, 27)
  Kit.setFlag(row.flag("FLAG_SYS_POKEDEX_GET"))
  M.Space.store.vars[row.var(OAKS_LAB)] = LEFT_WITH_POKEDEX
  hearBoth(row, "PROF. OAK")
end

local function johto()
  local Johto = require("mods.adv_across_the_sea.src.Johto")
  local story, flags = Johto.story, Johto.flags
  M.Space.store.vars[Johto.vars + story.vars.ELM] = 2
  Kit.go("JO_VIOLET_CITY", 31, 43)
  for _, badge in ipairs({ "ZEPHYR", "HIVE", "PLAIN" }) do Kit.setFlag(flags + story.flags[badge .. "_BADGE"]) end
  check(not rings(), "PROF. ELM waits while the odd tree closes the road")
  Kit.setFlag(flags + story.flags.TREE_FELL)
  listen("PROF. ELM", "boatcalls-johto-professor")
  forget()
end

local function hoenn()
  local row = region("hoenn")
  Kit.go("EM_RUSTBORO_CITY", 16, 40)
  meetAtlas(true)
  setBadges(row, 3)
  check(not rings(), "in Hoenn they wait for the POKéNAV's calls")
  Kit.setFlag(row.flag("FLAG_HAS_MATCH_CALL"))
  hearBoth(row, "PROF. BIRCH")
end

-- After a trip, also in a save that is read again.
local function sailed()
  M.Space.store.vars[region("kanto").var(OAKS_LAB)] = 0 -- as whoever starts in Hoenn has it
  exports.tests.land("kanto")
  Kit.waitFor(function() return M.Map.current == "FR_PALLET_TOWN" and not M.Warp._busy end)
  Kit.go("EM_RUSTBORO_CITY", 16, 40)
  check(not rings(), "nobody calls about the boat after a trip")
  Kit.saveAndContinue()
  setup()
  forget()
  check(not rings(), "nor after CONTINUE")
end

return Kit.run("boatcalls", { setup, kanto, Kit.inJohto(johto), hoenn, sailed })
