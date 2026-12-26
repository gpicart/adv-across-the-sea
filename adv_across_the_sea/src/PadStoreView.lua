-- What the POKéPAD shows of the items kept in the PC, read from the engine's
-- list.  It is the bag's page (src/PadBagScreen.lua) with one pocket, and
-- src/PadStore.lua puts it in the game.
local folder = (...):gsub("[^.]+$", "")
local PadBagTalk = require(folder .. "PadBagTalk")
local PadBagView = require(folder .. "PadBagView")

local PadStoreView = {}
PadStoreView.__index = PadStoreView

local BACK, NEXT = { "B", "Back" }, { { "A", "Next" } }
local MANY = { "^v", "How many" }
local MOVING = { { "A", "Put it here" }, { "^v", "Where" }, { "B", "Leave it" } }
local SAYS = { remove = true, error = true }
local STATES = { list = true, swap = true, quantity = true, yesno = true, remove = true, error = true }

-- `engine`: Storage, ItemsData, BagChrome and RomText.
function PadStoreView.new(engine)
  return setmetatable({ engine = engine, above = 0 }, PadStoreView)
end

function PadStoreView.knows(store) return STATES[store.state] ~= nil end

function PadStoreView:text(key) return PadBagTalk.flat(self.engine.RomText.plain(key)) end

function PadStoreView:nameOf(item) return self.engine.ItemsData.displayName(item.id) end

function PadStoreView:rows(items)
  local out = {}
  for line = 1, math.min(PadBagView.ROWS, #items + 1 - self.above) do
    local item = items[self.above + line]
    out[line] = item and { name = self:nameOf(item), note = "x" .. (tonumber(item.qty) or 0) }
      or { name = self:text("gText_Cancel2"), isWay = true }
  end
  return out
end

function PadStoreView:card(item)
  if not item then
    return { icon = self.engine.BagChrome.returnIconIndex(), name = self:text("gText_Cancel2"),
      text = self:text("gText_GoBackPrevMenu") }
  end
  local items = self.engine.ItemsData
  return { icon = items.toNumericId(item.id), name = self:nameOf(item), note = "x" .. (tonumber(item.qty) or 0),
    text = PadBagTalk.flat(items.description(item.id)) }
end

-- What is asked about the item, on its card.
function PadStoreView:question(store, item)
  if store.state == "quantity" then
    return { text = PadBagTalk.flat(store._message), quantity = store.quantity,
      note = "of " .. (tonumber(item.qty) or 1) }
  end
  if store.state ~= "yesno" then return end
  return { text = PadBagTalk.flat(store._message), cursor = store.yesCursor,
    answers = { self:text("gText_Yes"), self:text("gText_No") } }
end

local function keysOf(store, item)
  local does = store._toss and "Toss" or "Take"
  if SAYS[store.state] then return NEXT end
  if store.state == "swap" then return MOVING end
  if store.state == "yesno" then return { { "A", "Choose" }, BACK } end
  if store.state == "quantity" then return { MANY, { "A", does }, BACK } end
  if not item then return { { "A", "Back" } } end
  return { { "A", does }, { "SELECT", "Move" }, BACK }
end

-- As the bag's: see src/PadBagView.lua.
function PadStoreView:of(store)
  local items = self.engine.Storage.ensure(store._session).items
  local cursor = store.scroll + store.row + 1
  self.above = PadBagView.above(self.above, cursor, #items + 1)
  local item = items[store.swapFrom and store.swapFrom + 1 or cursor]
  return {
    title = self:text(store._toss and "gText_TossItem" or "gText_WithdrawItem"),
    rows = self:rows(items), count = #items + 1, above = self.above, cursor = cursor - self.above,
    moving = store.swapFrom and store.swapFrom + 1 - self.above, card = self:card(item),
    question = item and self:question(store, item), keys = keysOf(store, item),
    message = SAYS[store.state] and PadBagTalk.flat(store._message) or nil,
  }
end

return PadStoreView
