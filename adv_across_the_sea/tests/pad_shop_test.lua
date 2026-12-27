-- The POKéPAD's shop without the game: the rows and their prices, the card,
-- how many are bought, and what the clerk says.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local PadShopView = Kit.module("PadShopView")

local MoveCategory = Kit.module("MoveCategory")

local POTION, TM, DOLL, POSTER = 13, 289, 77, 72
local ITEMS = {
  [POTION] = { name = "POTION", price = 300, pocket = "ITEMS", text = "Restores\nHP." },
  [TM] = { name = "TM01", price = 3001, pocket = "TM_CASE", text = "Strong." },
}
local DECOR = { [DOLL] = { name = "PIKACHU DOLL", price = 3000, description = "A\ndoll." },
  [POSTER] = { name = "LONG POSTER", price = 1500, description = "Long." } }
local isSale = false
local engine = {
  RomText = { plain = function(key, vars)
    return key == "gText_PokedollarVar1" and "$" .. vars.stringVars[1] or key
  end },
  ItemsData = {
    info = function(id) return ITEMS[id] end, displayName = function(id) return ITEMS[id].name end,
    pocketOf = function(id) return ITEMS[id].pocket end, description = function(id) return ITEMS[id].text end,
    toNumericId = function(id) return id end,
  },
  Pokemon = { moveFromTmItem = function() return 1 end, moveName = function() return "FOCUS PUNCH" end,
    battleMove = function() return { type = 1, power = 150, accuracy = 100 } end },
  Bag = { get = function(bag, id) return bag[id] end },
  BagChrome = { returnIconIndex = function() return 377 end },
  DecorBox = { info = function(id) return DECOR[id] end, categoryOf = function() return 6 end,
    inventories = function(session) return session.decor end },
  Tv = { isPokeNewsActive = function(_, _, applies) return isSale and applies(1) end },
  Rse = { call = function() return true end },
}
local split = { category = function() return "physical" end }
local view = PadShopView.new(engine, MoveCategory.new(function() return split end))
local session = { money = 3000, bag = { [POTION] = 3 }, decor = { [6] = { DOLL, POSTER, DOLL, 0 } } }
local shop = { _items = { POTION, TM }, _martType = "NORMAL", _session = session, state = "list", scroll = 0, row = 0 }

local function at(row, state)
  shop.row, shop.state = row - 1, state or "list"
  return view:of(shop)
end

local seen = at(1)
t.equal(seen.rows[1].name .. " " .. seen.rows[1].price, "POTION $300", "a row has its price")
t.equal(seen.card.label .. " " .. seen.card.owned .. " " .. seen.card.text, "IN BAG x3 Restores HP.",
  "the card says how many there are")
t.check(not seen.rows[1].isDear and seen.rows[2].isDear, "what cannot be paid is told apart")
t.equal(seen.money, "$3000", "the money is in sight")
t.equal(#seen.keys .. seen.keys[1][2], "2Buy", "A buys")
seen = at(2)
t.equal(seen.rows[2].name .. " " .. seen.card.name, "FOCUS PUNCH TM01", "a machine's row says its move")
t.equal(seen.card.move.power .. seen.card.owned, "150x0", "and its card how strong it is")
t.equal(seen.card.move.category .. " " .. seen.card.text, "physical Strong.", "its category and what it does")
seen = at(3)
t.equal(seen.rows[3].name .. " " .. seen.card.icon .. " " .. seen.keys[1][2], "gText_Cancel2 377 Back",
  "the way out is the last row")

isSale = true
t.equal(at(2).rows[2].price, "$1500", "half price on the day of the sale")
t.check(not at(2).rows[2].isDear, "which can be paid")
isSale = false

shop.qty, shop._totalCost, shop._status, shop.yesCursor = 2, 600, "That\nis all?", 2
seen = at(1, "qty")
t.equal(seen.buying.quantity .. seen.buying.total .. seen.buying.left, "2$600$2400",
  "how many, the cost and what is left")
t.equal(seen.said, nil, "and the clerk asks nothing yet")
seen = at(1, "confirm")
t.equal(seen.said.text .. #seen.said.answers .. seen.said.cursor, "That is all?22", "yes or no")
t.equal(at(1, "msg").said.answers, nil, "a message asks nothing")

shop._martType, shop._items = "DECOR", { DOLL, POSTER }
isSale = true
seen = at(1)
t.equal(seen.rows[1].name .. seen.rows[1].price, "PIKACHU DOLL$3000", "decorations have no sale")
t.equal(seen.card.label .. seen.card.owned .. seen.card.decor .. seen.card.text, "OWNEDx277A doll.",
  "their card says how many are owned")

shop._items = {}
for index = 1, 9 do shop._items[index] = DOLL end
shop.scroll = 0
t.equal(at(8).above .. " " .. at(8).cursor .. " " .. #at(8).rows, "2 6 6", "six are in sight")
t.check(PadShopView.knows({ state = "list" }) and not PadShopView.knows({ state = "root" })
  and not PadShopView.knows({ state = "new" }), "the menu over the map, and a new state, are not ours")
t.finish()
