-- What OPTIONS opens, on the POKéPAD: the names of the keys, the lists of
-- SHADER FX, and what MODS reads from the engine's manager.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local PadAnswers = Kit.module("PadAnswers")
local PadBindings = Kit.module("PadBindings")
local PadModsView = Kit.module("PadModsView")
local PadShaders = Kit.module("PadShaders")

-- CONTROLS.
local NAMES = { ["Z/A"] = "Z A", ["ESC/START"] = "ESC START", ["//A"] = "/ A", ["/"] = "/ nil", Z = "Z nil" }
for text, want in pairs(NAMES) do
  local key, pad = PadBindings.split(text)
  t.equal(key .. " " .. tostring(pad), want, "the key and the button of " .. text)
end

-- YES and NO side by side.
local held = "right"
local across = PadAnswers.sideways({ wasPressed = function(_, name) return name == held end, own = "own" })
t.check(across:wasPressed("down") and not across:wasPressed("up"), "right is down")
held = "up"
t.check(across:wasPressed("up") and not across:wasPressed("a") and across.own == "own", "up is still up")

-- SHADER FX.
local list, box = { items = {} }, { onChoose = function() end }
t.equal(select(2, PadShaders.read({ list })), nil, "a list asks nothing")
local under, asked = PadShaders.read({ {}, list, box })
t.check(under == list and asked == box, "a question is over its list")
t.equal(PadShaders.read({}), nil, "and with nothing there is none")

-- MODS.
local mods = {
  { id = "one", name = "One", version = "1.0", enabled = true, description = "Does one thing.", glyph = " " },
  { id = "two", name = "Two", enabled = false, glyph = "-" },
  { id = "three", name = "Three", enabled = false, glyph = ".", error = "it broke" },
  { id = "four", name = "Four", enabled = true, glyph = "-" },
}
local rows
local manager = { screen = "list", tab = 1, cursor = 2, descScroll = 1, status = { errors = {} },
  glyphFor = function(_, mod) return mod.glyph end, rowsForScreen = function() return rows end,
  stagedList = function() return { mods[1], mods[3] } end }
function manager:focusedRow() return rows[self.cursor] end
local function read(prompt) return PadModsView.read(manager, prompt) end

rows = { { header = true, label = "GAMEPLAY" }, { mod = mods[1], label = "One" }, { mod = mods[2], label = "Two" },
  { mod = mods[3], label = "Three" }, { mod = mods[4], label = "Four" } }
local view = read()
t.equal(view.shape .. view.tab .. view.chosen, "list12", "the first tab")
t.check(view.rows[1].isHeader and not view.rows[1].mark, "a header has no mark")
t.equal(view.rows[2].mark .. " " .. view.rows[3].mark .. " " .. view.rows[4].mark, "on off goes off", "their marks")
t.equal(view.card.note .. ": " .. view.card.state .. ", " .. view.card.words, "Version 1.0: On, Does one thing.",
  "the card of the one under the cursor")
manager.cursor = 4
t.equal(read().card.state .. ", " .. read().card.words, "Will be off, it broke", "why one does not work")
manager.cursor = 5
t.equal(read().card.state, "Not for this game", "on, and left out")
manager.restartPending = true
t.equal(read().keys[3][2], "Apply", "START applies what waits")
manager.overlay = { kind = "confirm", lines = { "DISABLE", "BOTH?" }, index = 2 }
t.equal(read().said.text .. read().said.cursor, "DISABLE BOTH?2", "a question on one line")
t.equal(read({ title = "HOW MANY?", value = 3 }).said.text, "HOW MANY?  3", "how many, over it")
manager.overlay, manager.banner = nil, "SAFE MODE"
t.equal(read().title .. tostring(read().tab), "SAFE MODEnil", "a warning takes the bar")
manager.banner = nil

manager.tab, manager.cursor = 2, 1
rows = { { profile = { name = "MINE", enabled = { one = true, two = false } }, label = "MINE", glyph = "!" },
  { saveAs = true, label = "SAVE" }, { adhoc = true, label = "[AD-HOC]" } }
t.equal(read().rows[1].mark .. read().card.note, "on1 mods on", "the profile in use")
t.equal(read().rows[3].label, "AD-HOC", "the font has no brackets")
manager.cursor = 2
t.check(read().card.words:find("under a name"), "what a row does")

manager.tab = 3
rows = { { label = "NO ERRORS" } }
t.equal(read().words, "Nothing went wrong.", "no errors")
rows = { {}, {}, {} }
manager.status.errors = { "a", "b" }
t.equal(read().words .. read().share, "a\nb0.5", "each on its line, and halfway down")

manager.screen, manager.currentMod, manager.descScroll, manager.cursor = "detail", mods[1], 3, 1
rows = { { label = "< LOAD #2/4 >", adjust = function() end }, { label = "GH", inert = true } }
view = read()
t.equal(view.title .. " " .. view.rows[1].label .. " " .. view.card.above, "One LOAD 2/4 2", "one mod")
t.check(view.rows[1].canMove and view.rows[2].isInert and view.keys[2][2] == "Move", "it can change its place")
manager.screen = "apply"
t.equal(read().card.words, "ON: One\nOFF: Three", "what a restart changes")
manager.screen, manager.optionRows = "options", { "row" }
t.equal(read().options[1], "row", "its options")
manager.screen, rows = "permissions", { { label = "USES THE NETWORK" } }
t.check(read().words:find("- USES THE NETWORK", 1, true), "what it says it does")
manager.screen = "another"
t.equal(read(), nil, "a screen nobody knows is the engine's")

t.finish()
