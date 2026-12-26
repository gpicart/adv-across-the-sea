-- What the bag and the summary have in common on the POKéPAD's cover
-- (src/PadFrame.lua): the title with its tabs, cards, the row under the
-- cursor, an item's icon, and the line that says what each button does.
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

PadPieces.INK = {
  open = ink("121c40", nil, true), closed = ink("96a4d2", nil, true),
  key = ink(RED, nil, true), word = ink("5c5c6c", nil, true),
}
local INK = PadPieces.INK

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

-- What the cursor is on.
function PadPieces:drawHeld(x, y, width, height)
  love.graphics.draw(self:box(width, height, "fff4c8", C.bronze), x, y)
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

-- The line at the bottom: { { "A", "Use" }, { "<>", "Page" } }.
function PadPieces:drawKeys(keys)
  local x = S.x + 6
  for _, key in ipairs(keys) do
    x = x + self:drawKey(key[1], x) + 4
    self.font.draw(key[2], x, FOOT, INK.word)
    x = x + self.font.measure(key[2], INK.word) + 12
  end
end

return PadPieces
