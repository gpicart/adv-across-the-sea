-- The clerks of Advance Items and Learning, spoken to in a game just opened
-- with the player already before them: in the house of Route 40 and in a
-- SECRET BASE.  Celadon's are in home_clerks.lua.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=2 DRIVER_SPEED=4 \
--     tools/driver.sh adv_across_the_sea/tests/drivers/lent_clerks.lua <adv_items> <adv_learn>
--
-- SHOT_DIR gets a picture of each at work.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U = Kit.M, Kit.U
local Route40House = require("mods.adv_across_the_sea.src.Route40House")
local HomeClerks = require("mods.adv_across_the_sea.src.HomeClerks")
local Johto = require("mods.adv_across_the_sea.src.Johto")
local Regions = require("mods.adv_across_the_sea.src.Regions")
local Base, Rse = require("src.core.game3.rse.secret_base"), require("src.core.game3.rse.init")
local Choice, Shop = require("src.ui.game3.choice"), require("src.ui.game3.shop_menu")
local HOUSE, TREE, TREE_NUMBER = Route40House.INSIDE, "EM_SECRET_BASE_TREE1", 161
local clerks

local showAll = HomeClerks.showAll
function HomeClerks:showAll()
  clerks = self
  return showAll(self)
end

-- The TRAINER counts those of the region the house is in.
local function winAll()
  local constants = require("src.core.game3.constants")
  local kanto = Regions[1].flags + constants.of("firered").flags.byName.FLAG_BADGE01_GET
  local hoenn = constants.of("emerald").flags.byName.FLAG_BADGE01_GET
  for i = 0, 7 do
    Kit.setFlag(kanto + i)
    Kit.setFlag(hoenn + i)
  end
  for _, name in ipairs({ "ZEPHYR", "HIVE", "PLAIN", "FOG", "STORM", "MINERAL", "GLACIER", "RISING" }) do
    Kit.setFlag(Johto.flags + Johto.story.flags[name .. "_BADGE"])
  end
end

local function isBusy() return Choice.isOpen() or Shop.isOpen() end

-- Restarting keeps what the maps say of their people, which a game that is
-- opened does not have: it is put back.
local function tries(id, x, y, first)
  local map = M.Map.current
  local people = M.Space.bundle.events[map].objects
  clerks:hire(id)
  clerks:put(id, x, y)
  Rse.setVar("VAR_SECRET_BASE_INITIALIZED", 0, Kit.session())
  Kit.go(map, x, y + 1, "up")
  Kit.finish()
  for number, key in pairs(first) do people[number].scriptKey = key end
  Kit.saveAndContinue()
  Kit.finish()
  Kit.equal(Kit.where(), map .. " " .. x .. "," .. y + 1, "before " .. id)
  Kit.press("a", isBusy, 30)
  Kit.check(isBusy(), id .. " at work in a game just opened")
  Kit.shot("lent-" .. map .. "-" .. id)
  Kit.press("b", function() return not isBusy() end, 60)
  Kit.finish()
end

local function both(x, y)
  if not Kit.game.mods.exports.adv_learn then return end
  winAll()
  local first = {}
  for number, who in ipairs(M.Space.bundle.events[M.Map.current].objects) do first[number] = who.scriptKey end
  tries("items", x, y, first)
  tries("trainer", x + 2, y, first)
end

local function house()
  Kit.go(HOUSE, 6, 6, "up")
  Kit.finish()
  both(4, 5)
end

local function base()
  Kit.go("EM_ROUTE119", 7, 20)
  U.wait(60)
  Base._curId = TREE_NUMBER
  Base.startScript("SecretBase_EventScript_InitSecretBase")
  Kit.waitFor(function() return M.Map.current == TREE end, 600)
  Kit.press("a", function() return Choice.isOpen() end, 60)
  Kit.tap("a", 200)
  Kit.finish()
  both(4, 3)
end

local shard = tonumber((os.getenv("SHARD") or "0/1"):match("%d+"))
local parts = { house, base }
return Kit.run("lent_clerks", os.getenv("SHARD") and { parts[shard + 1] } or parts)
