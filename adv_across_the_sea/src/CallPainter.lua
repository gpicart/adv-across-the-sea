-- Draws a call over the map: a box of the POKéPAD's paper and leather, and a
-- tab on it with the name of who calls.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PassPainter = require(folder .. "PassPainter")

local CallPainter = {}
CallPainter.__index = CallPainter

local C, round = PadPainter.COLORS, PadPainter.round
local BOX = { x = 6, y = 110, width = 228, height = 46 }
local TAB = { x = 14, y = 94, height = 17, side = 9 }
local WORDS = { x = 16, y = 117, width = 208, height = 34 }
local PROMPT, DOTS = { x = 219, y = 145 }, { x = 18, y = 130, pitch = 9 }
CallPainter.HEIGHT = 160 - TAB.y -- how far down it is out of sight
CallPainter.DOTS = 3
local RED = "be2c2c"

local function ink(hex, shadow)
  return { fg = PassPainter.color(hex), bg = { 0, 0, 0, 0 }, shadow = PassPainter.color(shadow) }
end
local NAME, SAID = { colors = ink("f8dc82", "141c40") }, ink("383c54", "d8ccac")

function CallPainter.new(font)
  return setmetatable({ font = font, tabs = {} }, CallPainter)
end

local function paintBox()
  local on, width, height = PassPainter.new(BOX.width, BOX.height), BOX.width, BOX.height
  round(on, C.edge, 0, 0, width, height, 6)
  round(on, C.navy, 1, 1, width - 2, height - 2, 5)
  round(on, C.brass, 2, 2, width - 4, height - 4, 4)
  round(on, C.paper, 3, 3, width - 6, height - 6, 3)
  on:rect(C.light, 6, 1, width - 12, 1)
  return on:image()
end

-- Open at the bottom, where it goes into the box.
local function paintTab(width)
  local on = PassPainter.new(width, TAB.height)
  round(on, C.edge, 0, 0, width, TAB.height + 5, 5)
  round(on, C.deep, 1, 1, width - 2, TAB.height + 5, 4)
  round(on, C.navy, 2, 2, width - 4, TAB.height + 5, 3)
  on:rect(C.light, 5, 2, width - 10, 1)
  return on:image()
end

function CallPainter:drawTab(name, sway)
  local width = self.font.measure(name) + TAB.side * 2
  self.tabs[width] = self.tabs[width] or paintTab(width)
  love.graphics.draw(self.tabs[width], TAB.x + sway, TAB.y)
  self.font.draw(name, TAB.x + TAB.side + sway, TAB.y + 1, NAME)
end

-- While it rings: `count` dots of ink, the others still pale.
local function drawDots(count)
  for number = 1, CallPainter.DOTS do
    local x = DOTS.x + (number - 1) * DOTS.pitch
    love.graphics.setColor(PassPainter.color(number <= count and C.navy or C.band))
    love.graphics.rectangle("fill", x + 1, DOTS.y, 3, 5)
    love.graphics.rectangle("fill", x, DOTS.y + 1, 5, 3)
  end
  love.graphics.setColor(1, 1, 1, 1)
end

local function drawPrompt(rise)
  love.graphics.setColor(PassPainter.color(RED))
  for line = 0, 3 do
    love.graphics.rectangle("fill", PROMPT.x + line, PROMPT.y - rise + line, 7 - line * 2, 1)
  end
  love.graphics.setColor(1, 1, 1, 1)
end

-- LOVE cuts by the window's pixels, not by the picture's.
local function windowOf(area)
  local x, y = love.graphics.transformPoint(area.x, area.y)
  local right, bottom = love.graphics.transformPoint(area.x + area.width, area.y + area.height)
  return { x, y, right - x, bottom - y }
end

-- The engine's printer types the words; its own arrow is left out.
local function drawWords(printer)
  local arrow = printer.arrowFrame
  printer.arrowFrame = nil
  printer:draw(WORDS.x, WORDS.y, { colors = SAID, maxWidth = WORDS.width, clip = windowOf(WORDS) })
  printer.arrowFrame = arrow
end

-- `view`: name; drop, how many pixels under its place it is; sway, how far
-- the tab shakes to a side; dots, or the printer; prompt, how high its mark
-- is, when it waits for a button.
function CallPainter:draw(view)
  self.box = self.box or paintBox()
  love.graphics.push("all")
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.translate(0, view.drop)
  if view.name then self:drawTab(view.name, view.sway) end
  love.graphics.draw(self.box, BOX.x, BOX.y)
  if view.dots then drawDots(view.dots) end
  if view.printer then drawWords(view.printer) end
  if view.prompt then drawPrompt(view.prompt) end
  love.graphics.pop()
end

return CallPainter
