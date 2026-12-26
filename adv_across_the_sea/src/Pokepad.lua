-- The POKéPAD (docs/dev/pokepad-plan.md): what START opens, in place of the
-- list.  The engine's menu is still the one that is open: its rows are the
-- truth, with those other mods add, and a tile runs its own row.  Only the
-- drawing and the buttons are ours, while the menu is the ordinary one; the
-- Safari Zone's, the Frontier's, the link rooms' and a lesson's are left as
-- they are.
local folder = (...):gsub("[^.]+$", "")
local PadPages = require(folder .. "PadPages")
local PadScreen = require(folder .. "PadScreen")

local Pokepad = {}
Pokepad.__index = Pokepad

local ARROWS = { "up", "down", "left", "right" }
local TURNS = { { "l", -1 }, { "r", 1 } }

-- `own`: isOn(), whether the player wants it; facts(), for the top bar; phone
-- (src/Phone.lua).
function Pokepad.new(engine, own)
  -- What the window shows of the map past the game's own screen; the engine
  -- forgets it at every frame.
  local function darken(share) engine.Renderer.battleDim = share end
  return setmetatable({ engine = engine, own = own, screen = PadScreen.new(engine.Font, own.facts, darken) }, Pokepad)
end

-- The rows this mod adds.  Wrapped by what is done with the list, not by the
-- engine's hook: the plain menu has no use for them.
function Pokepad:addRows(menu)
  local session, engine = menu._session, self.engine
  local entries = menu.ENTRIES
  entries[#entries + 1] = { id = "map", label = "MAP", onSelect = function()
    engine.TownMap.show({ session = session, onClose = function() engine.Fade.clear() end })
  end }
  local phone = self.own.phone
  if phone and phone:hasContacts() then
    entries[#entries + 1] = { id = "phone", label = "PHONE", onSelect = function() phone:open(session) end }
  end
end

local function indexOf(entries, id)
  for index, entry in ipairs(entries) do
    if id and entry.id == id then return index end
  end
end

function Pokepad:go(menu, entry)
  if entry == menu.cursor then return end
  menu.cursor = entry
  self.last = menu.ENTRIES[entry].id
  self.engine.Kit.playSe("SE_SELECT")
end

local function asked(input)
  for _, arrow in ipairs(ARROWS) do
    if input:wasPressed(arrow) then return arrow end
  end
end

function Pokepad:move(menu, input)
  local arrow = asked(input)
  if menu._confirmExit then
    if arrow then menu.move(1) end
    return
  end
  if arrow then return self:go(menu, self.pages:step(menu.cursor, arrow)) end
  for _, turn in ipairs(TURNS) do
    if input:wasPressed(turn[1]) then return self:go(menu, self.pages:turn(menu.cursor, turn[2])) end
  end
end

function Pokepad:handleInput(menu, input)
  if input:wasPressed("a") then return menu.confirm() end
  if input:wasPressed("b") or input:wasPressed("start") then return menu.cancel() end
  self:move(menu, input)
end

-- The engine asks before it leaves for the title; its words, on one line.
function Pokepad:question(menu)
  if not menu._confirmExit then return end
  local plain = self.engine.RomText.plain
  return {
    text = (self.engine.Strings("RETURN TO MAIN\nMENU?"):gsub("\n", " ")), cursor = menu._confirmCursor,
    revealed = menu._prompt and menu._prompt.revealed, typing = menu.promptTyping(),
    answers = { plain("gText_Yes"), plain("gText_No") },
  }
end

function Pokepad:draw(menu)
  if not menu.open then return end
  self.screen:draw({ pages = self.pages, entry = menu.cursor, question = self:question(menu) })
end

function Pokepad:suits(menu)
  return menu.open and menu._kind == "normal" and not menu._tutorial and self.own.isOn()
end

-- The menu that was just opened is a POKéPAD from here on.
function Pokepad:take(menu, update)
  self:addRows(menu)
  self.pages = PadPages.new(menu.ENTRIES)
  menu.cursor = indexOf(menu.ENTRIES, self.last) or menu.cursor
  self.screen:open()
  function menu.draw() self:draw(menu) end
  function menu.handleInput(input) self:handleInput(menu, input) end
  function menu.update(dt)
    self.screen:tick(dt or 1 / 60)
    return update(dt)
  end
end

-- Its functions are changed when it opens, and put back before the next time:
-- what other mods draw round the list has no place here.
function Pokepad:install()
  local menu = self.engine.StartList
  local show, reset, plain = menu.show, menu.resetCursor, nil
  function menu.show(...)
    if plain then
      menu.draw, menu.update, menu.handleInput = plain.draw, plain.update, nil
      plain = nil
    end
    show(...)
    if not self:suits(menu) then return end
    plain = { draw = menu.draw, update = menu.update }
    self:take(menu, menu.update)
  end
  function menu.resetCursor(...)
    self.last = nil
    return reset(...)
  end
end

return Pokepad
