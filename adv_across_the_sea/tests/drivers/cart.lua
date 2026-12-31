-- A cartridge played as the launcher plays it: its mods come from it, and
-- its saves are not the normal Emerald's.
--
--   tools/release.sh dist
--   CART=dist/across_the_sea-<version>.g1rcart EMERALD_ROM=<path> FIRERED_ROM=<path> \
--     tools/driver.sh adv_across_the_sea/tests/drivers/cart.lua
--
-- across_the_sea_complete also needs the mods it pins, each unpacked from the
-- zip of its own Release: their folders go after the driver.
local U = require("tests.drivers.util")

local ID = os.getenv("POKEPORT_CART")
local failures = 0

local function check(ok, what)
  if not ok then failures = failures + 1 end
  print("[cart]", ok and "ok  " or "FAIL", what)
end

local function waitFor(test, frames)
  for _ = 1, frames do
    if test() then return true end
    coroutine.yield()
  end
  return false
end

local function checkReport(game)
  local report = game.mods:cartStatus()
  check(report and report.id == ID and not report.refused, "the game plays the cartridge")
  check(#report.missing == 0 and #report.mismatched == 0, "with its mods at their versions")
  for _, id in ipairs(report.order) do
    local mod = game.mods.mods[id]
    check(mod and mod.enabled and not mod.failed, id .. " runs: " .. tostring(mod and mod.failure or "yes"))
  end
end

-- The normal Emerald's saves, before and after.
local function emeraldSaves()
  local out = {}
  for _, name in ipairs(love.filesystem.getDirectoryItems("saves/emerald")) do
    out[#out + 1] = name .. "=" .. tostring(love.filesystem.getInfo("saves/emerald/" .. name).modtime)
  end
  return table.concat(out, " ")
end

local function goTo(game, map, x, y, name)
  local Runtime, Warp = require("src.core.game3.runtime"), require("src.core.game3.warp")
  Warp.request(Runtime._mod, game, map, x, y, "down")
  U.wait(120)
  check(require("src.core.game3.map").current == map, name .. " is there")
end

local function saveAbroad(game)
  local Runtime = require("src.core.game3.runtime")
  game:_handleBootAction({ action = "new_game", name = "MAY", gender = 1 })
  waitFor(function() return Runtime.getSession() and game.phase == "field" end, 2500)
  U.wait(60)
  goTo(game, "FR_PALLET_TOWN", 6, 8, "Kanto")
  if game.mods.exports.adv_across_the_sea.tests.hasJohto then goTo(game, "JO_NEW_BARK_TOWN", 21, 20, "Johto") end
  local before = emeraldSaves()
  check(game:saveGame() ~= false, "it saves")
  -- One file, or a folder once the launcher has given it slots.
  local info = love.filesystem.getInfo
  check(info("save_cart_" .. ID .. ".lua") or info("saves/cart_" .. ID), "in a place of its own")
  check(emeraldSaves() == before, "and the normal Emerald's saves are not touched")
end

return function(game)
  waitFor(function() return game.phase == "boot" and game.boot end, 2500)
  local ok, why = xpcall(function()
    checkReport(game)
    saveAbroad(game)
  end, debug.traceback)
  if not ok then check(false, why) end
  print("[cart]", failures == 0 and "passed" or failures .. " FAILED")
  os.exit(failures == 0 and 0 or 1)
end
