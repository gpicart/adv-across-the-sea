-- The summary's MOVES (src/SummaryMoves.lua).  At first the four of them at
-- once; with the cursor on one, or while one is being learned, a list with
-- the words of the one under it.
local folder = (...):gsub("[^.]+$", "")
local MoveCategory = require(folder .. "MoveCategory")
local PadPainter = require(folder .. "PadPainter")
local PadTypes = require(folder .. "PadTypes")
local SummaryMoves = require(folder .. "SummaryMoves")

local SummaryMovesPage = {}
SummaryMovesPage.__index = SummaryMovesPage

local ink = PadPainter.ink
local BOX = { x = 90, width = 133 }
local INSIDE = { left = 93, right = 220, name = 128 }
local CARDS = { y = 34, height = 23, pitch = 24 }
-- By how many rows there are.
local ROWS = { [4] = { y = 33, height = 15, pitch = 14 }, [5] = { y = 32, height = 14, pitch = 12 } }
local WORDS = { bottom = 129, pitch = 9, tight = 8 }
local HEART = 7
local INK = {
  name = ink("383c54", nil, true), held = ink("be2c2c", nil, true), label = ink("8c8268", nil, true),
  number = ink("383c54", nil, true), points = ink("6c6858", nil, true), few = ink("b87414", nil, true),
  none = ink("c83c34", nil, true), empty = ink("c4b488", nil, true),
}
local SHAPE = { ".oo.oo.", "ohooooo", "ooooooo", ".ooooo.", "..ooo..", "...o..." }

local function heart(body, light)
  return PadPainter.picture({ colors = { o = body, h = light }, rows = SHAPE })
end

-- `categories`: src/MoveCategory.lua.
function SummaryMovesPage.new(engine, frame, pieces, categories)
  return setmetatable({ engine = engine, frame = frame, pieces = pieces, categories = categories },
    SummaryMovesPage)
end

function SummaryMovesPage:right(text, x, y, look)
  self.frame.font.draw(text, x - self.frame.font.measure(text, look), y, look)
end

-- A word and its number; it answers with where the next one goes.
function SummaryMovesPage:pair(label, number, x, y)
  local font = self.frame.font
  font.draw(label, x, y, INK.label)
  x = x + font.measure(label, INK.label) + 4
  font.draw(number, x, y, INK.number)
  return x + font.measure(number, INK.number)
end

function SummaryMovesPage:hearts(kind, count, x, y)
  self.art = self.art or { appeal = heart("e0483c", "ffc0b0"), jam = heart("383c54", "98a0c0") }
  for index = 0, count - 1 do love.graphics.draw(self.art[kind], x + index * (HEART + 1), y + 3) end
end

function SummaryMovesPage:drawBadge(move, y)
  if move.type then return PadTypes.drawBadge(self.engine, self.frame, move.type, INSIDE.left, y) end
  if move.badge then PadTypes.draw(self.engine, move.badge, INSIDE.left, y) end
end

-- The name and the PP of a move, on a line.
function SummaryMovesPage:drawName(move, y, look)
  local points = ("%d/%d"):format(move.points, move.most)
  local room = INSIDE.right - self.frame.font.measure(points, INK.points) - INSIDE.name - 4
  self.frame.font.draw(self.frame:fitted(move.name, room, look), INSIDE.name, y, look)
  self:right(points, INSIDE.right, y, INK[SummaryMoves.worry(move) or "points"])
end

function SummaryMovesPage:drawEmpty(y)
  self.frame:middle("---", BOX.x, y, BOX.width, INK.empty)
end

function SummaryMovesPage:drawCard(move, y)
  self.pieces:drawCard(BOX.x, y, BOX.width, CARDS.height)
  if not move then return self:drawEmpty(y + 5) end
  self:drawName(move, y, INK.name)
  self:drawBadge(move, move.category and y or y + 4)
  local line = y + 10
  if move.appeal then
    self:hearts("appeal", move.appeal, INSIDE.name, line)
    return self:hearts("jam", move.jam, INSIDE.right - move.jam * (HEART + 1), line)
  end
  if move.category then
    self.categories:draw(move.category, INSIDE.left + (PadTypes.WIDTH - MoveCategory.WIDTH) / 2, line + 3)
  end
  self:pair("POW", move.power, INSIDE.name, line)
  self:pair("ACC", move.accuracy, INSIDE.name + 50, line)
end

function SummaryMovesPage:drawAll(moves)
  for place = 1, 4 do self:drawCard(moves[place], CARDS.y + (place - 1) * CARDS.pitch) end
end

-- `view`: moves, chosen, moving (the place of the one that is moved), rows
-- (how many), notice (in place of the words), isShort (nothing is said where
-- there is no move).
function SummaryMovesPage:drawRow(view, place)
  local rows = ROWS[view.rows]
  local y = rows.y + (place - 1) * rows.pitch
  local move, isChosen = view.moves[place], place == view.chosen
  if place == view.moving then
    love.graphics.draw(self.pieces:box(BOX.width, rows.height, "d8e4f0", "6c88b8"), BOX.x, y)
  elseif isChosen then
    self.pieces:drawHeld(BOX.x, y, BOX.width, rows.height)
  end
  if move then
    self:drawBadge(move, y - 1)
    return self:drawName(move, y, isChosen and INK.held or INK.name)
  end
  if view.isShort then return end
  if place < SummaryMoves.NEW then return self:drawEmpty(y) end
  self.frame:middle("Forget none of them", BOX.x, y, BOX.width, isChosen and INK.held or INK.name)
end

function SummaryMovesPage:drawNumbers(move, y)
  if move.appeal then
    local font, jam = self.frame.font, INSIDE.right - math.max(1, move.jam) * (HEART + 1)
    font.draw("APPEAL", INSIDE.left, y, INK.label)
    self:hearts("appeal", move.appeal, INSIDE.left + font.measure("APPEAL", INK.label) + 3, y)
    self:right("JAM", jam - 3, y, INK.label)
    if move.jam == 0 then return self:right("0", INSIDE.right, y, INK.number) end
    return self:hearts("jam", move.jam, jam, y)
  end
  local x = INSIDE.left
  if move.category then
    self.categories:draw(move.category, x, y + 2)
    x = x + MoveCategory.WIDTH + 4
  end
  self:pair("POWER", move.power, x, y)
  local width = self.frame.font.measure("ACC." .. move.accuracy, INK.label) + 4
  self:pair("ACC.", move.accuracy, INSIDE.right - width, y)
end

-- Three lines are closer to each other than two.
function SummaryMovesPage:drawWords(text, y)
  local lines = {}
  for line in (self.frame.font.wrap(text, INSIDE.right - INSIDE.left, INK.points) .. "\n"):gmatch("(.-)\n") do
    lines[#lines + 1] = line
  end
  local pitch = #lines > 2 and WORDS.tight or WORDS.pitch
  for place, line in ipairs(lines) do
    self.frame.font.draw(line, INSIDE.left, y + place * pitch, INK.points)
  end
end

function SummaryMovesPage:drawOne(view)
  local rows, move = ROWS[view.rows], view.moves[view.chosen]
  -- The one under the cursor last, on top of its neighbours.
  for place = 1, view.rows do
    if place ~= view.chosen then self:drawRow(view, place) end
  end
  if move or not view.isShort then self:drawRow(view, view.chosen) end
  local top = rows.y + (view.rows - 1) * rows.pitch + rows.height
  self.pieces:drawCard(BOX.x, top, BOX.width, WORDS.bottom - top)
  if view.notice then return self:drawWords(view.notice, top - 3) end
  if not move then return end
  self:drawNumbers(move, top - 1)
  self:drawWords(move.words, top - 1)
end

return SummaryMovesPage
