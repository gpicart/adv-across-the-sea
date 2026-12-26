-- SHADER FX, on the POKéPAD's cover (docs/dev/ui-plan.md): the lists of
-- filters and of what each one lets change.  The engine keeps them, one over
-- another, inside OPTIONS; only the drawing is ours.
local folder = (...):gsub("[^.]+$", "")
local PadAnswers = require(folder .. "PadAnswers")
local PadPainter = require(folder .. "PadPainter")
local PadPieces = require(folder .. "PadPieces")

local PadShaders = {}
PadShaders.__index = PadShaders

local LIST = { x = 17, y = 33, width = 206, pitch = 16, seen = 6 }
local DULL = PadPainter.ink("a09878", nil, true) -- a filter that cannot be used yet
-- The engine's words at the foot, and what they are here.
local KEYS = {
  ["SELECT:EDIT PARAMS"] = { { "A", "Use it" }, { "SELECT", "Change it" }, { "B", "Back" } },
  ["A/L/R:STEP\nSELECT:RESET  START:ALL"] =
    { { "<>", "Change" }, { "SELECT", "Reset" }, { "START", "Reset all" }, { "B", "Back" } },
}

-- `isOurs()`: whether OPTIONS, underneath, is on the POKéPAD.
function PadShaders.new(engine, frame, isOurs)
  return setmetatable({ engine = engine, frame = frame, isOurs = isOurs, pieces = PadPieces.new(engine.Font) },
    PadShaders)
end

-- The list on top, and the question over it.
function PadShaders.read(states)
  local top = states[#states]
  for index = #states, 1, -1 do
    if type(states[index].items) == "table" then
      return states[index], top ~= states[index] and top.onChoose and top or nil
    end
  end
end

function PadShaders:drawRow(item, y, right, isChosen)
  local frame, font = self.frame, self.frame.font
  local look = isChosen and PadPieces.INK.chosen or item.muted and DULL or PadPieces.INK.answer
  local value = item.right and tostring(item.right) or ""
  local width = font.measure(value, look)
  font.draw(value, right - 6 - width, y + 2, isChosen and look or PadPieces.INK.word)
  font.draw(frame:fitted(tostring(item.label or ""), right - LIST.x - 21 - width, look), LIST.x + 7, y + 2, look)
end

function PadShaders:drawFoot(list)
  for words, keys in pairs(KEYS) do
    if list.footer == self.engine.Strings(words) then return self.pieces:drawKeys(keys) end
  end
  if list.footer then return self.frame:drawWords((list.footer:gsub("%s+", " "))) end
  self.pieces:drawKeys({ { "A", "Choose" }, { "B", "Back" } })
end

function PadShaders:paint(list, asked)
  self.pieces:drawTitle(self.frame:fitted(tostring(list.title), LIST.width - 4, self.frame.INK.title))
  self.pieces:drawList(LIST, #list.items, list.index or 1, function(index, y, right, isChosen)
    self:drawRow(list.items[index], y, right, isChosen)
  end)
  if not asked then return self:drawFoot(list) end
  self.pieces:drawSaid({ text = (list.footer:gsub("\n", " ")), answers = PadAnswers.words(self.engine),
    cursor = asked.index })
end

function PadShaders:install()
  local menu = self.engine.ShaderMenu
  local draw, handleInput = menu.draw, menu.handleInput
  function menu.draw(...)
    if not (menu.open and self.isOurs()) then return draw(...) end
    local list, asked = PadShaders.read(menu._st.states)
    if not list then return draw(...) end
    self.frame:draw(function() self:paint(list, asked) end)
  end
  function menu.handleInput(input, ...)
    local _, asked = PadShaders.read(menu._st.states)
    if asked and input and self.isOurs() then input = PadAnswers.sideways(input) end
    return handleInput(input, ...)
  end
end

return PadShaders
