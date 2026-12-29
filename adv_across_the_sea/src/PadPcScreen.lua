-- Draws the POKéPAD's PC: its rows on the left, a monitor that shows the one
-- under the cursor on the right, and what it is for on the two lines at the
-- bottom.
local folder = (...):gsub("[^.]+$", "")
local PadFrame = require(folder .. "PadFrame")
local PadPainter = require(folder .. "PadPainter")
local PadPieces = require(folder .. "PadPieces")
local PcPainter = require(folder .. "PcPainter")

local PadPcScreen = {}
PadPcScreen.__index = PadPcScreen

local S, INK = PadPainter.SCREEN, PadFrame.INK
local ROW = { x = 16, y = 31, width = 118, height = 17, pitch = 16, name = 17, most = 5 }
local BAR = 5 -- what it takes from the rows
local MONITOR = { x = 138, y = 33 }
local WORDS = { lines = 2, width = S.width - 12 }

function PadPcScreen.new(frame)
  return setmetatable({ frame = frame, pieces = PadPieces.new(frame.font), chips = {}, monitors = {} }, PadPcScreen)
end

function PadPcScreen:drawRow(row, y, width, isChosen)
  self.chips[row.color] = self.chips[row.color] or PadPainter.chip(row.color)
  if isChosen then self.pieces:drawHeld(ROW.x, y, width, ROW.height) end
  love.graphics.draw(self.chips[row.color], ROW.x + 4, y + 4)
  local name = self.frame:fitted(row.name, width - ROW.name - 3)
  self.frame.font.draw(name, ROW.x + ROW.name, y + 2, isChosen and INK.held or INK.word)
end

-- All of them fit but in a house of the player's, once in the HALL OF FAME,
-- or when another mod adds its own.
function PadPcScreen:drawRows(rows, chosen)
  local above, width = math.max(0, chosen - ROW.most), ROW.width
  if #rows > ROW.most then
    width = width - BAR
    PadPieces.drawBar(ROW.x + width + 2, ROW.y + 1, ROW.most * ROW.pitch - 1, #rows, ROW.most, above)
  end
  for line = 1, math.min(ROW.most, #rows) do
    self:drawRow(rows[above + line], ROW.y + (line - 1) * ROW.pitch, width, above + line == chosen)
  end
end

function PadPcScreen:drawMonitor(row)
  local key = (row.scene or "") .. row.color
  self.monitors[key] = self.monitors[key] or PcPainter.monitor(row.scene, row.color)
  love.graphics.draw(self.monitors[key], MONITOR.x, MONITOR.y)
end

-- One line alone goes in the middle of the band.
function PadPcScreen:drawWords(text)
  local lines = self.pieces:lines(text, WORDS.width, INK.word)
  local count = math.min(WORDS.lines, #lines)
  local top = PadFrame.FOOT - math.floor((count == 1 and 1 or 2) * PadFrame.LINE / 2)
  for index = 1, count do
    self.frame.font.draw(lines[index], S.x + 6, top + (index - 1) * PadFrame.LINE, INK.word)
  end
end

-- `view`: what src/PadPcView.lua reads.
function PadPcScreen:draw(view)
  local row = view.rows[view.chosen]
  self.frame:draw(function()
    self.frame:drawTop(view.title)
    self:drawRows(view.rows, view.chosen)
    self:drawMonitor(row)
    if view.said then return self.pieces:drawSaid(view.said, self.frame.age) end
    self:drawWords(row.words)
  end, WORDS.lines)
end

return PadPcScreen
