-- The BOXES of POKéMON on the POKéPAD: several moved at once, the items they
-- hold, choosing a box, and what each button says it does.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local BoxGroup = Kit.module("BoxGroup")
local BoxItems = Kit.module("BoxItems")
local HeldArrows = Kit.module("HeldArrows")
local PadBoxKeys = Kit.module("PadBoxKeys")
local PadBoxPicker = Kit.module("PadBoxPicker")
local PadBoxView = Kit.module("PadBoxView")
local PadBoxes = Kit.module("PadBoxes")

local function boxes()
  return { { name = "BOX 1", mons = { "A", "B", "C", nil, "E" } },
    { name = "BOX 2", mons = { [2] = "Z", [30] = "Y" } } }
end
local function inBox(box)
  local out = {}
  for slot = 1, 30 do
    if box.mons[slot] then out[#out + 1] = slot .. box.mons[slot] end
  end
  return table.concat(out, " ")
end
local function groupOf(...)
  local group = BoxGroup.new()
  for _, slot in ipairs({ ... }) do group:toggle(1, slot) end
  return group
end

-- Several at once.
local all = boxes()
t.check(groupOf(3, 1):put(all, 2, 1), "they fit")
t.equal(inBox(all[2]), "1C 2Z 3A 30Y", "in the order they were marked, round who was there")
t.equal(inBox(all[1]), "2B 5E", "and the others stay")
all = boxes()
groupOf(1, 2):put(all, 2, 29)
t.equal(inBox(all[2]), "1B 2Z 29A 30Y", "past the end it goes on from the start")
all = boxes()
groupOf(1, 2, 3):put(all, 1, 2)
t.equal(inBox(all[1]), "2A 3B 4C 5E", "their own places are free for them")
all = boxes()
for slot = 1, 29 do all[2].mons[slot] = "x" end
t.check(not groupOf(1):put(all, 2, 1), "a full box has no room")
t.equal(inBox(all[1]), "1A 2B 3C 5E", "and nobody left")
all[2].mons[30], all[2].mons[29] = nil, nil
t.check(not groupOf(1, 2, 3):put(all, 2, 1) and inBox(all[1]) == "1A 2B 3C 5E", "nor with room for some of them")
local group = groupOf(1, 2, 1)
t.check(#group.marked == 1 and group:indexOf(1, 2) == 1 and not group:indexOf(2, 2), "marked again is not marked")

-- The items.
local one, other = { heldItem = 5, item = 5 }, { heldItem = 0, item = 0 }
BoxItems.swap(one, other)
t.check(BoxItems.of(one) == nil and other.heldItem == 5 and other.item == 5, "an item goes to the other")
one.heldItem, one.item = 7, 7
BoxItems.swap(one, other)
t.check(BoxItems.of(one) == 5 and BoxItems.of(other) == 7, "and two change places")
t.equal(BoxItems.of(nil), nil, "nobody holds nothing")

-- Choosing one of the fourteen.
for _, step in ipairs({ { 1, 1, 6 }, { 6, 1, 11 }, { 11, 1, 1 }, { 10, 1, 5 }, { 5, -1, 10 }, { 1, -1, 11 } }) do
  t.equal(PadBoxPicker.beside(step[1], step[2], 14), step[3], "beside " .. step[1])
end

-- The arrows, held.
local down, now = {}, {}
local input = { isDown = function(_, key) return down[key] end, wasPressed = function(_, key) return now[key] end }
local arrows = HeldArrows.new({ left = "left", down = "down" })
now.left, down.left = true, true
t.equal(arrows:asked(input), "left", "pressed")
now.left = nil
t.equal(arrows:asked(input), nil, "held a moment")
arrows:tick(0.4)
t.equal(arrows:asked(input), "left", "held on")
down.left = nil
arrows:tick(0.4)
arrows:asked(input)
t.equal(arrows.held, 0, "let go")

-- What the buttons say.
local function keys(seen)
  local out = {}
  seen.mode = seen.mode or "browse"
  for index, key in ipairs(PadBoxKeys.of(seen)) do out[index] = key[2] end
  return table.concat(out, ", ")
end
t.equal(keys({ isMon = true }), "Move, Several", "on a POKéMON")
t.equal(keys({ isMon = true, mode = "party_drawer" }), "Choose, Move", "in the team")
t.equal(keys({}), "Box, Back", "on an empty place")
t.equal(keys({ isMon = true, isItems = true }), "Choose", "with no item to move")
t.equal(keys({ isMon = true, isItems = true, hasItem = true }), "Move item", "with one")
t.equal(keys({ isHolding = true, isMon = true }), "Change, Box", "over another one")
t.equal(keys({ isHolding = true, mode = "party_drawer" }), "Put it, Box", "over a free place of the team")
t.equal(keys({ lifted = true }), "Give it, Leave it", "with an item in the hand")
t.equal(keys({ isMarking = true }), "Mark, Take", "marking")
t.equal(keys({ isMarking = true, isCarrying = true }), "Put them, Box", "carrying")
t.equal(keys({ mode = "pick_box", isDeposit = true }), "Store, Box, Back", "storing")
t.equal(keys({ mode = "action_menu" }), "Choose, Back", "on a list")
t.equal(keys({ mode = "message" }), "", "nothing while the game speaks")

-- Whom the cursor is on.
local menu = { mode = "browse", cursorSlot = 2, partyCursor = 1,
  _session = { party = { "T" }, storage = { currentBox = 1, boxes = boxes() } } }
t.equal(PadBoxView.under(menu), "B", "in the box")
menu.cursorSlot = 0
t.equal(PadBoxView.under(menu), nil, "on its name")
menu.mode, menu.drawerOpen = "party_drawer", true
t.equal(PadBoxView.under(menu), "T", "in the team")
t.check(not PadBoxView.knows({ mode = "markings" }), "what nobody knows is the engine's")

-- The POKéPAD's row for them.
local function rowFor(session)
  local entries = {}
  PadBoxes.addRow({ engine = {} }, entries, session)
  return entries[1] and entries[1].id
end
t.equal(rowFor({ party = { "T" } }), "box", "with a team there is a BOX")
t.equal(rowFor({ party = { "T" }, frontier = { challengeStatus = 0 } }), "box", "also in the Battle Frontier")
t.equal(rowFor({ party = { "T" }, frontier = { challengeStatus = 1 } }), nil, "but not with a lent team")
t.equal(rowFor({ party = {} }), nil, "nor with nobody")

t.finish()
