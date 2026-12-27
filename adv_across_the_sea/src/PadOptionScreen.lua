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
local LIST = { x = 17, y = 33, width = 206, pitch = 16, seen = PadOptionScreen.SEEN }
PadOptionScreen.LIST = LIST -- the options of a mod are drawn on it too
-- The list while the help of the row has two lines, which take the last one.
local SHORT = { x = LIST.x, y = LIST.y, width = LIST.width, pitch = LIST.pitch, seen = LIST.seen - 1 }
local HELP_Y = PadFrame.FOOT - PadFrame.LINE - 1 -- the first of the two
local STRIP = { right = S.x + S.width - 4, y = S.y + 1, pitch = 15 }
local DULL = { 0.62, 0.64, 0.74, 1 } -- the light on the icons of the other sections
local SWITCH = { width = 28, height = 12, knob = 10 }
local ON, OFF = { fill = "48a860", edge = "287040" }, { fill = "b8ac88", edge = "8c805c" }
local VOLUME = { most = 7, pitch = 5, width = 35, height = 9, lit = "48a860", top = "90d890", out = "d0c49c" }
local VOLUMES = { musicVol = true, sfxVol = true }
local ARROW = 9 -- what the arrow after a value takes
local PAGE_KEYS = { { "<>", "Change" }, { "B", "Back" } }
local INK = {
  word = PadPieces.INK.answer, chosen = PadPieces.INK.chosen, value = PadPieces.INK.word,
  on = ink("ffffff", nil, true), off = ink("6c6650", nil, true),
}

-- `strings`: the engine's, in whose words ON and OFF come.
function PadOptionScreen.new(frame, pieces, strings)
  return setmetatable({ frame = frame, pieces = pieces, strings = strings, icons = {} }, PadOptionScreen)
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
  font.draw(label, LIST.x + 7, y + 2, look)
  local x = right - 5 - ARROW
  local room = x - (LIST.x + 7 + font.measure(label, look)) - 16
  local width = self:drawValue(row, text, x, y, isChosen and INK.chosen or INK.value, room)
  if row.activate or isChosen and row.step then PadFrame.arrow(right - 9, y + 4) end
  if isChosen and row.step then PadPieces.drawBefore(x - width - 8, y + 4) end
end

function PadOptionScreen:drawList(box, rows, chosen, textOf)
  self.pieces:drawList(box, #rows, chosen, function(index, y, right, isChosen)
    self:drawRow(rows[index], textOf(rows[index]), y, right, isChosen)
  end)
end

function PadOptionScreen:drawHelp(help, isLong)
  if not isLong then return self.frame:drawWords(help) end
  self.frame.font.draw(help, S.x + 6, HELP_Y, { colors = INK.word.colors, linePitch = PadFrame.LINE })
end

-- A page that a mod adds: `page`, its title and its rows.
function PadOptionScreen:drawPage(page, view)
  self.frame:draw(function()
    self.pieces:drawTitle(self.frame:fitted(page.title, S.width - 12, PadFrame.INK.title))
    self:drawList(LIST, page.rows, view.chosen, view.textOf)
    self.pieces:drawKeys(PAGE_KEYS)
  end)
end

-- `view`: page, when one is open; if not, sections, the rows of each; open, the number of the one shown;
-- chosen, the row under the cursor; textOf(row), its value.
function PadOptionScreen:draw(view)
  if view.page then return self:drawPage(view.page, view) end
  local section, rows = OptionSections.LIST[view.open], view.sections[view.open]
  local help = OptionWords.HELP[rows[view.chosen].id] or section.hint
  local isLong = help:find("\n", 1, true) ~= nil
  self.frame:draw(function()
    self.pieces:drawTitle(section.name)
    self:drawStrip(view.sections, view.open)
    self:drawList(isLong and SHORT or LIST, rows, view.chosen, view.textOf)
    self:drawHelp(help, isLong)
  end, isLong and 2 or 1)
end

return PadOptionScreen
