-- The POKéPAD's bag everywhere but START: selling, the item PC, giving from
-- the team, picking a berry, and in battle.  Fails where the drawing is not
-- ours, or where what is chosen does not get to who asked.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/padbagplaces.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local POTION, CHERI, ORAN, BIKE = 13, 133, 139, 259
local ITEMS = { { POTION, 15 }, { 22, 12 }, { 4, 20 }, { 3, 11 }, { CHERI, 4 }, { ORAN, 9 }, { 289, 1 }, { 291, 2 },
  { 301, 1 }, { 339, 1 }, { BIKE, 1 }, { 262, 1 } }

local function bag() return require("src.ui.game3.bag_menu") end
local function skin() return require("src.ui.game3.rse.bag_menu") end
local function name() return (bag().list()[bag().cursor] or {}).name end
local function count(item) return M.Bag.get(Kit.session().bag, item) end
local function module(ending)
  for path, found in pairs(package.loaded) do
    if tostring(path):find(ending .. "$") then return found end
  end
end

local drawn -- by our screen, in this frame
local function watch()
  local Screen = assert(module("PadBagScreen"), "no PadBagScreen")
  local draw = Screen.draw
  function Screen.draw(...)
    drawn = true
    return draw(...)
  end
end

local function shot(what)
  drawn = false
  Kit.shot("padbag-" .. what)
  check(drawn, "the POKéPAD draws " .. what)
end

local function isOpen() return bag().open and bag().mode == "list" end

local function opens(where)
  check(Kit.waitFor(isOpen, 200), "the BAG opens " .. where)
  U.wait(30)
end

local function cursorTo(item)
  Kit.press("up", function() return bag().cursor == 1 end, 40)
  return check(Kit.press("down", function() return name() == item end, 40), "the cursor gets to " .. item)
end

local function pocket(wanted)
  Kit.press("right", function() return bag().currentPocket() == wanted end, 8)
  U.wait(20)
end

local function setup()
  M.Party.giveMon(Kit.session(), 25, 60)
  Kit.setFlag(0x860)
  Kit.session().money = 123456
  for _, item in ipairs(ITEMS) do M.Bag.add(Kit.session().bag, item[1], item[2]) end
  Kit.go("FR_PALLET_TOWN", 8, 12)
  Kit.finish()
  watch()
end

local function machines()
  bag().show(Kit.session().bag, { session = Kit.session() })
  opens("on its own")
  pocket("TM_CASE")
  for number = 1, 4 do
    shot("tm-" .. number)
    Kit.tap("down", 4)
  end
  Kit.press("b", function() return not bag().open end, 5)
end

local function sell(item, times)
  cursorTo(item)
  Kit.tap("a", 6)
  for _ = 2, times do Kit.tap("up", 4) end
end

local function shop()
  local menu = require("src.ui.game3.shop_menu")
  menu.show({ session = Kit.session(), items = { 13, 4 } })
  U.wait(20)
  Kit.tap("down", 6)
  Kit.tap("a", 20)
  opens("in a shop")
  pocket("ITEMS")
  shot("shop-list")
  Kit.tap("start", 6)
  Kit.shot("padbag-shop-sort")
  Kit.tap("a", 6)
  check(bag().open and bag().mode == "list", "START and A put the pocket in order there too")
  sell("POTION", 3)
  shot("shop-many")
  Kit.tap("a", 6)
  shot("shop-sure")
  Kit.tap("right", 6)
  equal(bag()._sell.yesNo, 2, "right goes to NO")
  Kit.tap("left", 6)
  Kit.tap("a", 6)
  shot("shop-sold")
  Kit.tap("a", 6)
  equal(count(POTION), 12, "three are sold")
  equal(Kit.session().money, 123456 + 450, "and paid")
  pocket("KEY_ITEMS")
  sell("MACH BIKE", 1)
  shot("shop-no")
  Kit.tap("a", 6)
  Kit.press("b", function() return not bag().open end, 5)
  U.wait(30)
  Kit.shot("padbag-shop-after")
  Kit.press("b", function() return not menu.open end, 10)
end

local function itemPc()
  local isBack
  bag().show(Kit.session().bag, { session = Kit.session(), location = "itempc", pocket = "ITEMS",
    onClose = function() isBack = true end })
  opens("at the item PC")
  shot("pc-list")
  sell("SUPER POTION", 4)
  shot("pc-many")
  Kit.tap("a", 6)
  shot("pc-stored")
  Kit.tap("a", 6)
  equal(count(22), 8, "four are stored")
  Kit.press("b", function() return isBack end, 5)
  check(isBack, "and B goes back to the PC")
end

-- From the list of the team: ITEM, GIVE, for who is under the cursor.
local function askItem()
  Kit.tap("a", 10)
  Kit.tap("down", 10)
  Kit.tap("down", 10) -- SUMMARY, SWITCH, ITEM
  Kit.tap("a", 10)
  Kit.tap("a", 10)
  opens("to give from the team")
end

-- Reads what is said until the team is back, with YES to what is asked.
local function backToTeam(what)
  local menu = require("src.ui.game3.party_menu")
  Kit.waitFor(function() return not bag().open end, 60)
  Kit.shot("padbag-" .. what)
  Kit.press("a", function() return menu.mode == "list" end, 10)
  check(menu.open and M.Stack.top().id == "party", "and the team is back after " .. what)
end

local function team()
  local menu = require("src.ui.game3.party_menu")
  M.Party.giveMon(Kit.session(), 1, 20)
  menu.show(Kit.session().party, { session = Kit.session(), bag = Kit.session().bag })
  U.wait(40)
  Kit.tap("down", 10)
  askItem()
  pocket("KEY_ITEMS")
  Kit.tap("a", 6)
  equal(bag().mode, "message", "a key item cannot be held")
  shot("give-no")
  Kit.press("a", isOpen, 6)
  pocket("BERRY_POUCH")
  cursorTo("CHERI BERRY")
  shot("give-list")
  Kit.tap("a", 4)
  backToTeam("give-done")
  local second = Kit.session().party[2]
  equal(second.item, CHERI, "who was chosen holds the berry")
  equal(count(CHERI), 3, "which is no longer in the bag")
  equal(menu.cursor, 2, "with the cursor on them")
  Kit.shot("padbag-give-after")
  askItem()
  pocket("BERRY_POUCH")
  cursorTo("ORAN BERRY")
  Kit.tap("a", 4)
  backToTeam("give-switch")
  equal(second.item .. " " .. count(ORAN) .. " " .. count(CHERI), ORAN .. " 8 4", "and another one in its place")
  askItem()
  Kit.press("b", function() return not bag().open end, 6)
  U.wait(10)
  equal(menu.mode, "list", "B gives nothing")
  Kit.press("b", function() return not M.Stack.top() end, 20)
end

local function berries()
  for _, place in ipairs({ "berry_tree", "blender" }) do
    local chosen
    skin().chooseBerry(Kit.session(), function(item) chosen = item end, place)
    opens("at the " .. place)
    cursorTo("ORAN BERRY")
    shot(place .. "-list")
    Kit.tap("a", 6)
    if place == "blender" then shot(place .. "-menu") end -- a tree takes it at once
    Kit.press("a", function() return not bag().open end, 3)
    Kit.waitFor(function() return chosen ~= nil end, 60)
    equal(chosen, ORAN, "the berry gets to the " .. place)
    U.wait(30)
  end
end

local function atCommand()
  return M.Battle.isActive() and M.Battle._phase == "command" and M.BattleUi._mode == "menu"
end

local function battle()
  M.Bridge.startWild(M.Runtime._mod, Kit.game, { species = 16, level = 3 }, {})
  check(Kit.press("a", atCommand, 400), "a battle begins")
  U.wait(60)
  M.Battle.getState().playerParty[1].hp = 20
  M.Battle.getState().player.mon.hp = 20
  Kit.tap("right", 10)
  Kit.tap("a", 10)
  opens("in battle")
  pocket("ITEMS")
  cursorTo("POTION")
  shot("battle-list")
  Kit.tap("start", 6)
  Kit.shot("padbag-battle-sort")
  Kit.tap("a", 6)
  equal(name(), "POTION", "in battle, START and A put what heals first")
  Kit.tap("a", 6)
  shot("battle-menu")
  Kit.tap("b", 6)
  Kit.tap("b", 6)
  check(Kit.waitFor(atCommand, 60), "B goes back to the battle")
  Kit.shot("padbag-battle-back")
  Kit.tap("a", 10)
  opens("again")
  pocket("POKE_BALLS")
  shot("battle-balls")
  Kit.press("a", function() return not bag().open end, 4)
  check(Kit.waitFor(function() return M.Battle._phase ~= "command" end, 200), "the ball is thrown")
  U.wait(40)
  Kit.shot("padbag-battle-thrown")
end

-- The bag has a row of its own in OPTIONS, apart from START's.
local function classic()
  local rows = {}
  local ctx = { game = Kit.game, options = Kit.session().options }
  for _, row in ipairs(require("src.ui.game3.option_rows").build(ctx)) do rows[row.id] = row end
  local own = rows["adv_across_the_sea.screens"]
  if not check(own, "OPTIONS has SCREENS") then return end
  own.step(ctx, 1)
  equal(own.value(ctx), "CLASSIC", "SCREENS goes to")
  bag().show(Kit.session().bag, { session = Kit.session() })
  opens("on its own")
  drawn = false
  Kit.shot("padbag-classic")
  check(not drawn, "and it is Emerald's")
  Kit.press("b", function() return not bag().open end, 5)
  U.wait(40)
  Kit.tap("start", 30)
  Kit.shot("padbag-classic-start")
  local start = require("src.ui.game3.start_menu")
  check(start.isOpen() and start.handleInput, "while START is still the POKéPAD")
  Kit.press("b", function() return not start.isOpen() end, 5)
  own.step(ctx, 1)
end

return Kit.run("padbagplaces", { setup, machines, shop, itemPc, team, berries, classic, battle })
