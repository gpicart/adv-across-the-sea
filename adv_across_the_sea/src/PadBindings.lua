-- CONTROLS, on the POKéPAD's cover (docs/dev/ui-plan.md): each button with
-- its key and its place on a gamepad.  The engine's menu goes on underneath,
-- and takes the new key; only the drawing is ours.
local folder = (...):gsub("[^.]+$", "")
local PadAnswers = require(folder .. "PadAnswers")
local PadPainter = require(folder .. "PadPainter")
local PadPieces = require(folder .. "PadPieces")

local PadBindings = {}
PadBindings.__index = PadBindings

local ink = PadPainter.ink
local LIST = { x = 17, y = 33, width = 206, pitch = 16, seen = 6 }
local COLUMNS = { { name = "KEYBOARD", middle = 124 }, { name = "GAMEPAD", middle = 187 } }
local CAP = { height = 14, least = 17, pad = 10, side = "a89c78", edge = "6c6248", top = "fffdf4", empty = "ece0be" }
local HEAD = ink("c8d0ec", nil, true)
local KEYS = { { "A", "Set" }, { "SELECT", "Clear" }, { "START", "Reset" }, { "B", "Back" } }
local WAITING = "%s: press its new key or button, and let go. ESC, or a second one, goes back."

function PadBindings.new(engine, frame, isOn)
  return setmetatable({ engine = engine, frame = frame, isOn = isOn, pieces = PadPieces.new(engine.Font) },
    PadBindings)
end

-- The engine gives both in one word, "Z/A": the key, and the gamepad's when
-- it has one.  A key can be the bar itself.
function PadBindings.split(text)
  local key, pad = text:match("^(.+)/([^/]+)$")
  return key or text, pad
end

-- The top of a key, with its name.
function PadBindings:drawCap(name, middle, y)
  local pieces, look = self.pieces, PadPieces.INK.answer
  local width = math.max(CAP.least, self.frame.font.measure(name, look) + CAP.pad)
  local x = math.floor(middle - width / 2)
  love.graphics.draw(pieces:box(width, CAP.height, CAP.side, CAP.edge), x, y + 1)
  love.graphics.draw(pieces:box(width, CAP.height - 2, CAP.top, CAP.edge), x, y + 1)
  self.frame:middle(name, x, y, width, look)
end

function PadBindings:drawRow(item, y, isChosen)
  local names = { PadBindings.split(item.right or "") }
  self.frame.font.draw(item.label, LIST.x + 7, y + 2, isChosen and PadPieces.INK.chosen or PadPieces.INK.answer)
  for index, column in ipairs(COLUMNS) do
    if names[index] then self:drawCap(names[index], column.middle, y + 1) end
  end
end

function PadBindings:paint(menu)
  local bindings, asked = menu._bm, menu._confirm
  self.pieces:drawTitle("CONTROLS")
  for _, column in ipairs(COLUMNS) do self.frame:middle(column.name, column.middle, 14, 0, HEAD) end
  self.pieces:drawList(LIST, #bindings.items, bindings.index, function(index, y, _, isChosen)
    self:drawRow(bindings.items[index], y, isChosen)
  end)
  self.pieces:drawKeys(KEYS)
  if bindings.capture then self.pieces:drawSaid({ text = WAITING:format(bindings.capture.label) }) end
  if asked then
    self.pieces:drawSaid({ text = bindings.footer, answers = PadAnswers.words(self.engine), cursor = asked.index })
  end
end

function PadBindings:install()
  local menu = self.engine.ControlsMenu
  local show, update, draw, handleInput = menu.show, menu.update, menu.draw, menu.handleInput
  function menu.show(...)
    local wasOpen = menu.open
    show(...)
    if wasOpen or not menu.open then return end
    self.isOurs = self.isOn()
    PadAnswers.showMap(self.engine, menu.ID, self.isOurs)
  end
  function menu.update(...)
    self.frame:tick(1 / 60)
    return update(...)
  end
  function menu.handleInput(input, ...)
    if self.isOurs and menu._confirm and input then input = PadAnswers.sideways(input) end
    return handleInput(input, ...)
  end
  function menu.draw(...)
    if not (self.isOurs and menu.open and menu._bm) then return draw(...) end
    self.frame:draw(function() self:paint(menu) end)
  end
end

return PadBindings
