-- What MODS shows on the POKéPAD, read from the engine's manager
-- (mods/ManagerState.lua): its rows, a mark for each, the card of the one
-- under the cursor and what the buttons do.  No drawing.
local PadModsView = {}

-- The engine marks its rows with a letter; on PROFILES "!" is the live one.
local MARKS = { ["!"] = "failed", ["?"] = "needs", ["."] = "waits", ["-"] = "off", [" "] = "on" }
local STATES = { failed = "It failed", needs = "Needs another mod", off = "Off", on = "On" }
local PROFILES = {
  saveAs = "Keeps which mods are on now, their options and their order, under a name.",
  exportProfile = "Writes the profile in use to a file, to share it.",
  importProfile = "Reads the files left in the folder profiles.",
  adhoc = "No profile: the mods as you have them.",
}
local ORDER = "The order of the mods."
local MODS, PROFILE, ERRORS = 1, 2, 3

function PadModsView.markOf(manager, mod)
  local mark = MARKS[manager:glyphFor(mod)] or "on"
  if mark == "waits" then return mod.enabled and "goes on" or "goes off" end
  return mark
end

function PadModsView.stateOf(manager, mod)
  local mark = PadModsView.markOf(manager, mod)
  if mark == "goes on" then return "Will be on" end
  if mark == "goes off" then return "Will be off" end
  if mod.enabled and mark == "off" then return "Not for this game" end
  return STATES[mark]
end

-- What a mod says of itself, or why it is not working.
function PadModsView.wordsOf(mod)
  return mod.error or mod.note or mod.description or ""
end

-- `isWhole`: with all it says, which is read with left and right.
function PadModsView.cardOf(manager, mod, isWhole)
  return { name = mod.name or mod.id, note = "Version " .. (mod.version or "?"),
    state = PadModsView.stateOf(manager, mod), mark = PadModsView.markOf(manager, mod),
    words = PadModsView.wordsOf(mod), above = isWhole and manager.descScroll - 1 }
end

local function profileCard(row)
  if row.profile then
    local count = 0
    for _, isOn in pairs(row.profile.enabled or {}) do if isOn then count = count + 1 end end
    return { name = row.profile.name, note = count .. " mods on", words = "A puts these mods and their options in." }
  end
  for kind, words in pairs(PROFILES) do if row[kind] then return { words = words } end end
end

-- What a restart will change.
local function pendingCard(manager)
  local lines = {}
  for _, mod in ipairs(manager:stagedList()) do
    lines[#lines + 1] = (mod.enabled and "ON: " or "OFF: ") .. (mod.name or mod.id)
  end
  if manager.orderPending then lines[#lines + 1] = ORDER end
  return { name = "After restarting", words = table.concat(lines, "\n") }
end

local function rowOf(manager, row)
  local label = tostring(row.label or ""):gsub("[%[%]#]", "") -- the font has none of these
  local moved = label:match("^< (.+) >$")
  return { label = moved or label, isHeader = row.header, canMove = row.adjust ~= nil, isInert = row.inert,
    mark = row.mod and PadModsView.markOf(manager, row.mod) or row.profile and row.glyph == "!" and "on" or nil }
end

local function rowsOf(manager)
  local out = {}
  for index, row in ipairs(manager:rowsForScreen()) do out[index] = rowOf(manager, row) end
  return out
end

-- The errors, each whole: the engine cuts them for a narrower screen.
local function errorsOf(manager)
  local mod, out = manager.screen == "errors" and manager.currentMod, {}
  if mod and mod.error then out[1] = mod.error end
  for _, text in ipairs(manager.status.errors or {}) do out[#out + 1] = tostring(text) end
  return #out > 0 and table.concat(out, "\n") or "Nothing went wrong."
end

local function listKeys(manager)
  local row = manager:focusedRow() or {}
  if manager.tab == ERRORS then return { { "^v", "Read" }, { "<>", "Page" }, { "B", "Back" } } end
  if row.profile then return { { "A", "Use" }, { "SELECT", "Rename" }, { "START", "Delete" } } end
  if manager.tab == PROFILE then return { { "A", "Choose" }, { "<>", "Page" }, { "B", "Back" } } end
  if manager.restartPending then return { { "A", "Open" }, { "SELECT", "On/Off" }, { "START", "Apply" } } end
  return { { "A", "Open" }, { "SELECT", "On/Off" }, { "<>", "Page" }, { "B", "Back" } }
end

local function detailKeys(manager)
  local row = manager:focusedRow() or {}
  return { { "A", "Choose" }, { "<>", row.adjust and "Move" or "Read" }, { "B", "Back" } }
end

-- How far down a text with a cursor of the engine's is, from 0 to 1.
local function shareOf(manager)
  local count = #manager:rowsForScreen()
  return count > 1 and (manager.cursor - 1) / (count - 1) or 0
end

local SCREENS = {}

function SCREENS.list(manager)
  if manager.tab == ERRORS then
    return { shape = "text", words = errorsOf(manager), share = shareOf(manager), keys = listKeys(manager) }
  end
  local row, card = manager:focusedRow() or {}, nil
  if manager.tab == MODS and row.mod then card = PadModsView.cardOf(manager, row.mod) end
  if manager.tab == PROFILE then card = profileCard(row) end
  return { shape = "list", rows = rowsOf(manager), card = card, keys = listKeys(manager) }
end

function SCREENS.detail(manager)
  local mod = manager.currentMod
  return { shape = "choices", title = mod.name or mod.id, rows = rowsOf(manager), keys = detailKeys(manager),
    card = PadModsView.cardOf(manager, mod, true) }
end

function SCREENS.apply(manager)
  return { shape = "choices", title = "CHANGES", rows = rowsOf(manager), card = pendingCard(manager),
    keys = { { "A", "Choose" }, { "B", "Back" } } }
end

function SCREENS.options(manager)
  local mod = manager.currentMod
  return { shape = "options", title = mod.name or mod.id, options = manager.optionRows or {},
    keys = { { "<>", "Change" }, { "A", "Choose" }, { "B", "Back" } } }
end

function SCREENS.errors(manager)
  return { shape = "text", title = "ERRORS", words = errorsOf(manager), share = shareOf(manager),
    keys = { { "^v", "Read" }, { "B", "Back" } } }
end

function SCREENS.permissions(manager)
  local lines = { "What its author says it does. Nobody checks it." }
  for _, row in ipairs(manager:rowsForScreen()) do lines[#lines + 1] = "- " .. row.label end
  return { shape = "text", title = "PERMISSIONS", words = table.concat(lines, "\n"), share = shareOf(manager),
    keys = { { "B", "Back" } } }
end

local function saidOf(manager, prompt)
  if prompt then return { text = ("%s  %d"):format(prompt.title, prompt.value) } end
  local overlay = manager.overlay
  if not overlay then return end
  return { text = table.concat(overlay.lines or {}, " "), cursor = overlay.index,
    isQuestion = overlay.kind == "confirm" }
end

-- Nil on a screen this mod does not know.  `prompt`: how many, when it asks.
function PadModsView.read(manager, prompt)
  local screen = SCREENS[manager.screen]
  if not screen or manager.screen ~= "list" and manager.screen ~= "apply" and not manager.currentMod then return end
  local view = screen(manager)
  view.title = manager.banner or view.title or "MODS"
  view.tab = manager.screen == "list" and not manager.banner and manager.tab or nil
  view.chosen, view.notice, view.said = manager.cursor, manager.notice, saidOf(manager, prompt)
  return view
end

return PadModsView
