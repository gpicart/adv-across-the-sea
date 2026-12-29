-- The whole of COMFORT at once: a player who has every row on loses to ROXANNE,
-- goes back, beats her and leaves the game without saving.  From the title's
-- AUTOSAVE the badge, the money and the options are there, and the rest works.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/comfort_all.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local MAGIKARP, REPEL, BALL, HM_CUT, MONEY, HURT = 129, 86, 4, 339, 20000, 7
local GYM, CENTER = "EM_RUSTBORO_CITY_GYM", "EM_OLDALE_TOWN_POKEMON_CENTER_1F"
local ROXANNE_PAYS = 1500 -- the game: level 15 x 4 x 25, a LEADER
local ON = { freeHm = "on", repelAgain = "on", quickHeal = "on", autosave = "on", retryBosses = "on",
  lowHpBeep = "short", doubleMoney = "on", halfPrices = "on", cheapImprovements = "on" }
local options, Story, SaveData

local function watchOptions()
  local class = require("mods.adv_across_the_sea.src.RegionOptions")
  local get = class.get
  function class.get(self, ...)
    options = self
    return get(self, ...)
  end
  local start = require("src.ui.game3.start_menu")
  start.show({ session = Kit.session(), game = Kit.game })
  start.close(true)
end

local function allOn()
  for _, row in ipairs(options.ROWS) do
    while ON[row.key] and options:get(row.key) ~= ON[row.key] do options:step(row, 1) end
  end
end

local function isAllOn()
  for key, value in pairs(ON) do
    if options:get(key) ~= value then return false end
  end
  return true
end

local function begin()
  Story, SaveData = require("tests.drivers.em_story_util"), require("src.core.SaveData")
  SaveData.setActiveSlot("emerald", SaveData.createSlot("emerald"))
  local session = Kit.session()
  session.meta.playthroughId = nil
  session.party, session.bag, session.money = {}, M.Bag.new(), MONEY
  M.Party.giveMon(session, MAGIKARP, 5)
  M.Bag.add(session.bag, REPEL, 2)
  M.Bag.add(session.bag, HM_CUT, 1)
  watchOptions()
  allOn()
  check(isAllOn(), "all of COMFORT is on")
end

local function settled()
  Kit.waitFor(function() return Kit.game.phase == "field" and not M.Battle.isActive() end, 900)
  U.wait(60)
end

local function loses()
  Kit.go(GYM, 5, 3, "up")
  Kit.finish()
  Kit.session().party[1].hp = HURT
  check(Kit.press("a", M.Battle.isActive, 300), "ROXANNE fights")
  Kit.press("a", function() return M.Boxes.active or not M.Battle.isActive() end, 600)
  if not check(Kit.wasSaid("Go back to before the battle"), "she wins, and the game asks") then return end
  Kit.tap("a", 5)
  settled()
  equal(M.Map.current .. " " .. Kit.session().money, GYM .. " " .. MONEY, "YES goes back with the money")
  equal(Kit.session().party[1].hp, HURT, "and the HP")
  check(isAllOn(), "and the options are as they were")
end

local function wins()
  Story.setLevel(Kit.session().party[1], 100)
  Kit.session().party[1].moves[1] = { id = 57, pp = 15, maxPp = 15 } -- SURF
  check(Kit.press("a", M.Battle.isActive, 300), "ROXANNE fights again")
  Story.settle(Kit.game, { limit = 20000 })
  Kit.finish()
  U.wait(30)
  print("PAID", Kit.session().money - MONEY)
  equal(Kit.session().money - MONEY, 2 * ROXANNE_PAYS, "and pays twice")
end

local function leaves()
  local Boot, Modules = require("src.ui.game3.boot"), require("src.ui.game3.boot_modules")
  local money = Kit.session().money
  Kit.game.softResetRequested = true
  Kit.atTitle()
  Modules.enterTitle(Boot, Kit.game.boot)
  local function custom() return Kit.game.boot.custom end
  Kit.waitFor(function() return custom().title and custom().title.phase == "phase3" end, 900)
  U.wait(4)
  Kit.tap("start", 8)
  Kit.waitFor(function() return custom().menu end, 300)
  U.wait(40)
  equal(custom().menu.items[1], "AUTOSAVE", "the title offers AUTOSAVE without a save")
  Kit.tap("a", 5)
  settled()
  equal(M.Map.current .. " " .. Kit.session().money, GYM .. " " .. money, "it goes on after the battle")
  check(isAllOn(), "with every option as it was")
end

local function repels()
  local sem = require("src.core.game3.field_semantics")
  Kit.go("EM_PETALBURG_CITY", 15, 16)
  Kit.finish()
  local session = Kit.session()
  session.repelSteps = 1
  sem.setVar(session, "repelSteps", 1)
  Kit.step("down")
  Kit.press("a", M.Boxes.isOpen, 120)
  check(Kit.wasSaid("Use another REPEL?"), "a REPEL that ends asks")
  Kit.tap("a", 60)
  Kit.finish()
  equal(M.Bag.get(session.bag, REPEL), 1, "and YES uses one")
end

local function heals()
  local one = M.Space.ensureBundle().events[CENTER].objects[1]
  Kit.go(CENTER, one.x, one.y + 2, "up")
  Kit.finish()
  local mon = Kit.session().party[1]
  mon.hp = HURT
  Kit.press("a", M.Message.isOpen, 5)
  U.wait(140)
  check(mon.hp == mon.maxHp and not M.Boxes.isOpen(), "the nurse heals without asking")
  Kit.finish()
end

local function buys()
  local shop, info = require("src.ui.game3.shop_menu"), require("src.core.game3.items_data").info
  local session = Kit.session()
  local before = session.money
  shop.show({ session = session, items = { BALL } })
  U.wait(20)
  Kit.press("a", function() return session.money ~= before end, 70)
  Kit.press("b", function() return not shop.open end, 40)
  equal(before - session.money, info(BALL).price / 2, "a BALL costs half")
end

local function cuts()
  local moves = require("src.core.game3.field_moves")
  Kit.setFlag(moves.badgeFlag("CUT"))
  Kit.go("EM_ROUTE116", 5, 5)
  Kit.finish()
  local tree
  for _, one in ipairs(M.Space.ensureBundle().events.EM_ROUTE116.objects) do
    if one.graphicsId == moves.GFX_IDS.CUT_TREE then tree = tree or one end
  end
  for _, side in ipairs({ { 0, 1, "up" }, { 0, -1, "down" }, { 1, 0, "left" }, { -1, 0, "right" } }) do
    Kit.go("EM_ROUTE116", tree.x + side[1], tree.y + side[2], side[3])
    Kit.finish()
    if M.Collision.isWalkable(tree.x + side[1], tree.y + side[2]) then break end
  end
  Kit.press("a", M.Boxes.isOpen, 120)
  Kit.tap("a", 30)
  Kit.finish("a")
  check(not M.Objects.at(tree.x, tree.y), "a tree falls to a team that does not know CUT")
end

return Kit.run("comfort_all", { begin, loses, wins, leaves, repels, heals, buys, cuts })
