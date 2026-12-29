-- Buying in a shop on the POKéPAD: one, ten, without money, without room,
-- machines, decorations, over the counter, and the shops of every region.  Fails where the
-- drawing is not ours, where a price is not the one the clerk asks for, or
-- where what is bought does not get to the bag.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/padshop.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local GREAT, BALL, PREMIER, POTION, SUPER, FLAMETHROWER, HIDDEN_POWER = 3, 4, 12, 13, 22, 323, 298
local STOCK = { BALL, GREAT, POTION, SUPER, 14, 18, 86, FLAMETHROWER, HIDDEN_POWER, 305 }
local MONEY = 12500
-- An icon of its own, dolls, a poster of two blocks, a mat, and big things.
local DECOR = { 19, 77, 83, 101, 72, 48, 59, 38, 34, 112, 33, 3 }
local DOLLS = 40 -- the PC holds this many

local function menu() return require("src.ui.game3.shop_menu") end
local function skin() return require("src.ui.game3.rse.shop_menu") end
local function decorBox() return require("src.core.game3.rse.decoration_inventory") end
local function count(item) return M.Bag.get(Kit.session().bag, item) end
local function chosen() return menu()._items[menu().scroll + menu().row + 1] end

local function module(ending)
  for path, found in pairs(package.loaded) do
    if tostring(path):find(ending .. "$") then return found end
  end
end

local drawn, reader -- by our screen in this frame, and who reads the shop for it
local function watch()
  local View = assert(module("PadShopView"), "no PadShopView")
  local of = View.of
  function View.of(self, ...)
    reader, drawn = self, of(self, ...)
    return drawn
  end
end

local function shot(what)
  drawn = nil
  Kit.shot("padshop-" .. what)
  return check(drawn, "the POKéPAD draws " .. what)
end

local function setup()
  M.Party.giveMon(Kit.session(), 25, 60)
  Kit.setFlag(0x860)
  Kit.session().money = MONEY
  watch()
end

local function open(items, martType)
  menu().show({ session = Kit.session(), items = items, martType = martType })
  U.wait(20)
  Kit.tap("a", 20)
  equal(menu().state, "list", "BUY opens the list")
end

local function close()
  Kit.press("b", function() return not menu().open end, 10)
  U.wait(10)
end

local function cursorTo(item)
  Kit.press("up", function() return menu().scroll + menu().row == 0 end, 40)
  return check(Kit.press("down", function() return chosen() == item end, 40), "the cursor gets to " .. item)
end

local function list()
  Kit.go("FR_PALLET_TOWN", 8, 12)
  Kit.finish()
  Kit.session().money, Kit.session().bag = MONEY, M.Bag.new()
  M.Bag.add(Kit.session().bag, SUPER, 3)
  M.Bag.add(Kit.session().bag, HIDDEN_POWER, 2)
  menu().show({ session = Kit.session(), items = STOCK })
  U.wait(20)
  Kit.shot("padshop-root")
  Kit.tap("a", 2)
  equal(menu().state, "list", "the list opens at once")
  check(not menu().isShopCamera(), "and the map stays where it was")
  U.wait(20)
  shot("list")
  equal(drawn.card.owned, "x0", "none in the bag")
  cursorTo(SUPER)
  shot("owned")
  equal(drawn.card.owned, "x3", "three in the bag")
  cursorTo(FLAMETHROWER)
  shot("machine")
  equal(drawn.card.move and drawn.card.move.name, "FLAMETHROWER", "a machine says its move")
  cursorTo(HIDDEN_POWER)
  shot("machine-2")
  Kit.press("down", function() return not chosen() end, 20)
  shot("cancel")
end

local function buyOne()
  cursorTo(SUPER)
  Kit.tap("a", 6)
  shot("many")
  Kit.tap("a", 6)
  shot("sure")
  Kit.tap("right", 6)
  equal(menu().yesCursor, 2, "right goes to NO")
  Kit.tap("left", 6)
  equal(menu().yesCursor, 1, "left to YES")
  Kit.tap("a", 6)
  shot("bought")
  equal(count(SUPER), 4, "one is bought")
  equal(Kit.session().money, MONEY - 700, "and paid")
  Kit.tap("a", 6)
  equal(menu().state, "list", "the list is back")
end

local function buyTen()
  cursorTo(BALL)
  Kit.tap("a", 6)
  Kit.tap("right", 6)
  equal(menu().qty, 11, "right adds ten")
  Kit.tap("down", 6)
  shot("ten")
  equal(drawn.buying.quantity, 10, "ten are asked for")
  Kit.tap("a", 6)
  Kit.tap("a", 6)
  Kit.tap("a", 6)
  shot("premier")
  equal(count(BALL), 10, "ten are bought")
  equal(count(PREMIER), 1, "and one is a present")
  Kit.tap("a", 6)
end

-- Thirty of one kind at once.
local function buyThirty(item, name)
  local before = count(PREMIER)
  Kit.session().money = 30000
  cursorTo(item)
  Kit.tap("a", 6)
  for _ = 1, 3 do Kit.tap("right", 6) end
  Kit.tap("down", 6)
  equal(menu().qty, 30, "thirty are asked for")
  Kit.tap("a", 6)
  Kit.tap("a", 6)
  Kit.tap("a", 6)
  shot("premier-" .. name)
  equal(count(PREMIER) - before, 3, "three presents with thirty " .. name)
  Kit.tap("a", 6)
  equal(menu().state, "list", "the list is back")
  Kit.session().money = MONEY
end

local function buyMany()
  buyThirty(BALL, "poke")
  buyThirty(GREAT, "great")
end

local function heldArrow()
  cursorTo(SUPER)
  Kit.tap("a", 6)
  Kit.game.input.state.up = true
  U.wait(500)
  Kit.game.input.state.up = false
  equal(menu().qty, menu()._maxQty, "a held button stops at the most there can be")
  Kit.tap("b", 6)
end

local function refusals()
  Kit.session().money = 650
  cursorTo(SUPER)
  shot("dear")
  check(drawn.rows[drawn.cursor].isDear, "what cannot be paid is pale")
  Kit.tap("a", 6)
  shot("no-money")
  equal(count(SUPER), 4, "nothing is bought without money")
  Kit.tap("a", 6)
  Kit.session().money = MONEY
  local canAdd = M.Bag.canAdd
  function M.Bag.canAdd() return false end
  Kit.tap("a", 6)
  Kit.tap("a", 6)
  Kit.tap("a", 6)
  shot("no-room")
  M.Bag.canAdd = canAdd
  equal(Kit.session().money, MONEY, "nothing is paid without room")
  Kit.tap("a", 6)
  Kit.tap("b", 6)
  equal(menu().state, "root", "B goes back to BUY and SELL")
  Kit.shot("padshop-root-again")
end

local function selling()
  Kit.tap("down", 6)
  Kit.tap("a", 4)
  local bag = require("src.ui.game3.bag_menu")
  check(Kit.waitFor(function() return bag.open and bag.mode == "list" end, 200), "SELL opens the BAG")
  U.wait(20)
  Kit.shot("padshop-sell")
  Kit.press("b", function() return not bag.open end, 5)
  U.wait(30)
  equal(menu().state, "root", "and back to the clerk")
  close()
end

local function decorations()
  open(DECOR, "DECOR")
  for number = 1, #DECOR do
    shot("decor-" .. number)
    Kit.tap("down", 4)
  end
  cursorTo(77)
  Kit.tap("a", 6)
  shot("decor-sure")
  Kit.tap("a", 6)
  shot("decor-bought")
  Kit.tap("a", 6)
  shot("decor-owned")
  equal(drawn.card.owned, "x1", "one PIKACHU DOLL is owned")
  local dolls = decorBox().inventories(Kit.session())[decorBox().categoryOf(77)]
  for place = 1, DOLLS do dolls[place] = 77 end
  Kit.tap("a", 6)
  Kit.tap("a", 6)
  shot("decor-full")
  Kit.tap("a", 6)
  close()
end

-- `button`, once, without waiting for a frame.
local function press(button)
  skin().handleInput(menu(), { wasPressed = function(_, key) return key == button end,
    isDown = function() return false end })
end

-- Every row of a shop: its price is the one the engine asks for.
local function walkShop(mart)
  local shop, wrong = menu(), 0
  shop.show({ session = Kit.session(), items = mart.items, martType = mart.martType })
  shop.mode, shop.state = "buy", "list"
  for place, id in ipairs(mart.items) do
    shop.scroll, shop.row = place - 1, 0
    local view = reader:of(shop)
    local row = view.rows[view.cursor]
    press("a")
    if row.price ~= reader.talk:money(shop._totalCost) or view.card.text == "" then
      wrong = wrong + 1
      print("[padshop]", "wrong", id, row.name, row.price, shop._totalCost)
    end
    press("b")
  end
  shop.close()
  return wrong
end

local function everyShop()
  Kit.session().money = 999999
  local marts, shops, wrong = require("src.core.game3.marts"), 0, 0
  marts.ensure()
  for _, mart in pairs(marts._byKey) do
    if #(mart.items or {}) > 0 then shops, wrong = shops + 1, wrong + walkShop(mart) end
  end
  check(shops > 50, shops .. " shops")
  equal(wrong, 0, "prices that are not the clerk's")
end

local function sale()
  open({ POTION, SUPER })
  local tv = require("src.core.game3.rse.tv")
  local isActive = tv.isPokeNewsActive
  function tv.isPokeNewsActive() return true end
  shot("sale")
  equal(drawn.rows[1].price, reader.talk:money(150), "half price on the day of the sale")
  Kit.tap("a", 6)
  equal(menu()._totalCost, 150, "and the clerk asks for the same")
  tv.isPokeNewsActive = isActive
  close()
end

local function classic()
  local ctx, own = { game = Kit.game, options = Kit.session().options }, nil
  for _, row in ipairs(require("src.ui.game3.option_rows").build(ctx)) do
    if row.id == "adv_across_the_sea.screens" then own = row end
  end
  own.step(ctx, 1)
  equal(own.value(ctx), "CLASSIC", "SCREENS goes to")
  menu().show({ session = Kit.session(), items = STOCK })
  U.wait(20)
  Kit.tap("a", 60)
  drawn = nil
  Kit.shot("padshop-classic")
  check(not drawn and menu().isShopCamera(), "and the shop is Emerald's")
  Kit.press("b", function() return not menu().open end, 20)
  own.step(ctx, 1)
end

-- Over the counter.
local SERVE = "How may I serve you?"
local CLERKS = { { "FR_PEWTER_CITY_MART", 4, 3, "Hi, there!\nMay I help you?" },
  { "EM_PETALBURG_CITY_MART", 3, 3, SERVE }, { "EM_SLATEPORT_CITY_MART", 3, 3, SERVE } }

local function clerks()
  for _, place in ipairs(CLERKS) do
    check(Kit.go(place[1], place[2], place[3], "left"), "in " .. place[1])
    Kit.press("a", function() return menu().open end, 40)
    if check(menu().open, "the clerk opens the shop") then
      U.wait(30)
      equal(menu()._status, place[4], "the greeting stays")
      Kit.shot("greeting-" .. place[1])
      Kit.tap("a", 20)
      shot("clerk-" .. place[1])
      Kit.tap("a", 6)
      Kit.tap("a", 6)
      Kit.tap("a", 6)
      equal(menu().state, "msg", "something is bought")
      close()
    end
    Kit.finish()
  end
end

return Kit.run("padshop", { setup, clerks, list, buyOne, buyTen, buyMany, heldArrow, refusals, selling, decorations,
  everyShop, sale, classic })
