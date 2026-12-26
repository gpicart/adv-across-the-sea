-- The title screen in the game: pictures of it while everything arrives, a
-- button that cuts it short, START to the menu, and back.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/title.lua
local U = require("tests.drivers.util")

local failures = 0
local function check(ok, what)
  print("[title]", ok and "ok" or "FAILED", what)
  if not ok then failures = failures + 1 end
end

local function waitFor(test, frames)
  for _ = 1, frames do
    if test() then return true end
    U.wait(1)
  end
  return test()
end

return function(game)
  local Modules, Boot = require("src.ui.game3.boot_modules"), require("src.ui.game3.boot")
  local shots = (os.getenv("SHOT_DIR") or "/tmp/adv-mods-shots") .. "/title_"
  local function shot(name) U.shot(game, shots .. name .. ".png") end
  local function title() return game.boot and game.boot.custom and game.boot.custom.title end
  check(waitFor(function() return game.phase == "boot" and game.boot and game.boot.custom end, 2500), "the game starts")
  Modules.enterTitle(Boot, game.boot)
  for _, frame in ipairs({ 14, 60, 170, 225, 300 }) do
    waitFor(function() return (title().frames or 0) >= frame end, 600)
    shot(frame)
  end
  check(waitFor(function() return title().phase == "phase3" end, 600), "START is listened to")
  U.wait(4)
  shot("ready")
  U.tap(game, "start")
  U.wait(8)
  shot("leaving")
  check(waitFor(function() return game.boot.custom.menu end, 200), "START opens the menu")
  Modules.enterTitle(Boot, game.boot)
  waitFor(function() return title().phase == "phase1" end, 200)
  U.tap(game, "a")
  check(waitFor(function() return title().phase == "phase3" end, 20), "A cuts it short")
  shot("cut")
  print("[title]", failures == 0 and "passed" or failures .. " FAILED")
  os.exit(failures == 0 and 0 or 1)
end
