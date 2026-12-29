-- What the POKéPAD's PC shows, read from the engine's: the name of the page,
-- its rows, what the one under the cursor is for, and what the PC says.
-- src/PadPcScreen.lua draws it, and src/PadPc.lua puts it in the game.
local folder = (...):gsub("[^.]+$", "")
local PadBagTalk = require(folder .. "PadBagTalk")

local PadPcView = {}
PadPcView.__index = PadPcView

local PLAIN = { color = "e8d8b0", words = "Added by another mod." }
local OFF = "c4b8e0"

-- Every row by the engine's id, with a drawing of src/PcPainter.lua.
-- `words`: what it is for, where the game does not say; `label`: the game's
-- text, where the engine keeps it to itself.
local ROOT = {
  storage = { scene = "storage", color = "f0968c", words = "Your POKéMON, in their BOXES." },
  player = { scene = "player", color = "b0dca8", words = "The items and the MAIL you keep here." },
  hall = { scene = "hall", color = "c4b4f0", words = "The teams that beat the POKéMON LEAGUE." },
  decorate = { scene = "decoration", color = "f8bccc", words = "Put your decorations in this house." },
  hire = { scene = "hire", color = "a0d8f0", words = "Clerks who work in this house." },
  quit = { scene = "off", color = OFF, words = "Turn off the PC." },
}
local PLAYER = {
  item_storage = { scene = "items", color = "fac478", label = "gText_ItemStorage",
    words = "Take out, store and toss items." },
  mailbox = { scene = "mailbox", color = "a0e0b8", label = "gText_Mailbox", words = "MAIL taken from your POKéMON." },
  decoration = { scene = "decoration", color = "f8bccc", label = "gText_Decoration",
    words = "What your room can be decorated with." },
  turn_off = { scene = "off", color = OFF, label = "gText_TurnOff", words = "Leave this PC." },
}
local ITEMS = {
  { scene = "take_item", color = "b0dca8", label = "gText_WithdrawItem" },
  { scene = "store_item", color = "96c8f0", label = "gText_DepositItem" },
  { scene = "toss_item", color = "f0968c", label = "gText_TossItem" },
  { scene = "off", color = OFF, label = "gText_Cancel" },
}
local MONS = {
  withdraw = { scene = "take_mon", color = "b0dca8" }, deposit = { scene = "store_mon", color = "96c8f0" },
  move = { scene = "move_mon", color = "fac478" }, move_items = { scene = "move_item", color = "bec4f0" },
  quit = { scene = "off", color = OFF },
}

-- `engine`: PcMenu, PlayerPc and RomText.
function PadPcView.new(engine) return setmetatable({ engine = engine }, PadPcView) end

local function row(look, name, words)
  return { name = name, scene = look.scene, color = look.color, words = PadBagTalk.flat(words or look.words or "") }
end

function PadPcView:text(key) return self.engine.RomText.plain(key) end

local function labelOf(rows, id)
  for _, each in ipairs(rows) do
    if each.id == id then return each.label end
  end
end

-- A page for each of the engine's lists: its rows and its name.
local PAGES = {}

-- A script may ask its own question over the list.
function PAGES.root(_, menu)
  local out, asked = {}, menu._select and menu._status or nil
  for index, each in ipairs(menu._rootEntries()) do out[index] = row(ROOT[each.id] or PLAIN, each.label, asked) end
  return out, "PC"
end

function PAGES.player_pc(self, menu)
  local out = {}
  for index, id in ipairs(self.engine.PlayerPc.topOrder(menu)) do
    local look = PLAYER[id] or PLAIN
    out[index] = row(look, look.label and self:text(look.label) or id)
  end
  return out, labelOf(menu._rootEntries(), "player")
end

function PAGES.item_storage(self)
  local out = {}
  for index, look in ipairs(ITEMS) do
    out[index] = row(look, self:text(look.label),
      self:text(self.engine.RomText.key("sItemStorage_OptionDescriptions", index - 1)))
  end
  return out, self:text(PLAYER.item_storage.label)
end

function PAGES.storage_menu(_, menu)
  local out = {}
  for index, each in ipairs(menu._storageOptions()) do
    out[index] = row(MONS[each.id] or PLAIN, each.label, each.desc)
  end
  return out, labelOf(menu._rootEntries(), "storage")
end

local SAYS = { msg = true, rse_msg = true }

-- "rse_child": another page is over this one.
function PadPcView.knows(menu)
  return PAGES[menu.mode] ~= nil or SAYS[menu.mode] ~= nil or menu.mode == "rse_child"
end

-- { title, rows, chosen, said }, or nil under another page.  What is said is
-- said over the list that was there.
function PadPcView:of(menu)
  if PAGES[menu.mode] then self.last = menu.mode end
  if not SAYS[menu.mode] and not PAGES[menu.mode] then return end
  local rows, title = PAGES[self.last](self, menu)
  return { title = title, rows = rows, chosen = math.max(1, math.min(menu.cursor, #rows)),
    said = SAYS[menu.mode] and { text = PadBagTalk.flat(menu._status or "") } or nil }
end

return PadPcView
