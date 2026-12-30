-- Draws a shop on the POKéPAD: the money on the title bar, six things with
-- their prices on the left and, on the right, the card of the one under the
-- cursor, where it is also said how many are bought.
local folder = (...):gsub("[^.]+$", "")
local DecorPicture = require(folder .. "DecorPicture")
local MoveCategory = require(folder .. "MoveCategory")
local PadFrame = require(folder .. "PadFrame")
local PadPainter = require(folder .. "PadPainter")
local PadPieces = require(folder .. "PadPieces")
local PadTypes = require(folder .. "PadTypes")
local PassPainter = require(folder .. "PassPainter")

local PadShopScreen = {}
PadShopScreen.__index = PadShopScreen

local S, C, ink = PadPainter.SCREEN, PadPainter.COLORS, PadPainter.ink
local RED, NAVY, SHADE = "be2c2c", "383c54", "ece2c4"
local RIGHT = S.x + S.width - 6
local ROW = { x = 17, y = 33, width = 117, height = 17, pitch = 16, name = 11, price = 113, gap = 2 }
local BAR = { x = 136, y = 36, height = 90 }
local CARD = { x = 141, y = 33, width = 82, height = 96, margin = 5 }
local INSIDE = { x = CARD.x + CARD.margin, right = CARD.x + CARD.width - CARD.margin,
  width = CARD.width - CARD.margin * 2 }
local HEAD = { y = CARD.y + CARD.margin, icon = 3, beside = INSIDE.x + PadPieces.SLOT + 3, second = 16,
  mark = INSIDE.right - MoveCategory.WIDTH, -- where a machine's category goes
  apart = 1 } -- the PP's number from its label
local TEXT = { y = 74, pitch = 11, tight = 10, lines = 5, closest = 8 } -- closer together when they fill the card
local MANY = { label = 73, box = 86, height = 17, total = 104, left = 115 }

local INK = {
  word = ink(NAVY, nil, true), chosen = ink(RED, nil, true), note = ink("7c7c84", nil, true),
  way = ink("8c8468", nil, true), dear = ink("b8a888", nil, true), number = ink(NAVY, SHADE),
}
local function narrow(look) return { font = "small_narrow", colors = look.colors } end

-- `engine`: BagChrome, for the pictures of the items, Kit, Types and what
-- src/DecorPicture.lua needs; `categories`: src/MoveCategory.lua.
function PadShopScreen.new(frame, engine, categories)
  local function icon(id, x, y) engine.BagChrome.drawItemIcon(id, x, y) end
  return setmetatable({ frame = frame, font = frame.font, engine = engine, categories = categories,
    decor = DecorPicture.new(engine), pieces = PadPieces.new(frame.font, icon) }, PadShopScreen)
end

function PadShopScreen:right(text, x, y, look)
  self.font.draw(text, x - self.font.measure(text, look), y, look)
end

-- In smaller letters when it does not fit, and then no more than fits.
function PadShopScreen:drawFitted(text, x, y, width, look)
  if self.font.measure(text, look) > width then look = narrow(look) end
  self.font.draw(self.frame:fitted(text, width, look), x, y, look)
end

function PadShopScreen:drawRow(row, y, isChosen)
  local plain = row.isWay and INK.way or row.isFar and INK.dear or INK.word
  local look, room = isChosen and INK.chosen or plain, ROW.price - ROW.name
  if row.price then
    local note = row.isDear and INK.dear or isChosen and INK.chosen or INK.note
    self:right(row.price, ROW.x + ROW.price, y + 2, note)
    room = room - self.font.measure(row.price, note) - ROW.gap
  end
  self:drawFitted(row.name, ROW.x + ROW.name, y + 2, room, look)
end

function PadShopScreen:drawList(view)
  for line, row in ipairs(view.rows) do
    local y, isHeld = ROW.y + (line - 1) * ROW.pitch, line == view.cursor
    if isHeld then
      self.pieces:drawHeld(ROW.x, y, ROW.width, ROW.height)
      PadFrame.arrow(ROW.x + 4, y + 4)
    end
    self:drawRow(row, y, isHeld)
  end
  if view.count > #view.rows then
    PadPieces.drawBar(BAR.x, BAR.y, BAR.height, view.count, #view.rows, view.above)
  end
end

-- A machine's number, or the PP a move of a tutor's has.  A whole space in
-- "PP 15" would take it under the mark of the category.
function PadShopScreen:drawName(card, y)
  if not card.points then return self.font.draw(card.name, HEAD.beside, y, INK.word) end
  self.font.draw("PP", HEAD.beside, y, INK.note)
  self.font.draw(card.points, HEAD.beside + self.font.measure("PP", INK.note) + HEAD.apart, y, INK.word)
end

-- Beside its picture: a machine's number and its type, or how many there are.
function PadShopScreen:drawHead(card)
  local x, y = INSIDE.x, HEAD.y
  self.pieces:drawSlot(x, y)
  if card.decor then
    self.decor:draw(card.decor, x + PadPieces.SLOT / 2, y + PadPieces.SLOT / 2)
  else
    self.pieces:drawItem(card.icon, x + HEAD.icon, y + HEAD.icon)
  end
  if card.move then
    self:drawName(card, y)
    if card.move.category then self.categories:draw(card.move.category, HEAD.mark, y + 2) end
    PadTypes.drawBadge(self.engine, self.frame, card.move.type, HEAD.beside, y + HEAD.second - 1)
  elseif card.owned then
    self.font.draw(card.label, HEAD.beside, y, INK.note)
    self.font.draw(card.owned, HEAD.beside, y + HEAD.second - 2, INK.word)
  end
  love.graphics.setColor(PassPainter.color(C.rule))
  love.graphics.rectangle("fill", x, y + PadPieces.SLOT + 3, INSIDE.width, 1)
  love.graphics.setColor(1, 1, 1, 1)
end

function PadShopScreen:drawText(text, y, most)
  local look = INK.word
  local lines = self.pieces:lines(text, INSIDE.width, look)
  if #lines > most then
    look = narrow(look)
    lines = self.pieces:lines(text, INSIDE.width, look)
  end
  local pitch = #lines < most and TEXT.pitch or #lines == most and TEXT.tight or TEXT.closest
  if #lines > most then y = y - 2 end
  for index = 1, math.min(#lines, most + 1) do
    self.font.draw(lines[index], INSIDE.x, y + (index - 1) * pitch, look)
  end
end

function PadShopScreen:drawFacts(move)
  self.font.draw("PWR", INSIDE.x, TEXT.y, INK.note)
  self.font.draw(move.power, INSIDE.x + 19, TEXT.y, INK.word)
  self:right(move.accuracy, INSIDE.right, TEXT.y, INK.word)
  self:right("ACC", INSIDE.right - 17, TEXT.y, INK.note)
end

function PadShopScreen:drawAbout(card)
  if not card.move then return self:drawText(card.text, TEXT.y, TEXT.lines) end
  self:drawFacts(card.move)
  self:drawText(card.text, TEXT.y + TEXT.pitch, TEXT.lines - 1)
end

function PadShopScreen:drawBuying(buying)
  self.font.draw("HOW MANY", INSIDE.x, MANY.label, INK.note)
  self.pieces:drawHeld(INSIDE.x, MANY.box, INSIDE.width, MANY.height)
  PadPieces.drawTip(INSIDE.x + 6, MANY.box + 7, -1)
  PadPieces.drawTip(INSIDE.x + 6, MANY.box + 10, 1)
  self:right(("x%02d"):format(buying.quantity), INSIDE.right - 6, MANY.box + 1, INK.number)
  self.font.draw("COST", INSIDE.x, MANY.total, INK.note)
  self:right(buying.total, INSIDE.right, MANY.total, INK.chosen)
  self.font.draw("LEFT", INSIDE.x, MANY.left, INK.note)
  self:right(buying.left, INSIDE.right, MANY.left, INK.word)
end

-- How many of a machine are in the bag has no room on its card.
function PadShopScreen:drawFoot(view)
  self.pieces:drawKeys(view.keys)
  local card = view.card
  if card.move then self:right(card.label .. " " .. card.owned, RIGHT, PadFrame.FOOT + 1, INK.word) end
end

-- `view`: what src/PadShopView.lua reads, or src/HirePage.lua and
-- src/LessonPage.lua with a `title`.
function PadShopScreen:draw(view)
  self.frame:draw(function()
    self.pieces:drawTitle(view.title or "BUY")
    self:right(view.money, RIGHT, S.y + 1, PadFrame.INK.time)
    self:drawList(view)
    self.pieces:drawCard(CARD.x, CARD.y, CARD.width, CARD.height)
    self:drawHead(view.card)
    if view.buying then self:drawBuying(view.buying) else self:drawAbout(view.card) end
    self:drawFoot(view)
    if view.said then self.pieces:drawSaid(view.said, self.frame.age) end
  end)
end

return PadShopScreen
