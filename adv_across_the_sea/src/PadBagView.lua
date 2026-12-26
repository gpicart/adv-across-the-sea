-- What the POKéPAD's bag shows, read from the engine's: its tabs, the rows in
-- sight, the card of the item under the cursor and what the bag asks or says.
-- src/PadBagScreen.lua draws it; src/PadBag.lua puts it in the game.
local PadBagView = {}
PadBagView.__index = PadBagView

PadBagView.ROWS = 6 -- in sight

-- The colour of each pocket's tab.
local COLORS = { ITEMS = "e89640", POKE_BALLS = "e24840", TM_CASE = "9678dc", BERRY_POUCH = "60b068",
  KEY_ITEMS = "5896dc" }
local PLAIN = "a09060"
-- What each button does, by what the bag is doing.
local BACK = { "B", "Back" }
local MOVE = { "SELECT", "Move" }
local KEYS = {
  list = { { "A", "Choose" }, { "<>", "Pocket" }, BACK },
  move = { { "A", "Put it here" }, { "^v", "Where" }, { "B", "Leave it" } },
  action = { { "A", "Choose" }, BACK },
  toss = { { "^v", "How many" }, { "A", "Toss" }, BACK },
  toss_confirm = { { "A", "Choose" }, BACK },
  toss_done = { { "A", "Next" } },
  message = { { "A", "Next" } },
  flute_wait = {},
}
local ASKS = { toss = "gText_TossHowManyVar1s", toss_confirm = "gText_ConfirmTossItems",
  toss_done = "gText_ThrewAwayVar2Var1s", move = "gText_MoveVar1Where" }

-- `engine`: BagSkin (Emerald's drawing, which keeps where the list and the
-- menu of an item are), ItemsData, Pokemon and RomText.
function PadBagView.new(engine)
  return setmetatable({ engine = engine }, PadBagView)
end

-- Whether there is a drawing for what the bag is doing.
function PadBagView.knows(mode) return KEYS[mode] ~= nil end

-- How many rows are out of sight on top: those there were, moved only as far
-- as the cursor needs.
function PadBagView.above(before, cursor, count)
  local most = math.max(0, count - PadBagView.ROWS)
  local above = math.max(cursor - PadBagView.ROWS, math.min(before, cursor - 1))
  return math.max(0, math.min(above, most))
end

-- On one line; the game cuts its own for a wider window.
local function flat(text) return (tostring(text):gsub("%s*\n%s*", " ")) end

function PadBagView:text(key, ...)
  return flat(self.engine.RomText.plain(key, { stringVars = { ... } }))
end

function PadBagView:tabs()
  local out, items = {}, self.engine.ItemsData
  for index, pocket in ipairs(items.BAG_POCKET_ORDER) do
    out[index] = { name = items.POCKET_LABEL[pocket] or "", color = COLORS[pocket] or PLAIN }
  end
  return out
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

-- What a machine teaches, or nil.
function PadBagView:moveName(pocket, item)
  if pocket ~= "TM_CASE" then return nil end
  local pokemon = self.engine.Pokemon
  local move = pokemon.moveFromTmItem(item.id)
  return move and pokemon.moveName(move) or nil
end

-- A row says a machine's move, and its number where others have their count.
function PadBagView:row(menu, pocket, item)
  if not item then return { name = self:text("gText_CloseBag"), isWay = true } end
  local move = self:moveName(pocket, item)
  return { name = move or item.name, note = move and item.name or self:count(pocket, item),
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
    local place = self.engine.RomText.at("gBagMenu_ReturnToStrings", 0)
    return { icon = self.engine.BagChrome.returnIconIndex(), name = self:text("gText_CloseBag"),
      text = self:text("gText_ReturnToVar1", place) }
  end
  local items = self.engine.ItemsData
  return {
    icon = items.toNumericId(item.id), name = item.name, move = self:moveName(pocket, item),
    note = self:count(pocket, item), isRegistered = self:isRegistered(menu, item),
    text = flat(item.description or items.description(item.id)),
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

-- Which answer the cursor is on, 1 for YES, while the bag asks for one.
function PadBagView.answer(menu) return menu.mode == "toss_confirm" and menu.yesNoCursor or nil end

-- What the bag asks about the item: { text, quantity, most, answers, cursor }.
function PadBagView:question(menu, item)
  local mode = menu.mode
  if not (item and ASKS[mode]) then return nil end
  local out = { text = self:text(ASKS[mode], item.name, tostring(menu.tossQty)) }
  if mode == "toss" then out.quantity, out.most = menu.tossQty, tonumber(item.qty) or 1 end
  if mode == "toss_confirm" then
    out.answers, out.cursor = { self:text("gText_Yes"), self:text("gText_No") }, PadBagView.answer(menu)
  end
  return out
end

-- An item is moved only in a pocket the engine does not sort.
function PadBagView:keys(menu, pocket, item)
  local model = self.engine.ItemsData.BAG_MODEL
  if menu.mode ~= "list" or not item or model.sortHmsFirst[pocket] or model.sortById[pocket] then
    return KEYS[menu.mode]
  end
  return { KEYS.list[1], KEYS.list[2], MOVE, BACK }
end

function PadBagView:of(menu)
  local pocket, items, state = menu.currentPocket(), menu.list(), self.engine.BagSkin._st
  local above = PadBagView.above(state.scroll[menu.pocketIdx] or 0, menu.cursor, #items + 1)
  local held = items[menu.moveFrom or menu.cursor]
  return {
    tabs = self:tabs(), open = menu.pocketIdx, above = above, count = #items + 1, cursor = menu.cursor - above,
    rows = self:rows(menu, pocket, items, above), card = self:card(menu, pocket, held),
    moving = menu.moveFrom and menu.moveFrom - above, keys = self:keys(menu, pocket, held),
    choices = menu.mode == "action" and self:choices(menu, held) or nil,
    question = self:question(menu, held), message = menu.mode == "message" and menu.messageText or nil,
  }
end

return PadBagView
