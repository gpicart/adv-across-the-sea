-- The PC on the POKéPAD: that every row has something on the monitor, and
-- what the menus, the kept items and the MAILBOX are read as.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local PadMailView = Kit.module("PadMailView")
local PadPcView = Kit.module("PadPcView")
local PadStoreView = Kit.module("PadStoreView")
local PcPainter = Kit.module("PcPainter")
local DRAWINGS = { Kit.module("PcPictures"), Kit.module("PadIcons"), Kit.module("OptionIcons") }

local function hasDrawing(name)
  for _, from in ipairs(DRAWINGS) do
    if from[name] then return true end
  end
  return false
end
for scene, things in pairs(PcPainter.SCENES) do
  for _, thing in ipairs(things) do t.check(hasDrawing(thing[1]), scene .. " has its " .. thing[1]) end
end

local RomText = { plain = function(key) return key end, key = function(key, index) return key .. index end }

-- The menus.
local ROOT = { { id = "storage", label = "BILL's PC" }, { id = "player", label = "RED's PC" },
  { id = "hall", label = "HALL OF FAME" }, { id = "own", label = "MINE" }, { id = "quit", label = "LOG OFF" } }
local MONS = { { id = "withdraw", label = "WITHDRAW", desc = "Take\none." }, { id = "deposit", label = "DEPOSIT" },
  { id = "move", label = "MOVE" }, { id = "move_items", label = "ITEMS" }, { id = "quit", label = "SEE YA!" } }
local menu = { mode = "root", cursor = 2, _status = "Which PC?", _rootEntries = function() return ROOT end,
  _storageOptions = function() return MONS end }
local order = { "item_storage", "mailbox", "decoration", "turn_off" }
local pc = PadPcView.new({ RomText = RomText, PlayerPc = { topOrder = function() return order end } })

local function hasScenes(view, rows, what)
  t.equal(#view.rows, rows, "the rows of " .. what)
  for _, row in ipairs(view.rows) do
    t.check(row.name == "MINE" or PcPainter.SCENES[row.scene], what .. ": " .. row.name .. " is on the monitor")
  end
end
local view = pc:of(menu)
hasScenes(view, 5, "the PC")
t.equal(view.title .. view.chosen .. view.rows[4].words, "PC2Added by another mod.", "a row nobody knows is there too")
menu._select = true
t.equal(pc:of(menu).rows[1].words, "Which PC?", "what a script asks is under the rows")
for mode, page in pairs({ player_pc = { 4, "RED's PC" }, item_storage = { 4, "gText_ItemStorage" },
  storage_menu = { 5, "BILL's PC" } }) do
  menu.mode = mode
  view = pc:of(menu)
  hasScenes(view, page[1], mode)
  t.equal(view.title, page[2], "the name of " .. mode)
end
menu.mode = "storage_menu"
t.equal(pc:of(menu).rows[1].words, "Take one.", "the game's words, on one line")
menu.mode, menu._status = "msg", "The PC\nis full."
view = pc:of(menu)
t.check(view.said.text == "The PC is full." and #view.rows == 5, "it speaks over the list that was there")
menu.mode = "rse_child"
t.check(PadPcView.knows(menu) and pc:of(menu) == nil, "under another page there is nothing to draw")
menu.mode = "another"
t.check(not PadPcView.knows(menu), "a page nobody knows is the engine's")

-- The items kept in it.
local kept = {}
for index = 1, 8 do kept[index] = { id = index, qty = index } end
local ItemsData = { displayName = function(id) return "ITEM " .. id end, toNumericId = function(id) return id end,
  description = function(id) return "It is\n" .. id .. "." end }
local store = PadStoreView.new({ RomText = RomText, ItemsData = ItemsData,
  BagChrome = { returnIconIndex = function() return 99 end },
  Storage = { ensure = function() return { items = kept } end } })
local items = { state = "list", scroll = 5, row = 2 }
view = store:of(items)
t.equal(view.above .. " " .. view.cursor .. " " .. view.card.name .. " " .. view.card.text, "2 6 ITEM 8 It is 8.",
  "the last item")
items.row = 3
view = store:of(items)
t.check(view.rows[6].isWay and #view.rows == 6, "and CANCEL after it")
t.check(view.card.icon == 99 and #view.keys == 1, "CANCEL's card")
items.row, items.state, items.quantity, items._message = 0, "quantity", 2, "How\nmany?"
view = store:of(items)
t.equal(view.question.text .. view.question.quantity .. view.question.note, "How many?2of 6", "how many")
items.state, items._toss, items.yesCursor = "yesno", true, 2
view = store:of(items)
t.check(view.title == "gText_TossItem" and view.question.cursor == 2 and #view.question.answers == 2, "is it sure")
items.state = "remove"
t.equal(store:of(items).message, "How many?", "what it says")
store.above = 0
items.state, items.swapFrom, items.scroll, items.row = "swap", 1, 0, 3
view = store:of(items)
t.check(view.moving == 2 and view.card.name == "ITEM 2", "the one that moves keeps its card")
t.check(not PadStoreView.knows({ state = "another" }), "a state nobody knows is the engine's")

-- The MAILBOX.
local pool = { [7] = { itemId = 121, playerName = "MAY" }, [8] = {}, [9] = { itemId = 122, playerName = "WALLY" } }
local mail = PadMailView.new({ RomText = RomText, ItemsData = ItemsData, Mail = { PARTY_SIZE = 6, MAIL_COUNT = 9,
  pool = function() return pool end, isEmpty = function(letter) return not letter.itemId end } })
local box = { state = "list", scroll = 0, row = 1, optCursor = 1 }
view = mail:of(box)
t.equal(view.count .. " " .. view.writer .. " " .. view.kind, "3 WALLY ITEM 122", "an empty place is no letter")
box.row = 2
view = mail:of(box)
t.check(view.letter == nil and view.keys[1][2] == "Back", "CANCEL has no letter")
box.row, box.state, box._status = 0, "options", "What to do?"
t.check(mail:of(box).actions[4] and mail:of(box).said == nil, "what can be done takes the list's place")
box.state, box.yesCursor = "confirm", 2
t.check(mail:of(box).said.cursor == 2 and mail:of(box).said.answers[2] == "gText_No", "YES and NO")
t.check(PadMailView.isUnder({ state = "reading" }) and not PadMailView.knows({ state = "another" }), "its states")

t.finish()
