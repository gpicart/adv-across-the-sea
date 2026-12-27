-- The calls about what the player just got, played: OAK's when the captain of
-- the S.S. ANNE gives CUT, and ATLAS's when LT. SURGE gives the third badge.
-- Both ring on the first steps in the street, with the other calls in the
-- list, and never one right after the other.
--
--   tools/driver.sh adv_across_the_sea/tests/drivers/streetcalls.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local OAKS_LAB, LEFT_WITH_POKEDEX = "VAR_MAP_SCENE_PALLET_TOWN_PROFESSOR_OAKS_LAB", 6
local STAGE = 0x2FF20 -- of ATLAS's story (src/Mapmaker.lua)
local AT_ONCE = 6 -- steps
local GYM_DOOR = { 5, 19 }
local calls, row

local function call() return require("src.ui.game3.rse.pokenav.call_window").active() end

-- Walks until it rings, `most` steps; gives how many it took.
local function ring(most)
  for number = 1, most do
    Kit.step(number % 2 == 1 and "left" or "right")
    U.wait(10)
    if call() then return number end
  end
end

local function hangUp()
  check(Kit.press("a", function() return not call() end, 200), "and it ends")
  Kit.finish()
end

local function hears(name, words)
  local steps = ring(AT_ONCE)
  if not check(steps, words .. ": it rings at once, after " .. tostring(steps)) then return end
  equal(call().name, name, "the tab says")
  hangUp()
end

-- Two badges, and a call a moment ago: the counter is at its start.
local function setup()
  local exports = Kit.game.mods.exports.adv_across_the_sea
  calls = exports.tests.calls
  if calls.own.radio then calls.own.radio.give() end -- nobody calls about it
  for _, one in ipairs(exports.regions()) do
    if one.id == "kanto" then row = one end
  end
  M.Party.giveMon(Kit.session(), 25, 60)
  for _, name in ipairs({ "FLAG_SYS_POKEDEX_GET", "FLAG_SYS_POKEMON_GET" }) do Kit.setFlag(row.flag(name)) end
  M.Space.store.vars[row.var(OAKS_LAB)] = LEFT_WITH_POKEDEX
  M.Space.store.vars[STAGE] = 2
  for number = 1, 2 do row.setBadge(number, true) end
  calls:restart()
end

local function cut()
  Kit.go("FR_SSANNE_CAPTAINS_OFFICE", 5, 5, "up")
  Kit.press("a", function() return Kit.flag(row.flag("FLAG_GOT_HM01")) end, 200)
  Kit.finish()
  check(Kit.flag(row.flag("FLAG_GOT_HM01")), "the captain gives CUT")
  check(not ring(4), "nobody calls inside the ship")
  Kit.go("FR_VERMILION_CITY", 15, 8)
  calls.steps = calls.SOON_GAP
  hears("PROF. OAK", "in the street with CUT")
  check(not ring(4), "nobody calls right after")
end

local function badge()
  Kit.go("FR_VERMILION_CITY_GYM", 5, 3, "up")
  Kit.press("a", M.Battle.isActive, 300)
  M.Bridge.finishPending("win")
  Kit.waitFor(function() return not M.Battle.isActive() end)
  Kit.finish()
  equal(row.badges(), 3, "badges, with LT. SURGE's")
  Kit.go("FR_VERMILION_CITY_GYM", GYM_DOOR[1], GYM_DOOR[2])
  calls.steps = calls.SOON_GAP
  Kit.waitFor(function()
    U.hold(Kit.game, "down", 1)
    return M.Map.current == "FR_VERMILION_CITY"
  end, 600)
  Kit.waitFor(function() return not Kit.busy() end)
  equal(M.Map.current, "FR_VERMILION_CITY", "out by the door")
  hears("ATLAS", "out of the GYM")
  check(not ring(10), "the next one waits")
end

-- What was left to say does not wait for the whole gap after CONTINUE.
local function continued()
  Kit.saveAndContinue()
  check(not ring(2), "nobody calls on the first steps of a save")
  local steps = ring(20)
  if check(steps, "and then somebody does: " .. tostring(steps)) then hangUp() end
end

return Kit.run("streetcalls", { setup, cut, badge, continued })
