-- The POKéPAD's bag without the game: which rows are in sight, what each row
-- and card say, and when the bag is the POKéPAD's.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local PadBagView, PadBag = Kit.module("PadBagView"), Kit.module("PadBag")
local MoveCategory = Kit.module("MoveCategory")
local PadBagKeys = Kit.module("PadBagKeys")

-- The rows out of sight: moved only as far as the cursor needs.
t.equal(PadBagView.above(0, 1, 3), 0, "a short list stays")
t.equal(PadBagView.above(0, 6, 20), 0, "the sixth is in sight")
t.equal(PadBagView.above(0, 7, 20), 1, "the seventh pushes the list by one")
t.equal(PadBagView.above(10, 5, 20), 4, "going up brings the row to the top")
t.equal(PadBagView.above(18, 20, 20), 14, "no gap under the last one")
t.equal(PadBagView.above(9, 2, 2), 0, "nor after items are gone")

local POTION = { id = 13, name = "POTION", qty = 5, description = "Restores\nHP.", info = { importance = 0 } }
local BIKE = { id = 259, name = "MACH BIKE", qty = 1, description = "Fast.", info = { importance = 1 } }
local TM = { id = 289, name = "TM01", qty = 2, description = "Snow-and-\nwind.", info = { importance = 0 } }
local NEW = { id = 755, name = "TM55", qty = 1, description = "NEW KISS\nFAIRY  POWER 50", info = { importance = 0 } }
local HM = { id = 339, name = "HM01", qty = 1, description = "Cuts.", info = { importance = 1 } }
local WORDS = { gText_CloseBag = "CLOSE BAG", gText_ConfirmTossItems = "Toss\n%d?", gText_Yes = "YES", gText_No = "NO",
  gText_PokedollarVar1 = "$%d" }

local pockets = { ITEMS = { POTION }, TM_CASE = { TM, HM }, KEY_ITEMS = { BIKE } }
local engine = {
  RomText = {
    plain = function(key, vars)
      return ((WORDS[key] or key):gsub("%%d", tostring(vars.stringVars[2] or vars.stringVars[1])))
    end,
    at = function() return "the field." end,
  },
  ItemsData = {
    BAG_POCKET_ORDER = { "ITEMS", "TM_CASE", "KEY_ITEMS" }, POCKET_LABEL = { ITEMS = "ITEMS" },
    BAG_MODEL = { sortHmsFirst = { TM_CASE = true }, sortById = {} },
    toNumericId = function(id) return id end,
  },
  SummaryData = { moveDescription = function() return "It\nheals." end },
  Pokemon = { moveFromTmItem = function(id) return id - 288 end,
    moveName = function(move) return move == 1 and "FOCUS PUNCH" or "CUT" end,
    battleMove = function(move)
      return move == 1 and { type = 1, power = 150, accuracy = 100 } or { power = 0 }
    end },
  BagChrome = { returnIconIndex = function() return 377 end },
  BagSkin = { _st = { scroll = {} }, LOCATION = { shop = 3 },
    ACTION_TEXT = { USE = "use", SET = "register", DESELECT = "deselect" } },
}
local split -- what Advance Split exports
local categories = MoveCategory.new(function() return split end)
local view = PadBagView.new(engine, categories)
local menu = { mode = "list", cursor = 1, pocketIdx = 1, tossQty = 3, _session = {} }
function menu.currentPocket() return engine.ItemsData.BAG_POCKET_ORDER[menu.pocketIdx] end
function menu.list() return pockets[menu.currentPocket()] end

local function at(pocket, cursor, mode)
  menu.pocketIdx, menu.cursor, menu.mode = pocket, cursor, mode or "list"
  return view:of(menu)
end

local function said(keys)
  local out = {}
  for index, key in ipairs(keys) do out[index] = key[1] end
  return table.concat(out, " ")
end

local seen = at(1, 1)
t.equal(seen.rows[1].note, "x5", "an item says how many there are")
t.equal(seen.rows[2].name, "CLOSE BAG", "the way out is the last row")
t.equal(seen.card.text, "Restores HP.", "the card's words are on one line")
t.equal(said(seen.keys), "A SELECT B", "it can be moved")
t.equal(said(PadBagKeys.of(menu, true, 2, engine.ItemsData.BAG_MODEL)), "A SELECT START B",
  "and two can be put in order")
t.equal(tostring(seen.tabs[1].before) .. tostring(seen.tabs[3].after), "<>", "the arrows are beside the tabs")
t.equal(said(at(1, 2).keys), "A B", "the way out cannot")
t.equal(at(1, 2).card.icon, 377, "and has the game's arrow")

seen = at(2, 1)
t.equal(seen.rows[1].name .. " " .. seen.rows[1].note, "FOCUS PUNCH TM01", "a TM says its move")
t.equal(seen.card.name .. " " .. seen.card.move.name .. " " .. seen.card.note,
  "TM01 FOCUS PUNCH x2", "and so does its card")
t.equal(seen.card.move.type .. " " .. seen.card.move.power .. " " .. seen.card.move.accuracy, "1 150 100",
  "with its type and numbers")
t.equal(at(2, 2).card.move.power .. at(2, 2).card.move.accuracy, "------", "a move with neither has dashes")
t.equal(at(2, 2).card.note, nil, "there is only one of an HM")
t.equal(said(seen.keys), "A B", "the engine sorts that pocket")
t.equal(seen.card.text, "Snow-and-wind.", "the game's own machines keep their words")
t.equal(seen.card.move.category, nil, "nobody says a category without Advance Split")
split = { category = function(move) return move == 1 and "physical" or nil end }
t.equal(at(2, 1).card.move.category, "physical", "with it, the card has it")
t.equal(at(2, 2).card.move.category, nil, "but not of a move it does not know")
pockets.TM_CASE[3] = NEW
t.equal(at(2, 3).card.text, "It heals.", "a machine of another mod says what its move does")

seen = at(3, 1)
t.equal(seen.rows[1].note, nil, "nor of a key item")
t.check(not seen.rows[1].isRegistered, "not on SELECT")
menu._session.registeredItem = 259
t.check(at(3, 1).rows[1].isRegistered and at(3, 1).card.isRegistered, "on SELECT")
engine.BagSkin._st.grid = { cols = 2, cells = { { name = "USE" }, { name = "SET" }, false, { name = "CANCEL" } } }
engine.BagSkin._st.gridPos = 1
local choices = at(3, 1, "action").choices
t.equal(choices.words[1] .. " " .. choices.words[2] .. " " .. tostring(choices.words[3]), "use deselect false",
  "what can be done, on the engine's grid")
t.equal(choices.chosen, 2, "with its cursor")

menu.yesNoCursor = 1
local asked = at(1, 1, "toss_confirm")
t.equal(asked.question.text .. #asked.question.answers, "Toss 3?2", "the question, with its answers")
t.equal(at(1, 1, "toss").question.note, "of 5", "no more than there are")
t.equal(at(1, 1, "message").question, nil, "a message asks nothing")
t.check(PadBagKeys.knows({ mode = "flute_wait" }) and not PadBagKeys.knows({ mode = "new" }),
  "a new state is not ours")

-- In a shop.
menu._location, menu._session.money = "shop", 3000
seen = at(1, 1)
t.equal(said(seen.keys) .. " " .. seen.keys[1][2], "A B Sell", "in a shop A sells, and nothing is moved")
t.equal(seen.money, "$3000", "the money is in sight")
menu._sell = { state = "qty", text = "How\nmany?", qty = 2, total = function() return 300 end }
asked = at(1, 1, "sell").question
t.equal(asked.text .. " " .. asked.quantity .. " " .. asked.note, "How many? 2 $300", "how many, and for how much")
menu._sell = { state = "confirm", text = "Okay?", yesNo = 2 }
asked = at(1, 1, "sell").question
t.equal(#asked.answers .. " " .. asked.cursor, "2 2", "yes or no")
menu._sell = { state = "done", text = "Sold." }
seen = at(1, 1, "sell")
t.check(seen.message == "Sold." and not seen.question, "and what was sold")
menu._sell = { state = "new" }
t.check(not PadBagKeys.knows(menu), "a new part of a sale is not ours")

-- Where the bag stays in one pocket.
menu._location = "itempc"
seen = at(3, 1)
t.equal(seen.tabs[1].before, nil, "with no arrows")
t.equal(#seen.tabs .. " " .. seen.open .. " " .. said(seen.keys), "1 1 A B", "the item PC has one pocket")
t.equal(at(1, 1, "deposit").question.note, "of 5", "how many to store")
menu._location = "blender"
t.equal(said(at(1, 1).keys), "A", "the BERRY BLENDER lets nobody out")
menu._location = nil

-- Another mod's pocket: Advance Items' has a colour of its own.
table.insert(engine.ItemsData.BAG_POCKET_ORDER, 2, "HELD_ITEMS")
pockets.HELD_ITEMS = {}
seen = at(2, 1)
t.equal(#seen.tabs .. " " .. seen.tabs[2].color, "4 38a0a8", "HELD ITEMS has its tab")
table.remove(engine.ItemsData.BAG_POCKET_ORDER, 2)

-- When it is the POKéPAD's.
local isOn = true
local bag = PadBag.new(engine, { font = {} }, function() return isOn end, categories)
t.check(bag:suits({}), "from START")
t.check(bag:suits({ battle = true }) and bag:suits({ location = "shop" }), "in battle and in a shop")
t.check(not bag:suits({ location = "elsewhere" }), "not in a place we do not know")
isOn = false
t.check(not bag:suits({}) and not bag:suits({ battle = true }), "nor with the CLASSIC menu")

t.finish()
