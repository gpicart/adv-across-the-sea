-- What each button does in the POKéPAD's bag, by where it was opened and what
-- it is doing.  What is not here has no drawing (src/PadBag.lua).
local PadBagKeys = {}

local BACK, MOVE, SORT = { "B", "Back" }, { "SELECT", "Move" }, { "START", "Sort" }
local NEXT, CHOOSE = { { "A", "Next" } }, { { "A", "Choose" }, BACK }
local MANY = { "^v", "How many" }

-- Where the bag is opened: what A does on an item, whether it stays in one
-- pocket, and whether an item must be chosen.
local PLACES = {
  map = { "Choose" }, battle = { "Choose" }, party = { "Choose" }, shop = { "Sell" },
  itempc = { "Store", isLocked = true }, berry_tree = { "Choose", isLocked = true },
  blender = { "Choose", isLocked = true, isForced = true },
}
local MODES = {
  move = { { "A", "Put it here" }, { "^v", "Where" }, { "B", "Leave it" } },
  action = CHOOSE, toss = { MANY, { "A", "Toss" }, BACK }, toss_confirm = CHOOSE, toss_done = NEXT, message = NEXT,
  flute_wait = {}, deposit = { MANY, { "A", "Store" }, BACK }, deposit_done = NEXT,
}
local SELLING = { cant = NEXT, qty = { MANY, { "A", "Sell" }, BACK }, confirm = CHOOSE, done = NEXT }

local function placeOf(menu) return PLACES[menu._battle and "battle" or menu._location or "map"] end

-- `options`: as the engine's bag is opened with.
function PadBagKeys.hasPlace(options) return PLACES[options.location or "map"] ~= nil end

function PadBagKeys.isLocked(menu) return placeOf(menu).isLocked == true end

-- While the order of the pocket is being chosen (src/PadBagSort.lua).
PadBagKeys.SORTING = { { "^v", "See it" }, { "A", "Sort" }, BACK }

function PadBagKeys.knows(menu)
  if menu.mode == "sell" then return menu._sell ~= nil and SELLING[menu._sell.state] ~= nil end
  return menu.mode == "list" or MODES[menu.mode] ~= nil
end

local function isEngines(menu, model)
  local pocket = menu.currentPocket()
  return model.sortHmsFirst[pocket] or model.sortById[pocket]
end

-- An item is moved where the engine lets it, in a pocket it does not sort.
local function canMove(menu, isItem, model)
  return isItem and not menu._location and not isEngines(menu, model)
end

-- A pocket of `count` items is put in order anywhere, unless the engine does.
function PadBagKeys.canSort(menu, count, model) return count > 1 and not isEngines(menu, model) end

-- { button, what it does } each; the arrows that change the pocket are beside
-- its tabs.  `isItem`: the cursor is on one; `count`: of items in the pocket;
-- `model`: the engine's ItemsData.BAG_MODEL.
function PadBagKeys.of(menu, isItem, count, model)
  if menu.mode == "sell" then return SELLING[menu._sell.state] end
  if menu.mode ~= "list" then return MODES[menu.mode] end
  local place = placeOf(menu)
  local out = { { "A", isItem and place[1] or "Close" } }
  if canMove(menu, isItem, model) then out[#out + 1] = MOVE end
  if PadBagKeys.canSort(menu, count, model) then out[#out + 1] = SORT end
  if not place.isForced then out[#out + 1] = BACK end
  return out
end

return PadBagKeys
