-- START in the POKéPAD's bag without the game: the three orders, what they do
-- to the pocket, and the buttons.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local PadBagSort, PadBagKinds = Kit.module("PadBagSort"), Kit.module("PadBagKinds")

-- The kinds.
local function before(a, b, what) t.check(PadBagKinds.place(a) < PadBagKinds.place(b), what) end
before(13, 22, "POTION before SUPER POTION")
before(19, 14, "HP before status")
before(24, 86, "REVIVE before REPEL")
before(86, 83, "REPEL before SUPER REPEL")
before(84, 95, "REPELS before stones")
before(98, 703, "stones before what is held")
before(709, 723, "held items before their Berries")
before(740, 745, "a later one of Advance Items after them")
before(745, 110, "and before what is sold")
before(4, 1, "POKé BALL before MASTER BALL")
before(376, 5000, "one nobody knows goes last")
before(5000, 5001, "by its number")

local pockets, playing
local menu = { mode = "list", pocketIdx = 1, cursor = 4, scroll = 2, _bag = {} }
local shown = "ITEMS"
local function isHeld(id) return id >= 179 and id <= 225 end
function menu.currentPocket() return shown end
-- As Advance Items does: HELD_ITEMS is a part of ITEMS.
function menu.list()
  local out = {}
  for _, slot in ipairs(pockets[shown == "HELD_ITEMS" and "ITEMS" or shown]) do
    if shown == "KEY_ITEMS" or isHeld(slot.id) == (shown == "HELD_ITEMS") then
      out[#out + 1] = { id = slot.id, qty = slot.qty, name = slot.name or ("N%03d"):format(999 - slot.id) }
    end
  end
  return out
end
local engine = {
  BagSkin = { _st = { scroll = { 2 } } }, Kit = { playSe = function(name) playing = name end },
  ItemsData = { toNumericId = function(id) return id end,
    BAG_MODEL = { sortHmsFirst = { TM_CASE = true }, sortById = {} } },
}
local function fill()
  pockets = {
    ITEMS = { { id = 95, qty = 1 }, { id = 200, qty = 1 }, { id = 13, qty = 5 }, { id = 187, qty = 2 },
      { id = 86, qty = 9 }, { id = 13, qty = 99 } },
    KEY_ITEMS = { { id = 265, qty = 1 }, { id = 259, qty = 1 } },
    TM_CASE = { { id = 289, qty = 1 }, { id = 290, qty = 1 } },
  }
  menu._bag.pockets = pockets
end
local function order(pocket)
  local out = {}
  for index, slot in ipairs(pockets[pocket or "ITEMS"]) do out[index] = slot.id .. "x" .. slot.qty end
  return table.concat(out, " ")
end
local sort = PadBagSort.new(engine)
local function press(button)
  return sort:handleInput(menu, { wasPressed = function(_, key) return key == button end })
end

fill()
local was = order()
t.check(not press("a") and not press("select"), "without START the buttons are the bag's")
t.check(press("start") and sort:isOpen(), "START asks for an order")
t.equal(table.concat(sort.ways, " "), "TYPE NAME AMOUNT", "of three")
t.check(press("down") and press("b") and not sort:isOpen(), "B closes it")
t.equal(order(), was, "with the pocket as it was")

press("start")
t.equal(sort:preview(menu.list())[1].id, 13, "the list shows the order before it is kept")
press("a")
t.equal(order(), "13x5 200x1 13x99 187x2 86x9 95x1", "by type, and what is in the other pocket stays in its place")
t.equal(menu.cursor .. menu.scroll .. engine.BagSkin._st.scroll[1], "100", "from the top")
t.equal(playing, "SE_SELECT", "with a sound")

fill()
press("start")
press("down")
press("a")
t.equal(order(), "95x1 200x1 86x9 187x2 13x5 13x99", "by name")
fill()
press("start")
for _ = 1, 5 do press("down") end
press("a")
t.equal(order(), "13x99 200x1 86x9 187x2 13x5 95x1", "by how many, and the last one is the last")

fill()
shown = "HELD_ITEMS"
press("start")
press("down")
press("down")
press("a")
t.equal(order(), "95x1 187x2 13x5 200x1 86x9 13x99", "the held ones in order, the others in their places")

shown = "KEY_ITEMS"
press("start")
t.equal(#sort.ways, 2, "there is one of each key item")
press("start")
t.check(not sort:isOpen(), "START closes it too")
press("start")
press("a")
t.equal(order("KEY_ITEMS"), "259x1 265x1", "the BICYCLE before a ticket")

shown = "TM_CASE"
t.check(not press("start"), "the engine sorts the machines")
shown, menu.mode = "KEY_ITEMS", "action"
t.check(not press("start"), "nor in the menu of an item")
menu.mode = "list"
table.remove(pockets.KEY_ITEMS)
t.check(not press("start"), "nor with one item alone")
t.check(not sort:apply(pockets, { { id = 1, qty = 1 } }, "TYPE"), "what is not in the bag moves nothing")

t.finish()
