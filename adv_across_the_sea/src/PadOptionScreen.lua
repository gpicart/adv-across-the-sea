-- Draws a section of OPTIONS on the POKéPAD's cover: its name and the ten
-- small icons on the title bar, six of its rows, each value in its own shape,
-- and what the one under the cursor does.
local folder = (...):gsub("[^.]+$", "")
local OptionIcons = require(folder .. "OptionIcons")
local OptionSections = require(folder .. "OptionSections")
local OptionWords = require(folder .. "OptionWords")
local PadFrame = require(folder .. "PadFrame")
local PadPainter = require(folder .. "PadPainter")
local PadPieces = require(folder .. "PadPieces")
local PassPainter = require(folder .. "PassPainter")

local PadOptionScreen = { SEEN = 6 }
PadOptionScreen.__index = PadOptionScreen

local S, C, ink = PadPainter.SCREEN, PadPainter.COLORS, PadPainter.ink
local LIST = { x = 17, y = 33, width = 206, pitch = 16, bar = 5 }
local STRIP = { right = S.x + S.width - 4, y = S.y + 1, pitch = 15 }
local DULL = { 0.62, 0.64, 0.74, 1 } -- the light on the icons of the other sections
local SWITCH = { width = 28, height = 12, knob = 10 }
local ON, OFF = { fill = "48a860", edge = "287040" }, { fill = "b8ac88", edge = "8c805c" }
local VOLUME = { most = 7, pitch = 5, width = 35, height = 9, lit = "48a860", top = "90d890", out = "d0c49c" }
local VOLUMES = { musicVol = true, sfxVol = true }
local ARROW = 9 -- what the arrow after a value takes
local INK = {
  word = PadPieces.INK.answer, chosen = PadPieces.INK.chosen, value = PadPieces.INK.word,
  on = ink("ffffff", nil, true), off = ink("6c6650", nil, true),
}

-- `strings`: the engine's, in whose words ON and OFF come.
function PadOptionScreen.new(frame, pieces, strings)
  return setmetatable({ frame = frame, pieces = pieces, strings = strings, icons = {} }, PadOptionScreen)
end

-- How many rows are above the first in sight.
function PadOptionScreen.above(chosen, count)
  return math.max(0, math.min(chosen - 4, count - PadOptionScreen.SEEN))
end

function PadOptionScreen:drawStrip(sections, open)
  local first = STRIP.right - #OptionSections.LIST * STRIP.pitch
  for number, section in ipairs(OptionSections.LIST) do
    if #sections[number] > 0 then
      local id, x = section.id, first + (number - 1) * STRIP.pitch
      self.icons[id] = self.icons[id] or PadPainter.picture(OptionIcons["small_" .. id])
      if number == open then
        love.graphics.draw(self.pieces:box(17, 16, C.brass, C.bright), x - 1, STRIP.y - 1)
      else
        love.graphics.setColor(DULL)
      end
      love.graphics.draw(self.icons[id], x, STRIP.y)
      love.graphics.setColor(1, 1, 1, 1)
    end
  end
end

-- These draw a value that ends at `x`, and answer with how wide it is.

function PadOptionScreen:drawSwitch(isOn, x, y)
  local look, pieces = isOn and ON or OFF, self.pieces
  local left = x - SWITCH.width
  love.graphics.draw(pieces:box(SWITCH.width, SWITCH.height, look.fill, look.edge, 6), left, y + 3)
  love.graphics.draw(pieces:box(SWITCH.knob, SWITCH.knob, "fffdf4", look.edge, 5),
    isOn and x - SWITCH.knob - 1 or left + 1, y + 4)
  self.frame.font.draw(self.strings(isOn and "ON" or "OFF"), isOn and left + 4 or left + 12, y + 2,
    isOn and INK.on or INK.off)
  return SWITCH.width
end

local function fill(hex, x, y, width, height)
  love.graphics.setColor(PassPainter.color(hex))
  love.graphics.rectangle("fill", x, y, width, height)
end

function PadOptionScreen.drawVolume(level, x, y)
  for bar = 1, VOLUME.most do
    local left, height = x - VOLUME.width + (bar - 1) * VOLUME.pitch, 2 + bar
    local top = y + 5 + VOLUME.height - height
    fill(bar <= level and VOLUME.lit or VOLUME.out, left, top, VOLUME.pitch - 1, height)
    if bar <= level then fill(VOLUME.top, left, top, VOLUME.pitch - 1, 1) end
  end
  love.graphics.setColor(1, 1, 1, 1)
  return VOLUME.width - 1
end

-- In narrow letters when there is little room, and with fewer of them.
function PadOptionScreen:drawText(text, x, y, look, room)
  local font = self.frame.font
  if font.measure(text, look) > room then
    look = { font = "narrow", colors = look.colors }
    text, y = self.frame:fitted(text, room, look), y - 1
  end
  local width = font.measure(text, look)
  font.draw(text, x - width, y + 2, look)
  return width
end

-- "switch", "volume" or "text".
function PadOptionScreen:shapeOf(row, text)
  if VOLUMES[row.id] then return "volume" end
  local isPlain = text == self.strings("ON") or text == self.strings("OFF")
  return isPlain and not row.activate and not OptionWords.IS_LONG[row.id] and "switch" or "text"
end

function PadOptionScreen:drawValue(row, text, x, y, look, room)
  local shape = self:shapeOf(row, text)
  if shape == "switch" then return self:drawSwitch(text == self.strings("ON"), x, y) end
  if shape == "volume" then return self.drawVolume(tonumber(text) or 0, x, y) end
  return self:drawText(text, x, y, look, room)
end

function PadOptionScreen:drawRow(row, text, y, right, isChosen)
  local font, look = self.frame.font, isChosen and INK.chosen or INK.word
  local label = self.frame:fitted(row.label, right - LIST.x - 20, look)
  if isChosen then self.pieces:drawHeld(LIST.x, y, right - LIST.x, LIST.pitch + 1) end
  font.draw(label, LIST.x + 7, y + 2, look)
  local x = right - 5 - ARROW
  local room = x - (LIST.x + 7 + font.measure(label, look)) - 16
  local width = self:drawValue(row, text, x, y, isChosen and INK.chosen or INK.value, room)
  if row.activate or isChosen and row.step then PadFrame.arrow(right - 9, y + 4) end
  if isChosen and row.step and not row.activate then PadPieces.drawBefore(x - width - 8, y + 4) end
end

function PadOptionScreen:drawList(rows, chosen, textOf)
  local seen, above = PadOptionScreen.SEEN, PadOptionScreen.above(chosen, #rows)
  local right = LIST.x + LIST.width
  if #rows > seen then
    PadPieces.drawBar(right - 3, LIST.y + 1, seen * LIST.pitch - 2, #rows, seen, above)
    right = right - LIST.bar
  end
  for line = 1, math.min(seen, #rows) do
    local row = rows[above + line]
    self:drawRow(row, textOf(row), LIST.y + (line - 1) * LIST.pitch, right, above + line == chosen)
  end
end

-- `view`: sections, the rows of each; open, the number of the one shown;
-- chosen, the row under the cursor; textOf(row), its value.
function PadOptionScreen:draw(view)
  local section, rows = OptionSections.LIST[view.open], view.sections[view.open]
  self.frame:draw(function()
    self.pieces:drawTitle(section.name)
    self:drawStrip(view.sections, view.open)
    self:drawList(rows, view.chosen, view.textOf)
    self.frame:drawWords(OptionWords.HELP[rows[view.chosen].id] or section.hint)
  end)
end

return PadOptionScreen
