-- What the POKéPAD shows of a shop, read from the engine's: the rows in sight
-- with their prices, the card of the one under the cursor, how many are being
-- bought and what the clerk says.  src/PadShopScreen.lua draws it, and
-- src/PadShop.lua puts it in the game.
local folder = (...):gsub("[^.]+$", "")
local PadBagTalk = require(folder .. "PadBagTalk")
local PadBagView = require(folder .. "PadBagView")

local PadShopView = {}
PadShopView.__index = PadShopView

local ROWS = PadBagView.ROWS
local MACHINES, NORMAL = "TM_CASE", "NORMAL"
local SLATEPORT = 1 -- the news of its half-price sale
local BACK = { "B", "Back" }

-- What the buttons do in each state of the engine's; one that is not here has
-- no drawing of ours.
local KEYS = {
  list = { { "A", "Buy" }, BACK }, qty = { { "^v", "1" }, { "<>", "10" }, { "A", "Buy" }, BACK },
  confirm = { { "A", "Choose" }, BACK }, msg = { { "A", "Next" } },
}
local LEAVE = { { "A", "Back" } }

-- `engine`: ItemsData, Pokemon, SummaryData, RomText, Bag, DecorBox, BagChrome, Tv and Rse;
-- `categories`: src/MoveCategory.lua.
function PadShopView.new(engine, categories)
  return setmetatable({ engine = engine, talk = PadBagTalk.new(engine),
    bag = PadBagView.new(engine, categories) }, PadShopView)
end

function PadShopView.knows(shop) return KEYS[shop.state] ~= nil end

local function sellsDecor(shop) return shop._martType ~= NORMAL end

-- While Slateport's sale is on the news, all is at half price there.
function PadShopView:isSale(shop)
  local rse = self.engine.Rse
  return self.engine.Tv.isPokeNewsActive(shop._session, SLATEPORT, function(kind)
    return rse.call("tv", "shouldApplyPokeNews", "ShouldApplyPokeNewsEffect", nil, kind) == true
  end)
end

-- What each one costs, as the engine asks for it.
function PadShopView:price(shop, id, isSale)
  if sellsDecor(shop) then return (self.engine.DecorBox.info(id) or {}).price or 0 end
  local info = self.engine.ItemsData.info(id)
  local price = math.max(0, math.floor(tonumber(info and info.price) or 0))
  return isSale and math.floor(price / 2) or price
end

function PadShopView:machine(shop, id)
  if sellsDecor(shop) or self.engine.ItemsData.pocketOf(id) ~= MACHINES then return nil end
  return self.bag:machine(MACHINES, { id = id })
end

function PadShopView:name(shop, id)
  if sellsDecor(shop) then return (self.engine.DecorBox.info(id) or {}).name or tostring(id) end
  return self.engine.ItemsData.displayName(id)
end

-- A machine's row says its move, as in the bag.
function PadShopView:row(shop, id, isSale, money)
  if not id then return { name = self.talk:words("gText_Cancel2"), isWay = true } end
  local price, move = self:price(shop, id, isSale), self:machine(shop, id)
  return { name = move and move.name or self:name(shop, id), price = self.talk:money(price), isDear = price > money }
end

function PadShopView:rows(shop, above, money)
  local out, isSale = {}, not sellsDecor(shop) and self:isSale(shop)
  for line = 1, math.min(ROWS, #shop._items + 1 - above) do
    out[line] = self:row(shop, shop._items[above + line], isSale, money)
  end
  return out
end

-- How many the player has: in the bag or, of a decoration, in all.
function PadShopView:owned(shop, id)
  if not sellsDecor(shop) then return self.engine.Bag.get(shop._session.bag, id) or 0 end
  local box, count = self.engine.DecorBox, 0
  for _, other in ipairs(box.inventories(shop._session)[box.categoryOf(id)] or {}) do
    if other == id then count = count + 1 end
  end
  return count
end

function PadShopView:card(shop, id)
  if not id then
    return { icon = self.engine.BagChrome.returnIconIndex(), text = self.talk:words("gText_QuitShopping") }
  end
  local isDecor = sellsDecor(shop)
  local info, move = isDecor and self.engine.DecorBox.info(id), self:machine(shop, id)
  return {
    decor = isDecor and id or nil, icon = not isDecor and self.engine.ItemsData.toNumericId(id) or nil,
    move = move, name = self:name(shop, id),
    label = isDecor and "OWNED" or "IN BAG", owned = "x" .. self:owned(shop, id),
    text = move and move.words
      or PadBagTalk.flat(info and info.description or not isDecor and self.engine.ItemsData.description(id) or ""),
  }
end

-- How many, what they cost and what the player is left with.
function PadShopView:buying(shop, money)
  if shop.state ~= "qty" then return nil end
  return { quantity = shop.qty, total = self.talk:money(shop._totalCost),
    left = self.talk:money(money - shop._totalCost) }
end

-- What the clerk says in a box; how many is asked on the card.
function PadShopView:said(shop)
  if shop.state ~= "msg" and shop.state ~= "confirm" then return nil end
  local out = { text = PadBagTalk.flat(shop._status or "") }
  if shop.state == "confirm" then
    out.answers, out.cursor = { self.talk:words("gText_Yes"), self.talk:words("gText_No") }, shop.yesCursor
  end
  return out
end

function PadShopView:of(shop)
  local count, at = #shop._items + 1, shop.scroll + shop.row + 1
  self.above = PadBagView.above(self.above or 0, at, count)
  local money = math.max(0, math.floor(tonumber(shop._session.money) or 0))
  local id = shop._items[at]
  return {
    count = count, above = self.above, cursor = at - self.above, rows = self:rows(shop, self.above, money),
    card = self:card(shop, id), buying = self:buying(shop, money), said = self:said(shop),
    money = self.talk:money(money), keys = shop.state == "list" and not id and LEAVE or KEYS[shop.state],
  }
end

return PadShopView
