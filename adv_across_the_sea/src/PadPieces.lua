-- What the bag and the summary have in common on the POKéPAD's cover
-- (src/PadFrame.lua): the title with its tabs, cards, the row under the
-- cursor, an item's icon, the box with what the game says, and the line that
-- says what each button does.  The team has them too.
local folder = (...):gsub("[^.]+$", "")
local PadFrame = require(folder .. "PadFrame")
local PadPainter = require(folder .. "PadPainter")
local PassPainter = require(folder .. "PassPainter")

local PadPieces = {}
PadPieces.__index = PadPieces

local S, C, ink, round = PadPainter.SCREEN, PadPainter.COLORS, PadPainter.ink, PadPainter.round
local TAB = { y = S.y + 2, height = 13, pad = 5, gap = 3, chip = 10, chipHeight = 10 }
local FOOT = S.y + S.height - S.bottom + 2
local RED = "be2c2c"
local BOX = { x = 15, bottom = 146, width = 210, height = 49, margin = 8, pitch = 15, gap = 8 }
local ANSWER = { width = 43, height = 15, gap = 2 }

PadPieces.INK = {
  open = ink("121c40", nil, true), closed = ink("96a4d2", nil, true),
  key = ink(RED, nil, true), word = ink("5c5c6c", nil, true),
  said = ink("383c54", "ece2c4"), answer = ink("383c54", nil, true), chosen = ink(RED, nil, true),
}
local INK = PadPieces.INK
PadPieces.SLOT = 30
PadPieces.KEYS_X = S.x + 6 -- where the line of the buttons starts

-- `drawIcon(id, x, y)`: the engine's drawing of an item, 24 by 24, asked for
-- each time because other mods change it.
function PadPieces.new(font, drawIcon)
  return setmetatable({ font = font, drawIcon = drawIcon, painted = {} }, PadPieces)
end

-- A box with an edge, painted once for each look.
function PadPieces:box(width, height, fill, edge, radius)
  local key = table.concat({ width, height, fill, edge, radius or 3 }, " ")
  if not self.painted[key] then
    local on = PassPainter.new(width, height)
    round(on, edge, 0, 0, width, height, radius or 3)
    round(on, fill, 1, 1, width - 2, height - 2, (radius or 3) - 1)
    self.painted[key] = on:image()
  end
  return self.painted[key]
end

function PadPieces:drawCard(x, y, width, height)
  love.graphics.draw(self:box(width, height, "f0e4c4", C.rule), x, y)
end

-- Draws with `paint` nothing out of a part of the screen.
function PadPieces.within(x, y, width, height, paint)
  local left, top = love.graphics.transformPoint(x, y)
  local right, bottom = love.graphics.transformPoint(x + width, y + height)
  love.graphics.push("all")
  love.graphics.intersectScissor(left, top, right - left, bottom - top)
  paint()
  love.graphics.pop()
end

-- What the cursor is on.
function PadPieces:drawHeld(x, y, width, height)
  love.graphics.draw(self:box(width, height, "fff4c8", C.bronze), x, y)
end

-- Where the picture of an item stands, 24 by 24 at 3 pixels from the corner.
function PadPieces:drawSlot(x, y)
  local size, floor = PadPieces.SLOT, 17
  love.graphics.draw(self:box(size, size, "ffffff", C.rule, 4), x, y)
  love.graphics.draw(self:box(size - 2, size - floor - 1, "f0ead4", "f0ead4", 3), x + 1, y + floor)
end

function PadPieces:drawTitle(title)
  self.font.draw(title, S.x + 6, S.y + 1, PadFrame.INK.title)
end

-- The words of an open tab: dark on brass, white on a colour of its own.
local function openInk(tab)
  return tab.color and ink("ffffff", PadPainter.shaded(tab.color, 0.5), true) or INK.open
end

-- The arrow beside a tab that has another behind it.
local MORE = { width = 4, height = 7, gap = 3,
  [">"] = { "a...", "aa..", "aaa.", "aaaa", "aaa.", "aa..", "a..." },
  ["<"] = { "...a", "..aa", ".aaa", "aaaa", ".aaa", "..aa", "...a" },
}

function PadPieces:drawMore(way, x, isLit)
  local key = way .. (isLit and " lit" or "")
  self.painted[key] = self.painted[key]
    or PadPainter.picture({ colors = { a = isLit and C.brass or "96a4d2" }, rows = MORE[way] })
  love.graphics.draw(self.painted[key], x, TAB.y + (TAB.height - MORE.height) / 2)
end

-- `x` is the right edge; it answers with the left one.
function PadPieces:drawTab(tab, x, isOpen)
  local width = self.font.measure(tab.name, INK.open) + TAB.pad * 2
  if isOpen then
    love.graphics.draw(self:box(width, TAB.height, tab.color or C.brass, C.edge, 5), x - width, TAB.y)
  elseif tab.color then
    local dull = PadPainter.shaded(tab.color, 0.75)
    love.graphics.draw(self:box(TAB.chip, TAB.chipHeight, dull, C.edge), x - TAB.chip, TAB.y + 2)
    return x - TAB.chip
  end
  self.font.draw(tab.name, x - width + TAB.pad, TAB.y - 1, isOpen and openInk(tab) or INK.closed)
  return x - width
end

-- The tabs at the right of the title bar: { name, color, after, before }.
-- One with a colour of its own is only a chip of it while it is closed.
-- `after` is ">" and `before` "<" when there is another behind it that way,
-- with `isLit` while the pad goes there.
function PadPieces:drawTabs(tabs, open)
  local x = S.x + S.width - 5
  for index = #tabs, 1, -1 do
    local tab, isOpen = tabs[index], index == open
    if tab.after then
      x = x - MORE.width - MORE.gap
      self:drawMore(tab.after, x + MORE.gap, tab.isLit)
    end
    x = self:drawTab(tab, x, isOpen) - (tab.color and TAB.gap or 0)
    if tab.before then
      x = x - MORE.width - MORE.gap
      self:drawMore(tab.before, x, tab.isLit)
    end
  end
end

function PadPieces:drawItem(id, x, y, scale)
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.scale(scale or 1)
  self.drawIcon(id, 0, 0)
  love.graphics.pop()
end

-- The arrows of the pad: left and right, or up and down.
local ARROWS = {
  ["<>"] = { colors = { r = RED }, rows = {
    "...r...r...", "..rr...rr..", ".rrr...rrr.", "rrrr...rrrr", ".rrr...rrr.", "..rr...rr..", "...r...r..." } },
  ["^v"] = { colors = { r = RED }, rows = {
    "...r...", "..rrr..", ".rrrrr.", "rrrrrrr", ".......", ".......", "rrrrrrr", ".rrrrr.", "..rrr..", "...r..." } },
}

-- It answers with how wide it is.
function PadPieces:drawKey(key, x)
  if not ARROWS[key] then
    self.font.draw(key, x, FOOT, INK.key)
    return self.font.measure(key, INK.key)
  end
  self.painted[key] = self.painted[key] or PadPainter.picture(ARROWS[key])
  local arrows = self.painted[key]
  love.graphics.draw(arrows, x, FOOT + 7 - math.floor(arrows:getHeight() / 2))
  return arrows:getWidth()
end

-- The arrow of a value that has another one before it.
function PadPieces.drawBefore(x, y)
  love.graphics.setColor(PassPainter.color(RED))
  for column = 0, 3 do love.graphics.rectangle("fill", x + 3 - column, y + 1 + column, 1, 7 - column * 2) end
  love.graphics.setColor(1, 1, 1, 1)
end

-- Where a list of `count` rows is, with `seen` of them in sight after `above`.
function PadPieces.drawBar(x, y, height, count, seen, above)
  local part = math.floor(height * seen / count)
  love.graphics.setColor(PassPainter.color(C.band))
  love.graphics.rectangle("fill", x, y, 3, height)
  love.graphics.setColor(PassPainter.color(C.bronze))
  love.graphics.rectangle("fill", x, y + math.floor((height - part) * above / (count - seen)), 3, part)
  love.graphics.setColor(1, 1, 1, 1)
end

-- How many rows are above the first in sight.
function PadPieces.above(chosen, count, seen)
  return math.max(0, math.min(chosen - math.ceil(seen / 2) - 1, count - seen))
end

-- A list with its bar when it is long.  `box`: x, y, width, pitch, seen, and
-- `isText` when there is no cursor to draw.  `paint(index, y, right,
-- isChosen)` draws a row, which ends at `right`.
function PadPieces:drawList(box, count, chosen, paint)
  local above = PadPieces.above(chosen, count, box.seen)
  local right = box.x + box.width
  if count > box.seen then
    PadPieces.drawBar(right - 3, box.y + 1, box.seen * box.pitch - 2, count, box.seen, above)
    right = right - 5
  end
  for line = 1, math.min(box.seen, count) do
    local index, y = above + line, box.y + (line - 1) * box.pitch
    local isChosen = index == chosen and not box.isText
    if isChosen then self:drawHeld(box.x, y, right - box.x, box.pitch + 1) end
    paint(index, y, right, isChosen)
  end
end

-- The line at the bottom, which answers with where it ends: { { "A", "Use" }, { "<>", "Page" } }.
function PadPieces:drawKeys(keys)
  local x = PadPieces.KEYS_X
  for _, key in ipairs(keys) do
    x = x + self:drawKey(key[1], x) + 4
    self.font.draw(key[2], x, FOOT, INK.word)
    x = x + self.font.measure(key[2], INK.word) + 12
  end
  return x - 12
end

-- How long that line is, when its buttons are letters.
function PadPieces:keysWidth(keys)
  local width = -12
  for _, key in ipairs(keys) do
    width = width + self.font.measure(key[1], INK.key) + self.font.measure(key[2], INK.word) + 16
  end
  return width
end

function PadPieces:lines(text, width, look)
  local out = {}
  for line in (self.font.wrap(text, width, look) .. "\n"):gmatch("(.-)\n") do out[#out + 1] = line end
  return out
end

-- A small arrow, a row at a time; `by` is 1 for down and -1 for up.
function PadPieces.drawTip(x, y, by)
  love.graphics.setColor(PassPainter.color(RED))
  for row = 0, 2 do love.graphics.rectangle("fill", x + row, y + row * by, 5 - row * 2, 1) end
  love.graphics.setColor(1, 1, 1, 1)
end

-- Side by side, at the right of the box.
function PadPieces:drawAnswers(said, y)
  local x = BOX.x + BOX.width - BOX.margin - #said.answers * (ANSWER.width + ANSWER.gap) + ANSWER.gap
  for index, answer in ipairs(said.answers) do
    local isChosen = index == said.cursor
    if isChosen then
      self:drawHeld(x, y, ANSWER.width, ANSWER.height)
      PadFrame.arrow(x + 4, y + 4)
    end
    self.font.draw(answer, x + 12, y + 2, isChosen and INK.chosen or INK.answer)
    x = x + ANSWER.width + ANSWER.gap
  end
end

-- What the game says, over the bottom of the page: { text, answers, cursor }.
-- The box grows upwards for answers and long words.  `age`: seconds, for the
-- arrow that waits, or nil when A does not go on.
function PadPieces:drawSaid(said, age)
  local lines = self:lines(said.text, BOX.width - BOX.margin * 2, INK.said)
  local inside = #lines * BOX.pitch + (said.answers and ANSWER.height + 1 or 0)
  local height = math.max(BOX.height, inside + BOX.gap)
  local y = BOX.bottom - height
  love.graphics.draw(self:box(BOX.width, height, "fffaea", C.bronze, 4), BOX.x, y)
  local top = y + math.floor((height - inside) / 2)
  for index, line in ipairs(lines) do
    self.font.draw(line, BOX.x + BOX.margin, top + (index - 1) * BOX.pitch, INK.said)
  end
  if said.answers then return self:drawAnswers(said, BOX.bottom - ANSWER.height - 4) end
  if age then PadPieces.drawTip(BOX.x + BOX.width - 13, BOX.bottom - 8 + math.floor(age * 3) % 2, 1) end
end

return PadPieces
