-- The POKéPAD's bag without the game: which rows are in sight, what each row
-- and card say, and when the bag is the POKéPAD's.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local PadBagView, PadBag = Kit.module("PadBagView"), Kit.module("PadBag")

-- The rows out of sight: moved only as far as the cursor needs.
t.equal(PadBagView.above(0, 1, 3), 0, "a short list stays")
t.equal(PadBagView.above(0, 6, 20), 0, "the sixth is in sight")
t.equal(PadBagView.above(0, 7, 20), 1, "the seventh pushes the list by one")
t.equal(PadBagView.above(10, 5, 20), 4, "going up brings the row to the top")
t.equal(PadBagView.above(18, 20, 20), 14, "no gap under the last one")
t.equal(PadBagView.above(9, 2, 2), 0, "nor after items are gone")

local POTION = { id = 13, name = "POTION", qty = 5, description = "Restores\nHP.", info = { importance = 0 } }
local BIKE = { id = 259, name = "MACH BIKE", qty = 1, description = "Fast.", info = { importance = 1 } }
local TM = { id = 289, name = "TM01", qty = 2, description = "Strong.", info = { importance = 0 } }
local HM = { id = 339, name = "HM01", qty = 1, description = "Cuts.", info = { importance = 1 } }
local WORDS = { gText_CloseBag = "CLOSE BAG", gText_ConfirmTossItems = "Toss\n%d?", gText_Yes = "YES", gText_No = "NO" }

local pockets = { ITEMS = { POTION }, TM_CASE = { TM, HM }, KEY_ITEMS = { BIKE } }
local engine = {
  RomText = {
    plain = function(key, vars) return ((WORDS[key] or key):gsub("%%d", tostring(vars.stringVars[2]))) end,
    at = function() return "the field." end,
  },
  ItemsData = {
    BAG_POCKET_ORDER = { "ITEMS", "TM_CASE", "KEY_ITEMS" }, POCKET_LABEL = { ITEMS = "ITEMS" },
    BAG_MODEL = { sortHmsFirst = { TM_CASE = true }, sortById = {} },
    toNumericId = function(id) return id end,
  },
  Pokemon = { moveFromTmItem = function(id) return id - 288 end,
    moveName = function(move) return move == 1 and "FOCUS PUNCH" or "CUT" end },
  BagChrome = { returnIconIndex = function() return 377 end },
  BagSkin = { _st = { scroll = {} }, ACTION_TEXT = { USE = "use", SET = "register", DESELECT = "deselect" } },
}
local view = PadBagView.new(engine)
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
t.equal(said(seen.keys), "A <> SELECT B", "it can be moved")
t.equal(said(at(1, 2).keys), "A <> B", "the way out cannot")
t.equal(at(1, 2).card.icon, 377, "and has the game's arrow")

seen = at(2, 1)
t.equal(seen.rows[1].name .. " " .. seen.rows[1].note, "FOCUS PUNCH TM01", "a TM says its move")
t.equal(seen.card.name .. " " .. seen.card.move .. " " .. seen.card.note, "TM01 FOCUS PUNCH x2", "and so does its card")
t.equal(at(2, 2).card.note, nil, "there is only one of an HM")
t.equal(said(seen.keys), "A <> B", "the engine sorts that pocket")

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

local asked = at(1, 1, "toss_confirm")
t.equal(asked.question.text .. #asked.question.answers, "Toss 3?2", "the question, with its answers")
t.equal(at(1, 1, "toss").question.most, 5, "no more than there are")
t.equal(at(1, 1, "message").question, nil, "a message asks nothing")
t.check(PadBagView.knows("flute_wait") and not PadBagView.knows("sell"), "selling is not drawn yet")

-- When it is the POKéPAD's.
local isOn = true
local bag = PadBag.new(engine, { font = {} }, function() return isOn end)
t.check(bag:suits({}), "from START")
t.check(not bag:suits({ battle = true }), "not in battle")
t.check(not bag:suits({ location = "shop" }), "nor in a shop")
isOn = false
t.check(not bag:suits({}), "nor with the CLASSIC menu")

t.finish()
