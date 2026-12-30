-- Draws the HONEY that a tree takes, on the POKéPAD: a jar of each with its
-- price on the left and, on the right, who comes for the one under the cursor.
local folder = (...):gsub("[^.]+$", "")
local PadFrame = require(folder .. "PadFrame")
local PadPainter = require(folder .. "PadPainter")
local PadPieces = require(folder .. "PadPieces")
local PenBox = require(folder .. "PenBox")

local HoneyScreen = {}
HoneyScreen.__index = HoneyScreen

local S, ink = PadPainter.SCREEN, PadPainter.ink
local RIGHT = S.x + S.width - 6
local ROW = { x = 17, y = 33, width = 130, height = 20, pitch = 19, jar = 13, name = 30, price = 125, text = 3 }
local GRID = { x = 156, y = 31, pitch = 33, across = 2 }
local CARD = { x = 152, y = 33, width = 71, height = 96, text = 78, pitch = 11 }
local INK = { word = ink("383c54", nil, true), chosen = ink("be2c2c", nil, true), note = ink("7c7c84", nil, true),
  dear = ink("b8a888", nil, true), on = ink("a06414", nil, true) }
local JAR = {
  "..kkkkkk..",
  ".kwwwwwwk.",
  ".kbbbbbbk.",
  "..kkkkkk..",
  ".kglhhhlk.",
  "kghhmmmmdk",
  "kghmmmmmdk",
  "kghmmmmmdk",
  "kglmmmmddk",
  "kglmmmdddk",
  ".kldddddk.",
  "..kkkkkk..",
}
local WOOD, EMPTY = { k = "39314a", w = "e7bd84", b = "a56b42", g = "ffffff" }, { "c8c0ac", "b0a898", "dcd4c0" }

function HoneyScreen.new(engine)
  local frame = PadFrame.new(engine.Font, nil, function(share) engine.Renderer.battleDim = share end)
  local pieces = PadPieces.new(frame.font)
  return setmetatable({ frame = frame, pieces = pieces, boxes = PenBox.new(engine, pieces), jars = {} }, HoneyScreen)
end

-- Without colour while its group is still to come.
function HoneyScreen:jar(row)
  local m = row.isOpen and row.color or EMPTY
  local key = m[1]
  self.jars[key] = self.jars[key] or PadPainter.picture({ rows = JAR,
    colors = setmetatable({ m = m[1], d = m[2], h = m[3], l = m[3] }, { __index = WOOD }) })
  return self.jars[key]
end

function HoneyScreen:right(text, x, y, look)
  local font = self.frame.font
  font.draw(text, x - font.measure(text, look), y, look)
end

function HoneyScreen:drawRow(row, y, isHeld)
  if isHeld then
    self.pieces:drawHeld(ROW.x, y, ROW.width, ROW.height)
    PadFrame.arrow(ROW.x + 4, y + 5)
  end
  love.graphics.draw(self:jar(row), ROW.x + ROW.jar, y + 4)
  local look = isHeld and INK.chosen or row.isOpen and INK.word or INK.dear
  self.frame.font.draw(row.name, ROW.x + ROW.name, y + ROW.text, look)
  local note = row.isOn and INK.on or (row.isDear or not row.isOpen) and INK.dear or isHeld and INK.chosen or INK.note
  self:right(row.price, ROW.x + ROW.price, y + ROW.text, note)
end

-- Any of the rare ones: its jar, larger, and words.
function HoneyScreen:drawAny(row)
  self.pieces:drawCard(CARD.x, CARD.y, CARD.width, CARD.height)
  local jar = self:jar(row)
  love.graphics.draw(jar, CARD.x + math.floor((CARD.width - jar:getWidth() * 3) / 2), CARD.y + 5, 0, 3, 3)
  for i, line in ipairs({ "Any of the", "rare ones", "may come." }) do
    self.frame:middle(line, CARD.x, CARD.text + (i - 1) * (CARD.pitch + 3), CARD.width, INK.word)
  end
end

function HoneyScreen:drawGroup(row)
  for i, mon in ipairs(row.mons) do
    local column, line = (i - 1) % GRID.across, math.floor((i - 1) / GRID.across)
    self.boxes:draw(mon, row.isOpen, GRID.x + column * GRID.pitch, GRID.y + line * GRID.pitch)
  end
end

-- `view`: { money, rows, cursor, note, keys, said }.  A row: { name, price,
-- color, isOpen, isOn, isDear, mons }.
function HoneyScreen:draw(view)
  self.frame:draw(function()
    self.pieces:drawTitle("HONEY")
    self:right(view.money, RIGHT, S.y + 1, PadFrame.INK.time)
    for i, row in ipairs(view.rows) do self:drawRow(row, ROW.y + (i - 1) * ROW.pitch, i == view.cursor) end
    local row = view.rows[view.cursor]
    if row.mons then self:drawGroup(row) else self:drawAny(row) end
    self.pieces:drawKeys(view.keys)
    self:right(view.note, RIGHT, PadFrame.FOOT + 1, row.isOpen and INK.chosen or INK.note)
    if view.said then self.pieces:drawSaid(view.said, self.frame.age) end
  end)
end

return HoneyScreen
