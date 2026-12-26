-- Draws a short list of the POKéPAD (src/PadPlaces.lua): its rows on the left
-- and the postcard of the place on the right.
local folder = (...):gsub("[^.]+$", "")
local PadFrame = require(folder .. "PadFrame")
local PadPainter = require(folder .. "PadPainter")
local PadPlaces = require(folder .. "PadPlaces")
local PadPostcard = require(folder .. "PadPostcard")
local PassPainter = require(folder .. "PassPainter")

local PadListScreen = {}
PadListScreen.__index = PadListScreen

local INK, C = PadFrame.INK, PadPainter.COLORS
local ROW = { x = 16, y = 31, width = 89, height = 15, pitch = 14 }
local CHIP = { width = 8, height = 9 }
local CARD, PICTURE = PadPostcard.CARD, PadPostcard.PICTURE
local FACT = 13 -- from one line under the picture to the next

function PadListScreen.new(frame)
  return setmetatable({ frame = frame, cards = {}, chips = {} }, PadListScreen)
end

local function paintHeld()
  local on = PassPainter.new(ROW.width, ROW.height)
  PadPainter.round(on, C.bronze, 0, 0, ROW.width, ROW.height, 3)
  PadPainter.round(on, "fff4c8", 1, 1, ROW.width - 2, ROW.height - 2, 2)
  return on:image()
end

-- A tile's colour, small.
local function paintChip(hex)
  local on = PassPainter.new(CHIP.width, CHIP.height)
  PadPainter.round(on, PadPainter.shaded(hex, 0.55), 0, 0, CHIP.width, CHIP.height, 2)
  on:rect(hex, 1, 1, CHIP.width - 2, CHIP.height - 2)
  on:rect(PadPainter.shaded(hex, 1.12, 12), 2, 1, CHIP.width - 4, 1)
  return on:image()
end

function PadListScreen:drawRow(row, y, isChosen)
  self.held = self.held or paintHeld()
  self.chips[row.color] = self.chips[row.color] or paintChip(row.color)
  if isChosen then
    love.graphics.draw(self.held, ROW.x, y)
    PadFrame.arrow(ROW.x + ROW.width - 9, y + 3)
  end
  love.graphics.draw(self.chips[row.color], ROW.x + 3, y + 3)
  local name = self.frame:fitted(row.name, ROW.width - 28)
  self.frame.font.draw(name, ROW.x + 17, y + 1, isChosen and INK.held or INK.word)
end

-- A bar beside the rows, when they do not fit.
local function drawBar(above, count)
  if count <= PadPlaces.ROWS then return end
  local x, y, height = ROW.x + ROW.width + 3, ROW.y + 3, PadPlaces.ROWS * ROW.pitch - 5
  local size = math.floor(height * PadPlaces.ROWS / count)
  love.graphics.setColor(PassPainter.color(C.band))
  love.graphics.rectangle("fill", x, y, 3, height)
  love.graphics.setColor(PassPainter.color(C.bronze))
  love.graphics.rectangle("fill", x, y + math.floor((height - size) * above / (count - PadPlaces.ROWS)), 3, size)
  love.graphics.setColor(1, 1, 1, 1)
end

function PadListScreen:drawRows(rows, chosen)
  local above, seen = PadPlaces.above(chosen, #rows), math.min(#rows, PadPlaces.ROWS)
  local top = ROW.y + math.floor((PadPlaces.ROWS - seen) * ROW.pitch / 4)
  for line = 1, seen do
    self:drawRow(rows[above + line], top + (line - 1) * ROW.pitch, above + line == chosen)
  end
  drawBar(above, #rows)
end

function PadListScreen:drawFacts(facts)
  local font, x = self.frame.font, CARD.x + PICTURE.x
  local top = CARD.y + PICTURE.y + PICTURE.height + (#facts > 1 and 3 or 9)
  for index, fact in ipairs(facts) do
    local y = top + (index - 1) * FACT
    if fact[2] then
      font.draw(fact[1], x, y, INK.word)
      font.draw(fact[2], x + PICTURE.width - font.measure(fact[2]), y, INK.picked)
    else
      self.frame:middle(fact[1], CARD.x, y, CARD.width, INK.word)
    end
  end
end

function PadListScreen:card(name, floor)
  local key = name .. (floor or "")
  self.cards[key] = self.cards[key] or PadPostcard.card(name, floor)
  return self.cards[key]
end

-- `view`: kind, rows, chosen, facts, floor (the Battle Pyramid's) and
-- `question` when there is one.
function PadListScreen:draw(view)
  local place = PadPlaces.KINDS[view.kind]
  self.frame:draw(function()
    self.frame:drawTop(place.name)
    self:drawRows(view.rows, view.chosen)
    love.graphics.draw(self:card(place.picture, view.floor), CARD.x, CARD.y)
    self:drawFacts(view.facts)
    if view.question then return self.frame:drawQuestion(view.question) end
    self.frame:drawWords(view.rows[view.chosen].hint)
  end)
end

return PadListScreen
