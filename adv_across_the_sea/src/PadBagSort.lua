-- START in the POKéPAD's bag: puts the open pocket in order by what its items
-- are for, by name or by how many there are.  The list shows each order while
-- it is under the cursor; A keeps it and B leaves the pocket as it was.
local folder = (...):gsub("[^.]+$", "")
local PadBagKeys = require(folder .. "PadBagKeys")
local PadBagKinds = require(folder .. "PadBagKinds")

local PadBagSort = {}
PadBagSort.__index = PadBagSort

local KIND, NAME, AMOUNT = "TYPE", "NAME", "AMOUNT"
local WAYS = { KIND, NAME, AMOUNT }
local KEY_WAYS = { KIND, NAME } -- there is one of each

-- `engine`: BagSkin, ItemsData and Kit.
function PadBagSort.new(engine) return setmetatable({ engine = engine }, PadBagSort) end

function PadBagSort:close() self.ways = nil end

function PadBagSort:isOpen() return self.ways ~= nil end

function PadBagSort:canOpen(menu)
  return menu.mode == "list" and not (menu._switch or menu._exit)
    and PadBagKeys.canSort(menu, #menu.list(), self.engine.ItemsData.BAG_MODEL)
end

function PadBagSort:open(menu)
  self.ways = menu.currentPocket() == "KEY_ITEMS" and KEY_WAYS or WAYS
  self.chosen = 1
end

-- What an item is compared by, for each way: the least goes first.
local function valueOf(way, item, place)
  if way == NAME then return tostring(item.name):upper() end
  if way == AMOUNT then return -(tonumber(item.qty) or 0) end
  return place
end

-- The items in their new order; those that tie go by kind and then as they were.
function PadBagSort:sorted(items, way)
  local keyed = {}
  for index, item in ipairs(items) do
    local place = PadBagKinds.place(self.engine.ItemsData.toNumericId(item.id))
    keyed[index] = { item = item, value = valueOf(way, item, place), place = place, index = index }
  end
  table.sort(keyed, function(a, b)
    if a.value ~= b.value then return a.value < b.value end
    if a.place ~= b.place then return a.place < b.place end
    return a.index < b.index
  end)
  local out = {}
  for index, each in ipairs(keyed) do out[index] = each.item end
  return out
end

function PadBagSort:preview(items) return self:sorted(items, self.ways[self.chosen]) end

-- The places in `slots` of the items that the bag shows, which are all of
-- them or, with a pocket of another mod (Advance Items' HELD ITEMS), only
-- some; nil when they are not all there.
local function placesOf(slots, items)
  local out = {}
  for place, slot in ipairs(slots) do
    local item = items[#out + 1]
    if item and slot.id == item.id and tonumber(slot.qty) == tonumber(item.qty) then out[#out + 1] = place end
  end
  return #out == #items and out or nil
end

-- Moves the items the bag shows among their own places.  Returns whether it
-- could.
function PadBagSort:apply(pockets, items, way)
  for _, slots in pairs(pockets) do
    local places = #items > 0 and placesOf(slots, items)
    if places then
      for index, item in ipairs(self:sorted(items, way)) do
        slots[places[index]] = { id = item.id, qty = item.qty }
      end
      return true
    end
  end
  return false
end

function PadBagSort:keep(menu)
  self:apply(menu._bag.pockets, menu.list(), self.ways[self.chosen])
  menu.cursor, menu.scroll = 1, 0
  self.engine.BagSkin._st.scroll[menu.pocketIdx] = 0
  self:close()
end

function PadBagSort:sound() self.engine.Kit.playSe("SE_SELECT") end

function PadBagSort:move(by)
  local chosen = math.max(1, math.min(#self.ways, self.chosen + by))
  if chosen == self.chosen then return end
  self.chosen = chosen
  self:sound()
end

-- Returns whether the button was for the order, and not for the bag.
function PadBagSort:handleInput(menu, input)
  if not self:isOpen() then
    if not (input:wasPressed("start") and self:canOpen(menu)) then return false end
    self:open(menu)
    self:sound()
  elseif input:wasPressed("a") then
    self:keep(menu)
    self:sound()
  elseif input:wasPressed("b") or input:wasPressed("start") then
    self:close()
    self:sound()
  elseif input:wasPressed("up") then
    self:move(-1)
  elseif input:wasPressed("down") then
    self:move(1)
  end
  return true
end

return PadBagSort
