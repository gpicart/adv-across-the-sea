-- The keyboard for names and remembering a move, on the POKéPAD: what is read
-- of the engine's, and the buttons that are ours.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local PadNames = Kit.module("PadNames")
local PadRelearn = Kit.module("PadRelearn")

local function pressing(...)
  local down = {}
  for _, button in ipairs({ ... }) do down[button] = true end
  return { wasPressed = function(_, button) return down[button] == true end, isDown = function() return false end }
end

-- The engine's: SELECT goes to the next page.
local state
local function select(input)
  if input:wasPressed("select") then state.swapTo, state.swapT = state.page % #state.pages + 1, 0 end
end
local function turned(page, button)
  state = { page = page, pages = { {}, {}, {} } }
  return PadNames.turn(state, pressing(button), select) and state.swapTo
end
t.equal(turned(1, "r"), 2, "R goes to the next letters")
t.equal(turned(3, "r"), 1, "and round")
t.equal(turned(1, "l"), 3, "L goes to the ones before")
t.equal(turned(2, "l"), 1, "one at a time")
t.equal(turned(1, "a"), nil, "A does not turn")

-- What is drawn.
local pages = { { id = "UPPER", rows = { { "A", "B" }, { "C", "D" } } }, { id = "LOWER", rows = {} } }
local function read(more)
  local own = { title = "NAME?", template = "NICKNAME", name = "AB", maxLen = 10, pages = pages, page = 1, row = 2,
    col = 1, btn = 1, monGender = 1 }
  for key, value in pairs(more or {}) do own[key] = value end
  return PadNames.view(own)
end
local view = read()
t.equal(view.kind .. view.sign .. view.row .. view.column, "NICKNAME♀21", "a POKéMON's, with the cursor on C")
t.check(view.button == nil and view.hasMap, "not on a button, and over the map")
view = read({ col = 3, btn = 3, hold = true })
t.check(view.row == nil and view.button == 3 and not view.hasMap, "on OK, in an opening")
view = read({ template = "PLAYER", title = "" })
t.equal(view.kind .. tostring(view.title) .. tostring(view.sign), "YOUR NAMEnilnil", "the player's")
t.equal(read({ template = "OTHER" }).kind, "NAME", "one nobody knows")
t.equal(read({ pcPages = { "One.", "Two." }, pcPage = 2 }).said, "Two.", "what is said at the end")

-- Remembering: the list has no row to leave.
local menu = { cursor = 1, state = "list", moves = function() return { 10, 20, 30 } end }
local relearn = setmetatable({ list = { chosen = 1, top = 0 }, engine = { Kit = { playSe = function() end } },
  arrows = Kit.module("HeldArrows").new() }, PadRelearn)
t.check(relearn:walk(menu, pressing("up")), "up is ours")
t.equal(menu.cursor, 3, "and goes from the first to the last")
relearn:walk(menu, pressing("down"))
t.equal(menu.cursor, 1, "down goes round")
t.check(not relearn:walk(menu, pressing("a")), "A is the engine's")
menu.moves = function() return {} end
t.check(relearn:walk(menu, pressing("down")) and menu.cursor == 1, "with none, there is nowhere to go")
t.equal(relearn:said(menu), nil, "nothing is asked while a move is chosen")

t.finish()
