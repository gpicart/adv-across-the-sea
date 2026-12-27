-- A save made in Kanto, or in Johto with REGION=johto, opened without the mod: the player is at home in
-- Hoenn, not on a black screen; with the mod again, back there.  Five
-- runs, one after the other:
--
--   for step in 1 2 3 4 5; do
--     STEP=$step DRIVER_MODS=$([ $((step % 2)) = 1 ] || echo none) EMERALD_ROM=<path> FIRERED_ROM=<path> \
--       tools/driver.sh adv_across_the_sea/tests/drivers/without.lua
--   done
local U = require("tests.drivers.util")

local STEP = tonumber(os.getenv("STEP")) or 1
local HOME = "EM_LITTLEROOT_TOWN_MAYS_HOUSE_2F"
-- Where the player saves, a badge, and the POKéMON CENTER where they rested.
local REGIONS = {
  kanto = { name = "Kanto", map = "FR_PALLET_TOWN", x = 6, y = 8, badge = 0x2820, heal = 1003,
    nurse = "FR_PEWTER_CITY_POKEMON_CENTER_1F" },
  johto = { name = "Johto", map = "JO_VIOLET_CITY", x = 20, y = 20, badge = 0x3100, heal = 2002,
    nurse = "JO_VIOLET_CENTER" },
}
local REGION = REGIONS[os.getenv("REGION") or "kanto"]

-- Where the save opens in each step; the even ones have no mod.  In step 4
-- the game is saved again, so in step 5 the player stays where they were.
local OPENS = { nil, HOME, REGION.map, HOME, HOME }
local WAKES = { nil, HOME, REGION.nurse, HOME, HOME }

local failures = 0
local function check(ok, what)
  if not ok then failures = failures + 1 end
  print("[without]", STEP, ok and "ok  " or "FAIL", what)
end

local function waitFor(test, frames)
  for _ = 1, frames do
    if test() then return true end
    coroutine.yield()
  end
  return false
end

local function saveThere(game, runtime)
  require("src.core.game3.warp").request(runtime._mod, game, REGION.map, REGION.x, REGION.y, "down")
  U.wait(120)
  require("src.core.game3.heal_locations").applyToSession(runtime.getSession(), REGION.heal)
  require("src.core.game3.scripting.space").store.flags[REGION.badge] = true
  check(game:saveGame() ~= false, "saved in " .. REGION.name)
end

local function checkOpened(session)
  local current = require("src.core.game3.map").current
  check(session.map == OPENS[STEP] and current == OPENS[STEP], "opens at " .. tostring(current))
  check(session.healMap == WAKES[STEP], "and would wake up at " .. tostring(session.healMap))
  check(require("src.core.game3.scripting.space").store.flags[REGION.badge], REGION.name .. "'s badge is kept")
end

return function(game)
  local Runtime = require("src.core.game3.runtime")
  waitFor(function() return game.phase == "boot" and game.boot end, 2500)
  game:_handleBootAction(STEP == 1 and { action = "new_game", name = "MAY", gender = 1 } or { action = "continue" })
  waitFor(function() return Runtime.getSession() and game.phase == "field" end, 2500)
  U.wait(60)
  if STEP == 1 then saveThere(game, Runtime) else checkOpened(Runtime.getSession()) end
  if STEP == 4 then check(game:saveGame() ~= false, "saved without the mod") end
  print("[without]", STEP, failures == 0 and "passed" or failures .. " FAILED")
  os.exit(failures == 0 and 0 or 1)
end
