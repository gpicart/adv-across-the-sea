-- The trainers of Hoenn beaten before Match Call: their numbers go into the
-- PHONE by themselves, once, with one message; and later ones by winning.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/hoennnumbers.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local BEATEN, LATER, LEADER = { 0, 2, 5, 7, 11, 20, 34, 41 }, 35, 65 -- of Emerald's list of rematches
local MESSAGE = "The numbers of 8 trainers you beat in HOENN are now in the PHONE!"
local rematch

local function flag(name) return require("src.core.game3.constants").of("emerald"):flag(name) end
local function registered(number) return Kit.flag(rematch.registeredFlagId(Kit.session(), number)) end
local function beat(number) Kit.setFlag(M.Flags.trainerFlagId(rematch.trainerIds(number)[1])) end

local function before()
  rematch = require("src.core.game3.rse.rematch")
  Kit.go("EM_RUSTBORO_CITY", 16, 40)
  Kit.setFlag(flag("FLAG_SYS_POKENAV_GET"))
  for _, number in ipairs(BEATEN) do beat(number) end
  beat(LEADER)
  U.wait(120)
  check(not registered(BEATEN[1]), "nobody before Match Call")
end

local function added()
  Kit.setFlag(flag("FLAG_HAS_MATCH_CALL"))
  Kit.setFlag(flag("FLAG_ADDED_MATCH_CALL_TO_POKENAV"))
  check(Kit.waitFor(function() return Kit.wasSaid(MESSAGE) end, 300), "the message")
  U.wait(300)
  Kit.shot("hoennnumbers-1-message")
  Kit.finish()
  for _, number in ipairs(BEATEN) do check(registered(number), "has the number of " .. number) end
  check(not registered(LEADER), "not that of a LEADER")
  check(not registered(LATER), "nor of who was not beaten")
  local x = M.Player.cellX
  Kit.step("left")
  check(M.Player.cellX ~= x, "the player walks on")
end

local function inPhone()
  local menu = require("src.ui.game3.start_menu")
  Kit.tap("start", 30)
  for index, entry in ipairs(menu.ENTRIES) do
    if entry.id == "phone" then menu.cursor = index end
  end
  Kit.tap("a", 20)
  equal((M.Stack.top() or {}).id, "adv_phone", "the PHONE")
  Kit.tap("left", 10)
  Kit.shot("hoennnumbers-2-phone")
  Kit.tap("b", 12)
  Kit.tap("b", 20)
end

local function once()
  Kit.said = {}
  Kit.saveAndContinue()
  U.wait(200)
  check(not Kit.wasSaid("trainers you beat"), "not again after CONTINUE")
  rematch.onTrainerBattleWon(Kit.session(), rematch.trainerIds(LATER)[1])
  check(registered(LATER), "whoever loses later gives it as in Emerald")
  U.wait(60)
  check(not Kit.wasSaid("trainer"), "with no message of ours")
end

return Kit.run("hoennnumbers", { before, added, inPhone, once })
