-- Draws MODS on the POKéPAD's cover from what src/PadModsView.lua reads: the
-- mods with a mark and the card of one, what can be done with it, its
-- options, and long words.
local folder = (...):gsub("[^.]+$", "")
local PadAnswers = require(folder .. "PadAnswers")
local PadOptionScreen = require(folder .. "PadOptionScreen")
local PadPainter = require(folder .. "PadPainter")
local PadPieces = require(folder .. "PadPieces")
local PassPainter = require(folder .. "PassPainter")

local PadModsScreen = {}
PadModsScreen.__index = PadModsScreen

local S, C, ink = PadPainter.SCREEN, PadPainter.COLORS, PadPainter.ink
local TABS = { { name = "INSTALLED" }, { name = "PROFILES" }, { name = "ERRORS" } }
local LIST = { x = 17, y = 33, width = 120, pitch = 16, seen = 6 }
local LIST_CARD = { x = 141, y = 33, width = 82, height = 97 }
local CHOICES = { x = 125, y = 33, width = 98, pitch = 16, seen = 6 }
local WIDE_CARD = { x = 17, y = 33, width = 104, height = 97 }
local TEXT = { x = 17, y = 33, width = 206, pitch = 12, seen = 8, isText = true }
local LINE, MARGIN = 11, 5
local MARK = { size = 9, x = 6, y = 4 }
-- What each mark looks like: the box, its edge and what is in it.
local MARKS = {
  on = { "48a860", "287040", "tick" }, off = { "f4ead0", "8c805c" },
  ["goes on"] = { "f0a838", "8c5818", "tick" }, ["goes off"] = { "f0a838", "8c5818", "dash" },
  failed = { "d83c34", "7c1c1c", "cross" }, needs = { "b8ac88", "6c6248", "dash" },
}
local SIGNS = {
  tick = { ".......", ".....a.", "....aa.", "a..aa..", "aaaa...", ".aa....", "......." },
  dash = { ".......", ".......", ".aaaaa.", ".aaaaa.", ".......", ".......", "......." },
  cross = { ".......", ".aa.aa.", "..aaa..", "...a...", "..aaa..", ".aa.aa.", "......." },
}
local STATE = { on = ink("287040", nil, true), failed = ink("be2c2c", nil, true) }
local HEADER = ink("8c8468", nil, true)
local INK = PadPieces.INK

function PadModsScreen.new(engine, frame)
  local pieces = PadPieces.new(engine.Font)
  return setmetatable({ engine = engine, frame = frame, pieces = pieces, signs = {},
    options = PadOptionScreen.new(frame, pieces, engine.Strings) }, PadModsScreen)
end

function PadModsScreen:drawMark(mark, x, y)
  local fill, edge, sign = unpack(MARKS[mark])
  love.graphics.draw(self.pieces:box(MARK.size, MARK.size, fill, edge, 2), x, y)
  if not sign then return end
  self.signs[sign] = self.signs[sign] or PadPainter.picture({ colors = { a = "ffffff" }, rows = SIGNS[sign] })
  love.graphics.draw(self.signs[sign], x + 1, y + 1)
end

-- `box`: the list it is on.
function PadModsScreen:drawRow(box, row, y, right, isChosen)
  local look = isChosen and INK.chosen or (row.isHeader or row.isInert) and HEADER or INK.answer
  local x = box.x + (row.isHeader and 4 or 7)
  if row.mark then
    self:drawMark(row.mark, box.x + MARK.x, y + MARK.y)
    x = x + MARK.size + 4
  end
  local room, arrows = right - x - 4, isChosen and row.canMove
  if arrows then
    PadPieces.drawBefore(x - 3, y + 4)
    x, room = x + 5, room - 14
  end
  local words = self.frame:fitted(row.label, room, look)
  local width = self.frame.font.measure(words, look)
  self.frame.font.draw(words, x, y + 2, look)
  if arrows then self.frame.arrow(x + width + 4, y + 4) end
  if row.isHeader then
    love.graphics.setColor(PassPainter.color(C.rule))
    love.graphics.rectangle("fill", x + width + 4, y + 9, math.max(0, right - x - width - 8), 1)
    love.graphics.setColor(1, 1, 1, 1)
  end
end

function PadModsScreen:drawRows(box, view)
  self.pieces:drawList(box, #view.rows, view.chosen, function(index, y, right, isChosen)
    self:drawRow(box, view.rows[index], y, right, isChosen)
  end)
end

-- In lines, with what has no spaces, such as an address, cut where it ends.
function PadModsScreen:linesOf(text, width)
  local out, look = {}, INK.answer
  for _, line in ipairs(self.pieces:lines(text, width, look)) do
    local head = self.frame:fitted(line, width, look)
    while #head < #line do
      out[#out + 1], line = head, line:sub(#head + 1)
      head = self.frame:fitted(line, width, look)
    end
    out[#out + 1] = line
  end
  return out
end

-- As many lines of `text` as fit down to `bottom`, after the first `above`,
-- and two arrows when there is more to read.
function PadModsScreen:drawWords(text, box, y, above)
  local lines = self:linesOf(text, box.width - MARGIN * 2)
  local seen = math.floor((box.y + box.height - y - 2) / LINE)
  above = math.max(0, math.min(above or 0, #lines - seen))
  for line = 1, math.min(seen, #lines) do
    self.frame.font.draw(lines[above + line], box.x + MARGIN, y + (line - 1) * LINE, INK.answer)
  end
  local right = box.x + box.width - 8
  if above > 0 then PadPieces.drawTip(right, y + 4, -1) end
  if above + seen < #lines then PadPieces.drawTip(right, box.y + box.height - 6, 1) end
  return #lines - seen
end

-- It answers with how many lines are left out.
function PadModsScreen:drawCard(card, box, hasNoName)
  local font, x, y = self.frame.font, box.x + MARGIN, box.y + 2
  self.pieces:drawCard(box.x, box.y, box.width, box.height)
  if card.name and not hasNoName then
    for _, line in ipairs(self.pieces:lines(card.name, box.width - MARGIN * 2, INK.chosen)) do
      font.draw(line, x, y, INK.chosen)
      y = y + LINE
    end
  end
  for _, words in ipairs({ card.note or false, card.state or false }) do
    if words then
      local look = words == card.state and STATE[card.mark] or INK.word
      font.draw(self.frame:fitted(words, box.width - MARGIN * 2, look), x, y, look)
      y = y + LINE
    end
  end
  if y > box.y + 2 then
    love.graphics.setColor(PassPainter.color(C.rule))
    love.graphics.rectangle("fill", x, y + 2, box.width - MARGIN * 2, 1)
    love.graphics.setColor(1, 1, 1, 1)
    y = y + 4
  end
  return self:drawWords(card.words, box, y, card.above)
end

local SHAPES = {}

function SHAPES.list(self, view)
  self:drawRows(LIST, view)
  if view.card then self:drawCard(view.card, LIST_CARD) end
end

function SHAPES.choices(self, view)
  self:drawRows(CHOICES, view)
  return self:drawCard(view.card, WIDE_CARD, view.card.name == view.title)
end

function SHAPES.options(self, view)
  self.options:drawList(PadOptionScreen.LIST, view.options, view.chosen, view.textOf)
end

-- The engine's cursor goes along lines of its own: here it is how far down.
function SHAPES.text(self, view)
  local lines = self:linesOf(view.words, TEXT.width - 12)
  local above = math.floor(view.share * math.max(0, #lines - TEXT.seen) + 0.5)
  local middle = above + math.ceil(TEXT.seen / 2) + 1
  self.pieces:drawList(TEXT, #lines, middle, function(index, y)
    self.frame.font.draw(lines[index], TEXT.x + 3, y + 1, INK.answer)
  end)
end

function PadModsScreen:paint(view)
  local room = view.tab and 60 or S.width - 12
  self.pieces:drawTitle(self.frame:fitted(view.title, room, self.frame.INK.title))
  if view.tab then self.pieces:drawTabs(TABS, view.tab) end
  local left = SHAPES[view.shape](self, view)
  if view.notice then self.frame:drawWords(view.notice) else self.pieces:drawKeys(view.keys) end
  if view.said then
    self.pieces:drawSaid({ text = view.said.text, cursor = view.said.cursor,
      answers = view.said.isQuestion and PadAnswers.words(self.engine) or nil }, self.frame.age)
  end
  return left
end

-- It answers with how many lines of a card are out of sight.
function PadModsScreen:draw(view)
  local left
  self.frame:draw(function() left = self:paint(view) end)
  return left
end

return PadModsScreen
