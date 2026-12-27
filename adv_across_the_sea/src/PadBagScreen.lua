-- Draws the POKéPAD's bag: the pockets on the title bar, six items on the
-- left and, on the right, the card of the one under the cursor.  What can be
-- done with it, and what the bag asks, are on the card too.
local folder = (...):gsub("[^.]+$", "")
local MoveCategory = require(folder .. "MoveCategory")
local PadFrame = require(folder .. "PadFrame")
local PadPainter = require(folder .. "PadPainter")
local PadPieces = require(folder .. "PadPieces")
local PadTypes = require(folder .. "PadTypes")
local PassPainter = require(folder .. "PassPainter")

local PadBagScreen = {}
PadBagScreen.__index = PadBagScreen

local C, ink = PadPainter.COLORS, PadPainter.ink
local RED, NAVY, SHADE = "be2c2c", "383c54", "ece2c4"
local ROW = { x = 17, y = 33, width = 101, height = 17, pitch = 16, name = 11, note = 97 }
local BAR = { x = 120, y = 36, height = 90 }
local CARD = { x = 125, y = 33, width = 98, height = 96, margin = 5 }
local ICON = 3 -- from the corner of its slot
local NAME = { x = 162, y = 36, width = 60, pitch = 12, right = 219 }
local TEXT = { x = 130, y = 74, width = 89, pitch = 11, lines = 4 }
local MONEY = PadPainter.SCREEN.x + PadPainter.SCREEN.width - 6 -- its right end
local LAST = 115 -- the line of answers and quantities, on the card
local CHOICE = { x = 138, y = 76, wide = 41, pitch = 16, height = 56 }
-- A machine's: its type beside its name, the move under them, and its numbers
-- over what the move does.
local MACHINE = { badge = 188, text = 85, pitch = 10 }

-- What the slot of the card has while the pocket is put in order: lines from
-- the longest to the shortest, and an arrow down.
local SORT_PICTURE = { colors = { r = RED, d = "8c1c24", n = NAVY, s = "7c84a4" }, rows = {
  "....rr............", "....rr...nnnnnnnnn", "....rr...nnnnnnnnn", "....rr...sssssssss", "....rr............",
  "....rr...nnnnnnn..", "....rr...nnnnnnn..", "....rr...sssssss..", "....rr............", "....rr...nnnnn....",
  "rrrrrrrr.nnnnn....", "drrrrrrd.sssss....", ".drrrrd...........", "..drrd...nnn......", "...dd....nnn......",
  ".........sss......" } }

local INK = {
  word = ink(NAVY, nil, true), chosen = ink(RED, nil, true), note = ink("7c7c84", nil, true),
  way = ink("8c8468", nil, true), title = ink(RED, SHADE),
  number = ink(NAVY, SHADE), mark = ink("ffffff", nil, true),
}
-- A long name goes in smaller letters.
local NAME_LOOKS = { INK.title, { font = "narrow", colors = INK.title.colors }, INK.chosen }

-- `engine`: BagChrome, for the pictures of the items, Kit and Types;
-- `categories`: src/MoveCategory.lua, for a machine's.
function PadBagScreen.new(frame, engine, categories)
  local function icon(id, x, y) engine.BagChrome.drawItemIcon(id, x, y) end
  return setmetatable({ frame = frame, font = frame.font, engine = engine, categories = categories,
    pieces = PadPieces.new(frame.font, icon) }, PadBagScreen)
end

local function box(hex, x, y, width, height)
  love.graphics.setColor(PassPainter.color(hex))
  love.graphics.rectangle("fill", x, y, width, height)
  love.graphics.setColor(1, 1, 1, 1)
end

function PadBagScreen:right(text, x, y, look)
  self.font.draw(text, x - self.font.measure(text, look), y, look)
end

-- The item SELECT uses on the map.
function PadBagScreen:drawRegistered(x, y)
  local width = self.font.measure("SELECT", INK.mark) + 6
  love.graphics.draw(self.pieces:box(width, 11, "5896dc", "2c5c98", 3), x - width, y)
  self.font.draw("SELECT", x - width + 3, y - 1, INK.mark)
end

function PadBagScreen:drawRow(row, y, isChosen)
  local font, note = self.font, ROW.x + ROW.note
  if row.note then
    self:right(row.note, note, y + 2, INK.note)
    note = note - font.measure(row.note, INK.note) - 3
  elseif row.isRegistered then
    self:drawRegistered(note, y + 3)
    note = note - 40
  end
  local look = isChosen and INK.chosen or row.isWay and INK.way or INK.word
  font.draw(self.frame:fitted(row.name, note - ROW.x - ROW.name, look), ROW.x + ROW.name, y + 2, look)
end

-- Where the item that is being moved would go.
local function drawGap(y)
  box(C.bronze, ROW.x + 2, y - 1, ROW.width - 4, 3)
  box(C.bright, ROW.x + 3, y, ROW.width - 6, 1)
  PadFrame.arrow(ROW.x + 1, y - 4)
end

function PadBagScreen:drawList(view)
  for line, row in ipairs(view.rows) do
    local y = ROW.y + (line - 1) * ROW.pitch
    local isHeld = line == (view.moving or view.cursor)
    if isHeld then self.pieces:drawHeld(ROW.x, y, ROW.width, ROW.height) end
    if isHeld and not view.moving then PadFrame.arrow(ROW.x + 4, y + 4) end
    self:drawRow(row, y, isHeld)
  end
  if view.moving then drawGap(ROW.y + (view.cursor - 1) * ROW.pitch) end
end

-- A bar beside the rows, when they do not fit.
local function drawBar(view)
  local seen, count = #view.rows, view.count
  if count <= seen then return end
  local size = math.max(8, math.floor(BAR.height * seen / count))
  box(C.band, BAR.x, BAR.y, 3, BAR.height)
  box(C.bronze, BAR.x, BAR.y + math.floor((BAR.height - size) * view.above / (count - seen)), 3, size)
end

function PadBagScreen:nameOf(name)
  local lines, look
  for _, each in ipairs(NAME_LOOKS) do
    lines, look = self.pieces:lines(name, NAME.width, each), each
    local widest = 0
    for _, line in ipairs(lines) do widest = math.max(widest, self.font.measure(line, each)) end
    if widest <= NAME.width and #lines <= 2 then break end
  end
  return lines, look
end

function PadBagScreen:drawMachine(move)
  PadTypes.drawBadge(self.engine, self.frame, move.type, MACHINE.badge, NAME.y - 1)
  self.font.draw(self.frame:fitted(move.name, NAME.width, INK.word), NAME.x, NAME.y + NAME.pitch + 1, INK.word)
end

function PadBagScreen:drawPicture(card, x, y)
  if not card.isSort then return self.pieces:drawItem(card.icon, x + ICON, y + ICON) end
  self.sortPicture = self.sortPicture or PadPainter.picture(SORT_PICTURE)
  love.graphics.draw(self.sortPicture, x + ICON + 3, y + ICON + 4)
end

function PadBagScreen:drawHead(card)
  local x, y = CARD.x + CARD.margin, CARD.y + CARD.margin
  self.pieces:drawSlot(x, y)
  self:drawPicture(card, x, y)
  local lines, look = self:nameOf(card.name)
  for index, line in ipairs(lines) do self.font.draw(line, NAME.x, NAME.y + (index - 1) * NAME.pitch, look) end
  if card.move then
    self:drawMachine(card.move)
  end
  if card.note then
    self:right(card.note, NAME.right, NAME.y + 23, INK.word)
  elseif card.isRegistered then
    self:drawRegistered(NAME.right, NAME.y + 25)
  end
  box(C.rule, x, TEXT.y - 2, CARD.width - CARD.margin * 2, 1)
end

function PadBagScreen:drawText(text, y, pitch)
  for index, line in ipairs(self.pieces:lines(text, TEXT.width, INK.word)) do
    if index > TEXT.lines then return end
    self.font.draw(line, TEXT.x, (y or TEXT.y) + (index - 1) * (pitch or TEXT.pitch), INK.word)
  end
end

-- The mark of its category, as in the summary, its power and its accuracy.
function PadBagScreen:drawFacts(move)
  local x, step = TEXT.x, 46
  if move.category then
    self.categories:draw(move.category, x, TEXT.y + 2)
    x, step = x + MoveCategory.WIDTH + 3, 36
  end
  for _, fact in ipairs({ { "PWR", move.power }, { "ACC", move.accuracy } }) do
    self.font.draw(fact[1], x, TEXT.y, INK.note)
    self.font.draw(fact[2], x + self.font.measure(fact[1], INK.note) + 3, TEXT.y, INK.word)
    x = x + step
  end
end

function PadBagScreen:drawAbout(card)
  if not card.move then return self:drawText(card.text) end
  self:drawFacts(card.move)
  self:drawText(card.text, MACHINE.text, MACHINE.pitch)
end

function PadBagScreen:drawChoices(choices)
  local pitch = math.min(CHOICE.pitch, math.floor(CHOICE.height / math.ceil(#choices.words / choices.columns)))
  for place, word in ipairs(choices.words) do
    local column, line = (place - 1) % choices.columns, math.floor((place - 1) / choices.columns)
    local x, y = CHOICE.x + column * CHOICE.wide, CHOICE.y - 16 + pitch + line * pitch
    local isChosen = place == choices.chosen
    if isChosen then
      local width = word and self.font.measure(word, INK.chosen) or 0
      local isTight = pitch < 13
      self.pieces:drawHeld(x - 10, isTight and y + 1 or y - 1, width + 14, isTight and 12 or 15)
      PadFrame.arrow(x - 7, y + 2)
    end
    if word then self.font.draw(word, x, y, isChosen and INK.chosen or INK.word) end
  end
end

-- "^ 05 v  of 12"
function PadBagScreen:drawQuantity(quantity, note)
  self.pieces:drawHeld(TEXT.x, LAST - 6, 42, 17)
  self.pieces.drawTip(TEXT.x + 6, LAST + 1, -1)
  self.pieces.drawTip(TEXT.x + 6, LAST + 4, 1)
  self:right(("x%02d"):format(quantity), TEXT.x + 38, LAST - 5, INK.number)
  self:right(note, NAME.right, LAST - 3, INK.word)
end

function PadBagScreen:drawAnswers(answers, cursor)
  for index, answer in ipairs(answers) do
    local x, isChosen = TEXT.x + (index - 1) * 45, index == cursor
    if isChosen then
      self.pieces:drawHeld(x, LAST - 4, 43, 15)
      PadFrame.arrow(x + 4, LAST)
    end
    self.font.draw(answer, x + 12, LAST - 2, isChosen and INK.chosen or INK.word)
  end
end

function PadBagScreen:drawQuestion(question)
  self:drawText(question.text)
  if question.quantity then self:drawQuantity(question.quantity, question.note) end
  if question.answers then self:drawAnswers(question.answers, question.cursor) end
end

function PadBagScreen:drawCard(view)
  self.pieces:drawCard(CARD.x, CARD.y, CARD.width, CARD.height)
  self:drawHead(view.card)
  if view.question then return self:drawQuestion(view.question) end
  if view.choices then return self:drawChoices(view.choices) end
  self:drawAbout(view.card)
end

-- The items kept in the PC have a name of their own and no pockets.
function PadBagScreen:drawTop(view)
  if view.title then return self.frame:drawTop(view.title) end
  self.pieces:drawTitle("BAG")
  self.pieces:drawTabs(view.tabs, view.open)
end

-- `view`: what src/PadBagView.lua reads, or src/PadStoreView.lua.
function PadBagScreen:draw(view)
  self.frame:draw(function()
    self:drawTop(view)
    self:drawList(view)
    drawBar(view)
    self:drawCard(view)
    self.pieces:drawKeys(view.keys)
    if view.money then self:right(view.money, MONEY, PadFrame.FOOT, INK.number) end
    if view.message then self.pieces:drawSaid({ text = view.message }, self.frame.age) end
  end)
end

return PadBagScreen
