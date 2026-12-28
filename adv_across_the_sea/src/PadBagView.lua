-- What the POKéPAD's bag shows, read from the engine's: its tabs, the rows in
-- sight and the card of the item under the cursor.  src/PadBagTalk.lua has what
-- the bag asks or says and src/PadBagKeys.lua what the buttons do;
-- src/PadBagScreen.lua draws it all, and src/PadBag.lua puts it in the game.
local folder = (...):gsub("[^.]+$", "")
local PadBagKeys = require(folder .. "PadBagKeys")
local PadBagTalk = require(folder .. "PadBagTalk")

local PadBagView = {}
PadBagView.__index = PadBagView

PadBagView.ROWS = 6 -- in sight

-- The colour of each pocket's tab.  HELD_ITEMS is Advance Items' own.
local COLORS = { ITEMS = "e89640", HELD_ITEMS = "38a0a8", POKE_BALLS = "e24840", TM_CASE = "9678dc",
  BERRY_POUCH = "60b068", KEY_ITEMS = "5896dc" }
local PLAIN = "a09060"
local LAST_MACHINE = 346 -- of the game's own, HM08

-- `engine`: BagSkin (Emerald's drawing, which keeps where the list and the
-- menu of an item are), ItemsData, Pokemon, SummaryData and RomText.
-- `categories`: src/MoveCategory.lua.
function PadBagView.new(engine, categories)
  return setmetatable({ engine = engine, categories = categories, talk = PadBagTalk.new(engine) }, PadBagView)
end

-- How many rows are out of sight on top: those there were, moved only as far
-- as the cursor needs.
function PadBagView.above(before, cursor, count)
  local most = math.max(0, count - PadBagView.ROWS)
  local above = math.max(cursor - PadBagView.ROWS, math.min(before, cursor - 1))
  return math.max(0, math.min(above, most))
end

function PadBagView:text(key, ...) return self.talk:words(key, ...) end

-- The pockets; only the open one where the bag cannot leave it.
function PadBagView:tabs(menu)
  local out, items = {}, self.engine.ItemsData
  for index, pocket in ipairs(items.BAG_POCKET_ORDER) do
    out[index] = { name = items.POCKET_LABEL[pocket] or "", color = COLORS[pocket] or PLAIN }
  end
  if PadBagKeys.isLocked(menu) then return { out[menu.pocketIdx] }, 1 end
  out[1].before, out[#out].after = "<", ">"
  return out, menu.pocketIdx
end

-- How many there are, unless it is of the kind there is only one of.
function PadBagView:count(pocket, item)
  local info = item.info or self.engine.ItemsData.info(item.id)
  local isOnly = info and (tonumber(info.importance) or 0) ~= 0
  if pocket ~= "BERRY_POUCH" and (pocket == "KEY_ITEMS" or isOnly) then return nil end
  return "x" .. (item.qty or 1)
end

function PadBagView:isRegistered(menu, item)
  local items, session = self.engine.ItemsData, menu._session
  local registered = session and session.registeredItem
  return registered ~= nil and items.toNumericId(registered) == items.toNumericId(item.id)
end

-- What the move of a machine that another mod adds does.  Advance Movesets'
-- own words for it are its name, type and power, which the card has already.
function PadBagView:wordsOf(id, move)
  if self.engine.ItemsData.toNumericId(id) <= LAST_MACHINE then return nil end
  return PadBagTalk.flat(self.engine.SummaryData.moveDescription(move, self.engine.Pokemon.moveName(move)))
end

-- What a machine teaches: { name, type, category, power, accuracy,
-- words }, or nil.
function PadBagView:machine(pocket, item)
  if pocket ~= "TM_CASE" then return nil end
  local pokemon = self.engine.Pokemon
  local move = pokemon.moveFromTmItem(item.id)
  if not move then return nil end
  local own = pokemon.battleMove(move) or {}
  local power, accuracy = tonumber(own.power) or 0, tonumber(own.accuracy) or 0
  return { name = pokemon.moveName(move), type = tonumber(own.type) or 0, category = self.categories:of(move),
    power = power > 1 and tostring(power) or "---", accuracy = accuracy > 0 and tostring(accuracy) or "---",
    words = self:wordsOf(item.id, move) }
end

-- A row says a machine's move, and its number where others have their count.
function PadBagView:row(menu, pocket, item)
  if not item then return { name = self:text("gText_CloseBag"), isWay = true } end
  local move = self:machine(pocket, item)
  return { name = move and move.name or item.name, note = move and item.name or self:count(pocket, item),
    isRegistered = pocket == "KEY_ITEMS" and self:isRegistered(menu, item) }
end

function PadBagView:rows(menu, pocket, items, above)
  local out = {}
  for line = 1, math.min(PadBagView.ROWS, #items + 1 - above) do
    out[line] = self:row(menu, pocket, items[above + line])
  end
  return out
end

function PadBagView:card(menu, pocket, item)
  if not item then
    local places = self.engine.BagSkin.LOCATION
    local place = self.engine.RomText.at("gBagMenu_ReturnToStrings",
      places[menu._battle and "battle" or menu._location or ""] or 0)
    return { icon = self.engine.BagChrome.returnIconIndex(), name = self:text("gText_CloseBag"),
      text = self:text("gText_ReturnToVar1", place) }
  end
  local items, move = self.engine.ItemsData, self:machine(pocket, item)
  return {
    icon = items.toNumericId(item.id), name = item.name, move = move,
    note = self:count(pocket, item), isRegistered = self:isRegistered(menu, item),
    text = move and move.words or PadBagTalk.flat(item.description or items.description(item.id)),
  }
end

-- What can be done with the item, on the engine's own grid.
function PadBagView:choices(menu, item)
  local skin = self.engine.BagSkin
  local grid = skin._st.grid
  if not grid then return nil end
  local out = { columns = grid.cols, chosen = skin._st.gridPos + 1, words = {} }
  for place, cell in ipairs(grid.cells) do
    local action = cell and cell.name
    if action == "SET" and self:isRegistered(menu, item) then action = "DESELECT" end
    out.words[place] = action and self:text(skin.ACTION_TEXT[action] or "gText_Cancel2") or false
  end
  return out
end

function PadBagView:of(menu)
  local pocket, items, state = menu.currentPocket(), menu.list(), self.engine.BagSkin._st
  local above = PadBagView.above(state.scroll[menu.pocketIdx] or 0, menu.cursor, #items + 1)
  local held = items[menu.moveFrom or menu.cursor]
  local tabs, open = self:tabs(menu)
  return {
    tabs = tabs, open = open, above = above, count = #items + 1, cursor = menu.cursor - above,
    rows = self:rows(menu, pocket, items, above), card = self:card(menu, pocket, held),
    moving = menu.moveFrom and menu.moveFrom - above,
    keys = PadBagKeys.of(menu, held ~= nil, #items, self.engine.ItemsData.BAG_MODEL),
    choices = menu.mode == "action" and self:choices(menu, held) or nil,
    question = held and self.talk:question(menu, held), message = PadBagTalk.message(menu),
    money = menu._location == "shop" and self.talk:money(menu._session.money) or nil,
  }
end

-- While the order of the pocket is being chosen: how it would be, from the top.
-- `sort`: src/PadBagSort.lua.
function PadBagView:ofSort(menu, sort)
  local pocket, items = menu.currentPocket(), sort:preview(menu.list())
  local tabs, open = self:tabs(menu)
  return {
    tabs = tabs, open = open, above = 0, count = #items + 1, rows = self:rows(menu, pocket, items, 0),
    card = { isSort = true, name = "SORT BY" }, choices = { columns = 1, chosen = sort.chosen, words = sort.ways },
    keys = PadBagKeys.SORTING,
    money = menu._location == "shop" and self.talk:money(menu._session.money) or nil,
  }
end

return PadBagView
