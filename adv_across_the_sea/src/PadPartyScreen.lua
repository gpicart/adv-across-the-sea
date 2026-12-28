-- Draws the POKéPAD's team: on the left the same card as in the summary, so
-- nothing moves on going in, and on the right the six.  What can be done with
-- one takes the place of the six, and what it holds is said at the bottom.
local folder = (...):gsub("[^.]+$", "")
local PadFrame = require(folder .. "PadFrame")
local Padlock = require(folder .. "Padlock")
local PadPainter = require(folder .. "PadPainter")
local PadPieces = require(folder .. "PadPieces")
local PadSmallIcon = require(folder .. "PadSmallIcon")
local PassPainter = require(folder .. "PassPainter")
local SummaryCard = require(folder .. "SummaryCard")

local PadPartyScreen = {}
PadPartyScreen.__index = PadPartyScreen

local C, ink = PadPainter.COLORS, PadPainter.ink
local ROW = { x = 90, y = 33, width = 133, height = 17, pitch = 16, name = 100, state = 158, mark = 165, level = 182 }
local BAR = { x = 186, y = 10, width = 36, height = 6 }
local LIST = { x = 91, wide = 131, half = 65, column = 67 }
local STAT = { x = 94, y = 35, column = 68, value = 56, pitch = 19 }
local RIGHT, HELD_Y, HELD_SIZE = 221, 139, 16
local LIMIT = { x = 74, y = 14 }
local LOCKED = "a4463c"
local READY = { x = 176, y = 132, width = 47, height = 15 }

local INK = {
  word = ink("383c54", nil, true), chosen = ink("be2c2c", nil, true), out = ink("9c9684", nil, true),
  level = ink("5c5c6c", nil, true), move = ink("2c62b4", nil, true), mark = ink("ffffff", nil, true),
  order = ink("543614", nil, true), won = ink("2c7c3c", nil, true),
}
local FILLS = { green = { "78e078", "38a848" }, yellow = { "f8d848", "d09820" }, red = { "f87858", "c83828" } }
local MARKS = { ABLE = "48985c", LEARNED = "4c78c0" }
local NOT_ABLE = "a09880"

-- `engine`: BagChrome, PartyMenu and what src/SummaryCard.lua asks for.
function PadPartyScreen.new(frame, engine)
  local function icon(id, x, y) engine.BagChrome.drawItemIcon(id, x, y) end
  local pieces = PadPieces.new(frame.font, icon)
  return setmetatable({ frame = frame, font = frame.font, engine = engine, pieces = pieces,
    icons = PadSmallIcon.new(icon, HELD_SIZE), card = SummaryCard.new(engine, frame, pieces) }, PadPartyScreen)
end

local function box(hex, x, y, width, height)
  love.graphics.setColor(PassPainter.color(hex))
  love.graphics.rectangle("fill", x, y, width, height)
  love.graphics.setColor(1, 1, 1, 1)
end

function PadPartyScreen:right(text, x, y, look)
  self.font.draw(text, x - self.font.measure(text, look), y, look)
end

-- How high they can be to battle here, beside the title.
function PadPartyScreen:drawLimit(level)
  local words = "MAX Lv" .. level
  local width = self.font.measure(words, INK.order) + 19
  love.graphics.draw(self.pieces:box(width, 13, C.brass, C.edge, 5), LIMIT.x, LIMIT.y)
  love.graphics.draw(Padlock.small(), LIMIT.x + 4, LIMIT.y + 1)
  self.font.draw(words, LIMIT.x + 15, LIMIT.y - 1, INK.order)
end

function PadPartyScreen:drawTitle(title)
  if not title.text then
    self.frame:drawTop("POKéMON")
    if title.limit then self:drawLimit(title.limit) end
    return
  end
  self.pieces:drawTitle(title.text)
  local look, held = PadFrame.INK.time, title.held
  if title.count then self:right(title.count, RIGHT, 13, look) end
  if not held then return end
  self:right(held.name, RIGHT, 13, look)
  if held.icon then self.pieces:drawItem(held.icon, RIGHT - self.font.measure(held.name, look) - 21, 12, 0.7) end
end

function PadPartyScreen:drawBar(row, y)
  local menu = self.engine.PartyMenu
  local full = menu.hpBarFraction(row.hp, row.most, BAR.width - 2)
  local light, dark = unpack(FILLS[menu.hpBarLevelName(row.hp, row.most)])
  love.graphics.draw(self.pieces:box(BAR.width, BAR.height, "b8ac88", "4c4a5c", 2), BAR.x, y)
  if full == 0 then return end
  box(light, BAR.x + 1, y + 1, full, 1)
  box(dark, BAR.x + 1, y + 2, full, 2)
  box(PadPainter.shaded(dark, 0.8), BAR.x + 1, y + 4, full, 1)
end

-- "Lv" goes when it would touch the name.
function PadPartyScreen:drawLevel(row, y)
  if not row.level then return end
  local words = "Lv" .. row.level
  local left = ROW.level - self.font.measure(words, INK.level)
  if ROW.name + self.font.measure(row.name, INK.word) + 3 > left then words = tostring(row.level) end
  self:right(words, ROW.level, y + 2, INK.level)
end

function PadPartyScreen:drawMark(words, y)
  local fill = MARKS[words] or NOT_ABLE
  local width = self.font.measure(words, INK.mark) + 10
  love.graphics.draw(self.pieces:box(width, 12, fill, PadPainter.shaded(fill, 0.7), 4), ROW.mark, y + 2)
  self.font.draw(words, ROW.mark + 5, y + 1, INK.mark)
end

-- In the place of its HP: it does not battle here.
function PadPartyScreen:drawLock(row, y)
  local width, edge = RIGHT - ROW.mark + 1, PadPainter.shaded(LOCKED, 0.6)
  love.graphics.draw(self.pieces:box(width, 13, LOCKED, edge, 4), ROW.mark, y + 2)
  love.graphics.draw(Padlock.small(), ROW.mark + 5, y + 3)
  self:right("Lv" .. (row.level or "?"), RIGHT - 6, y + 1, INK.mark)
end

-- Which one it is of those chosen.
function PadPartyScreen:drawOrder(order, y)
  love.graphics.draw(self.pieces:box(13, 13, C.brass, C.brown, 6), ROW.mark, y + 2)
  self.frame:middle(tostring(order), ROW.mark, y + 2, 14, INK.order)
end

function PadPartyScreen:drawHealth(row, y)
  if row.ailment > 0 then self.card:drawAilment(row.ailment, ROW.state, y + 4) else self:drawLevel(row, y) end
  self:right(("%d/%d"):format(row.hp, row.most), RIGHT, y - 1, INK.word)
  self:drawBar(row, y + BAR.y)
end

function PadPartyScreen:drawRow(row, y)
  if row.isMoving then
    love.graphics.draw(self.pieces:box(ROW.width, ROW.height, "d4e4f4", "4c78c0"), ROW.x, y)
  end
  if row.isChosen then
    self.pieces:drawHeld(ROW.x, y, ROW.width, ROW.height)
    PadFrame.arrow(ROW.x + 3, y + 4)
  end
  local isDull = row.isOut or row.isLocked
  self.font.draw(row.name, ROW.name, y + 2, row.isChosen and INK.chosen or isDull and INK.out or INK.word)
  if row.order then return self:drawOrder(row.order, y) end
  if row.mark then return self:drawMark(row.mark, y) end
  if row.isLocked then return self:drawLock(row, y) end
  if not row.isEgg then self:drawHealth(row, y) end
end

function PadPartyScreen:drawRows(rows)
  for place, row in ipairs(rows) do
    if row then self:drawRow(row, ROW.y + (place - 1) * ROW.pitch) end
  end
end

function PadPartyScreen:drawAction(action, x, y, width, isChosen)
  if isChosen then
    self.pieces:drawHeld(x, y, width, ROW.pitch)
    PadFrame.arrow(x + 3, y + 4)
  end
  self.font.draw(action.words, x + 10, y + 1, isChosen and INK.chosen or action.isMove and INK.move or INK.word)
end

local function oneColumn(actions)
  local column = {}
  for index in ipairs(actions) do column[index] = index end
  return { column }
end

function PadPartyScreen:drawActions(actions)
  local columns, top = actions.columns or oneColumn(actions), ROW.y
  if actions.ask then
    self.font.draw(actions.ask, LIST.x + 3, top + 1, INK.level)
    top = top + ROW.pitch
  end
  local width = #columns > 1 and LIST.half or LIST.wide
  for side, column in ipairs(columns) do
    for line, index in ipairs(column) do
      self:drawAction(actions[index], LIST.x + (side - 1) * LIST.column, top + (line - 1) * ROW.pitch, width,
        index == actions.chosen)
    end
  end
end

-- In two columns: the box with the words is under them.
function PadPartyScreen:drawGrowth(growth)
  self.pieces:drawCard(ROW.x, ROW.y, ROW.width, STAT.pitch * 3 + 4)
  for index, stat in ipairs(growth) do
    local x = STAT.x + math.floor((index - 1) / 3) * STAT.column
    local y = STAT.y + (index - 1) % 3 * STAT.pitch + 2
    self.font.draw(stat.name, x, y, INK.level)
    self:right(stat.value, x + STAT.value, y, growth.isWon and INK.won or INK.word)
  end
end

function PadPartyScreen:drawHeldItem(item)
  local look, image = PadPieces.INK.word, self.icons:of(item.id)
  self:right(item.name, RIGHT, HELD_Y - 6, look)
  if not image then return end
  love.graphics.draw(image, RIGHT - self.font.measure(item.name, look) - 4 - image:getWidth(),
    HELD_Y - math.floor(image:getHeight() / 2))
end

function PadPartyScreen:drawReady()
  self.pieces:drawHeld(READY.x, READY.y, READY.width, READY.height)
  PadFrame.arrow(READY.x + 4, READY.y + 3)
  self.font.draw("READY", READY.x + 12, READY.y + 1, INK.chosen)
end

-- `view`: what src/PadPartyView.lua reads.
function PadPartyScreen:draw(view)
  self.frame:draw(function()
    self:drawTitle(view.title)
    self.card:draw(nil, view.card)
    if view.actions then self:drawActions(view.actions)
    elseif view.growth then self:drawGrowth(view.growth)
    else self:drawRows(view.rows) end
    self.pieces:drawKeys(view.keys)
    if view.held then self:drawHeldItem(view.held) end
    if view.isReady then self:drawReady() end
    if view.said then self.pieces:drawSaid(view.said, self.frame.age) end
  end)
end

return PadPartyScreen
