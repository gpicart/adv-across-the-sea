-- The professor of each region says that the MARTS sell new TMs, after its
-- first badge: before any other call, once, and in a save that is further on.
-- Without Advance Movesets nobody does.
--
--   tools/driver.sh adv_across_the_sea/tests/drivers/shopcalls.lua [../adv-moves/adv_movesets]
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local GAP_LEFT = 2 -- steps
local OAKS_LAB, LEFT_WITH_POKEDEX = "VAR_MAP_SCENE_PALLET_TOWN_PROFESSOR_OAKS_LAB", 6
local calls, hasShops

local function call() return require("src.ui.game3.rse.pokenav.call_window").active() end

-- Only the calls about the shops, so that the others do not get in between.
local function onlyShops()
  for number = #calls.list, 1, -1 do
    if not calls.list[number].needs then table.remove(calls.list, number) end
  end
end

local function setup()
  local exports = Kit.game.mods.exports
  calls, hasShops = exports.adv_across_the_sea.tests.calls, exports.adv_movesets ~= nil
  if calls.own.radio then calls.own.radio.give() end -- nobody calls about it
  print(hasShops and "with Advance Movesets" or "without Advance Movesets")
  if not hasShops then onlyShops() end
end

local function region(id)
  for _, row in ipairs(Kit.game.mods.exports.adv_across_the_sea.regions()) do
    if row.id == id then return row end
  end
end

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

-- To the end, with a picture of each page.
local function listen(name, shot)
  if not check(call(), "it rings: " .. name) then return end
  equal(call().name, name, "the tab says")
  phase("talk")
  for page = 1, 3 do
    U.wait(200)
    Kit.shot(("%s-%d"):format(shot, page))
    U.tap(Kit.game, "a")
  end
  check(Kit.press("a", function() return not call() end, 60), "and it ends")
  Kit.finish()
end

-- `place`: map, x, y; `setBadges(count)`.
local function hear(name, shot, place, setBadges)
  Kit.go(unpack(place))
  setBadges(0)
  check(not walk(4) or call().name ~= name, name .. " does not call without a badge")
  Kit.press("a", function() return not call() end, 200)
  Kit.finish()
  setBadges(1)
  if not hasShops then return check(not walk(4), "nor with it: no new TMs") end
  check(walk(8), "with the first badge")
  listen(name, shot)
  Kit.saveAndContinue()
  onlyShops()
  check(not walk(4), "once, also after CONTINUE")
end

local function setterOf(row)
  return function(count)
    for number = 1, 8 do row.setBadge(number, number <= count) end
  end
end

local function kanto()
  local row = region("kanto")
  Kit.setFlag(row.flag("FLAG_SYS_POKEDEX_GET"))
  M.Space.store.vars[row.var(OAKS_LAB)] = LEFT_WITH_POKEDEX
  hear("PROF. OAK", "shopcalls-kanto", { "FR_PEWTER_CITY", 17, 27 }, setterOf(row))
end

-- A save with three badges already.
local function hoenn()
  local row = region("hoenn")
  Kit.go("EM_RUSTBORO_CITY", 16, 40)
  setterOf(row)(3)
  check(not walk(4), "PROF. BIRCH waits for the POKéNAV's calls")
  Kit.setFlag(row.flag("FLAG_HAS_MATCH_CALL"))
  if not hasShops then return check(not walk(4), "nor with them: no new TMs") end
  check(walk(8), "and then calls, with three badges")
  listen("PROF. BIRCH", "shopcalls-hoenn")
  check(not walk(4), "once")
end

local function johto()
  local Johto = require("mods.adv_across_the_sea.src.Johto")
  M.Space.store.vars[Johto.vars + Johto.story.vars.ELM] = 2
  onlyShops()
  hear("PROF. ELM", "shopcalls-johto", { "JO_VIOLET_CITY", 31, 43 }, function(count)
    Kit.setFlag(Johto.flags + Johto.story.flags.ZEPHYR_BADGE, count > 0)
  end)
end

return Kit.run("shopcalls", { setup, kanto, hoenn, Kit.inJohto(johto) })
