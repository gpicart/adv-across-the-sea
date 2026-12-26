-- Draws the POKéPAD's MAILBOX: who wrote each letter on the left, or what can
-- be done with one, and on the right the letter itself, small.
local folder = (...):gsub("[^.]+$", "")
local PadFrame = require(folder .. "PadFrame")
local PadLetter = require(folder .. "PadLetter")
local PadPainter = require(folder .. "PadPainter")
local PadPieces = require(folder .. "PadPieces")

local PadMailScreen = {}
PadMailScreen.__index = PadMailScreen

local ink = PadPainter.ink
local ROW = { x = 17, y = 33, width = 84, height = 17, pitch = 16, name = 11 }
local BAR = { x = 103, y = 36, height = 90 }
local CARD = { x = 109, y = 33, width = 114, height = 96 }
local LETTER = { x = 114, y = 38, width = 104 }
local UNDER = { x = 114, y = 111, width = 104 }
local PICTURE = { x = 34, y = 26, scale = 2 } -- on the card, with no letter under the cursor
local INK = { word = ink("383c54", nil, true), chosen = ink("be2c2c", nil, true), way = ink("8c8468", nil, true),
  writer = ink("5c5c6c", nil, true) }

-- `engine`: MailRead, the page of a letter, and BagChrome.
function PadMailScreen.new(frame, engine)
  local function icon(id, x, y) engine.BagChrome.drawItemIcon(id, x, y) end
  return setmetatable({ frame = frame, font = frame.font, engine = engine, pieces = PadPieces.new(frame.font, icon),
    letters = PadLetter.new(engine.MailRead, LETTER.width) }, PadMailScreen)
end

function PadMailScreen:drawRow(line, words, isChosen, look)
  local y = ROW.y + (line - 1) * ROW.pitch
  if isChosen then
    self.pieces:drawHeld(ROW.x, y, ROW.width, ROW.height)
    PadFrame.arrow(ROW.x + 4, y + 4)
  end
  self.font.draw(self.frame:fitted(words, ROW.width - ROW.name - 2, INK.word), ROW.x + ROW.name, y + 2,
    isChosen and INK.chosen or look)
end

function PadMailScreen:drawList(view)
  for line, row in ipairs(view.rows) do
    self:drawRow(line, row.name, line == view.cursor, row.isWay and INK.way or INK.word)
  end
  if view.count > #view.rows then PadPieces.drawBar(BAR.x, BAR.y, BAR.height, view.count, #view.rows, view.above) end
end

function PadMailScreen:drawActions(actions)
  for line, words in ipairs(actions) do self:drawRow(line, words, line == actions.chosen, INK.word) end
end

function PadMailScreen:drawLetter(view, session)
  self.pieces:drawCard(CARD.x, CARD.y, CARD.width, CARD.height)
  if not view.letter then
    local icon = self.engine.BagChrome.returnIconIndex()
    return self.pieces:drawItem(icon, CARD.x + PICTURE.x, CARD.y + PICTURE.y, PICTURE.scale)
  end
  local picture = self.letters:of(view.letter, session)
  love.graphics.draw(self.pieces:box(picture:getWidth() + 2, picture:getHeight() + 2, "ffffff", "24223a", 0),
    LETTER.x - 1, LETTER.y - 1)
  love.graphics.draw(picture, LETTER.x, LETTER.y)
  self.font.draw(view.kind, UNDER.x, UNDER.y, INK.chosen)
  local writer = "by " .. view.writer
  self.font.draw(writer, UNDER.x + UNDER.width - self.font.measure(writer, INK.writer), UNDER.y, INK.writer)
end

-- `view`: what src/PadMailView.lua reads.
function PadMailScreen:draw(view, session)
  self.frame:draw(function()
    self.frame:drawTop(view.title)
    if view.actions then self:drawActions(view.actions) else self:drawList(view) end
    self:drawLetter(view, session)
    self.pieces:drawKeys(view.keys)
    if view.said then self.pieces:drawSaid(view.said, self.frame.age) end
  end)
end

return PadMailScreen
