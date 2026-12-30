-- The first time the player is in the street of a house for sale, somebody
-- calls to tell of it: ATLAS, or the professor of the region to who has not
-- met him.  Once, and not to who has bought it.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SPEED=2 \
--     tools/driver.sh adv_across_the_sea/tests/drivers/homecalls.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal
local Homes = require("mods.adv_across_the_sea.src.Homes")
local Johto = require("mods.adv_across_the_sea.src.Johto")
local Mapmaker = require("mods.adv_across_the_sea.src.Mapmaker")
local OAKS_LAB, LEFT_WITH_POKEDEX = "VAR_MAP_SCENE_PALLET_TOWN_PROFESSOR_OAKS_LAB", 6
local STAGE, MOST_PAGES = Mapmaker.OWN.stage, 5

local CELADON = { sold = "CELADON_HOUSE", professor = "PROF. OAK", shot = "homecalls-celadon",
  at = { "FR_CELADON_CITY", 50, 14 }, before = { "FR_PALLET_TOWN", 12, 9 } }
local ROUTE_40 = { sold = "ROUTE_40_HOUSE", professor = "PROF. ELM", shot = "homecalls-route40",
  at = { "JO_ROUTE_40", 19, 6 }, before = { "JO_NEW_BARK_TOWN", 13, 12 } }
local calls

local function call() return require("src.ui.game3.rse.pokenav.call_window").active() end

-- Nothing else rings: only the calls of the houses are left.
local function setup()
  calls = Kit.game.mods.exports.adv_across_the_sea.tests.calls
  for number = #calls.list, 1, -1 do
    if not calls.list[number].sells then table.remove(calls.list, number) end
  end
end

local function walk(steps)
  calls:open()
  calls.steps = calls.GAP - 2
  for number = 1, steps do
    if call() then return true end
    Kit.step(number % 2 == 1 and "left" or "right")
    U.wait(10)
  end
  return call() ~= nil
end

local function listen(name, shot)
  if not check(call(), "it rings: " .. name) then return end
  equal(call().name, name, "the tab says")
  Kit.waitFor(function() return call().phase == "talk" end, 900)
  for page = 1, MOST_PAGES do
    U.wait(360)
    if not call() then break end
    Kit.shot(("%s-%d"):format(shot, page))
    U.tap(Kit.game, "a")
  end
  check(Kit.press("a", function() return not call() end, 60), "and it ends")
  Kit.finish()
end

local function forget() calls.own.save:set("calls", {}) end
local function meet(stage) M.Space.store.vars[STAGE] = stage end

local function hear(house)
  local sold = Homes.flags + Homes.story.flags[house.sold]
  meet(0)
  Kit.go(unpack(house.before))
  check(not walk(6), "nobody calls before the player is there")
  Kit.go(unpack(house.at))
  check(walk(8), "and then the professor does")
  listen(house.professor, house.shot .. "-professor")
  meet(1)
  check(not walk(6), "ATLAS does not tell it again")
  forget()
  check(walk(8), "ATLAS, to who has met him")
  listen("ATLAS", house.shot .. "-atlas")
  Kit.saveAndContinue()
  check(not walk(6), "once, also after CONTINUE")
  forget()
  Kit.setFlag(sold)
  check(not walk(6), "nor to who has bought it")
end

local function kanto()
  for _, row in ipairs(Kit.game.mods.exports.adv_across_the_sea.regions()) do
    if row.id == "kanto" then
      Kit.setFlag(row.flag("FLAG_SYS_POKEDEX_GET"))
      M.Space.store.vars[row.var(OAKS_LAB)] = LEFT_WITH_POKEDEX
    end
  end
  hear(CELADON)
end

local function johto()
  M.Space.store.vars[Johto.vars + Johto.story.vars.ELM] = 2
  hear(ROUTE_40)
end

return Kit.run("homecalls", { setup, kanto, Kit.inJohto(johto) })
