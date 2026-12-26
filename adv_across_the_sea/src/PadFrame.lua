-- What every screen of the POKéPAD has: the cover coming up over the darkened
-- map, the bar with the name of the page and the time, and the line of words
-- at the bottom with its question.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PassPainter = require(folder .. "PassPainter")

local PadFrame = {}
PadFrame.__index = PadFrame

local WIDTH, HEIGHT = 240, 160
local S, ink = PadPainter.SCREEN, PadPainter.ink
local DIM, OPENING, RISE = 0.5, 0.12, 28 -- how dark the map is; seconds and pixels it takes to come up
local RED = "be2c2c"

PadFrame.DAYS = { "SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT" }
PadFrame.FOOT = S.y + S.height - S.bottom + 1
PadFrame.LINE = 15 -- from one line of words to the next

PadFrame.INK = {
  title = ink("f8dc82", "3c2c14"), time = ink("ffffff", "283460"), word = ink("383c54", "ece2c4"),
  picked = ink(RED, "ece2c4"), held = ink(RED), name = ink("383c54", nil, true), chosen = ink(RED, nil, true),
}
local INK = PadFrame.INK

-- `facts()`: { region, weekday (1 is Sunday), hour, minute }; `darken(share)`
-- takes the light from the map around the screen.
function PadFrame.new(font, facts, darken)
  return setmetatable({ font = font, facts = facts, darken = darken, age = 0, covers = {} }, PadFrame)
end

-- `isOver`: another page was there, and the cover is not coming up.
function PadFrame:open(isOver) self.age = isOver and OPENING or 0 end

function PadFrame:tick(dt) self.age = self.age + dt end

-- The sky of an hour.
function PadFrame.sky(hour)
  if hour >= 6 and hour < 18 then return "sun" end
  return hour >= 18 and hour < 20 and "dusk" or "moon"
end

function PadFrame.clock(facts)
  return ("%s %d:%02d"):format(PadFrame.DAYS[facts.weekday], facts.hour, facts.minute)
end

-- Draws with `paint` on the cover.  `lines`: how many of words it has room
-- for at the bottom, one unless told.
function PadFrame:draw(paint, lines)
  local bottom = S.bottom + ((lines or 1) - 1) * (PadFrame.LINE + 2)
  self.covers[bottom] = self.covers[bottom] or PadPainter.cover(bottom)
  local left = 1 - math.min(1, self.age / OPENING)
  self.darken(DIM * (1 - left))
  love.graphics.push("all")
  love.graphics.setColor(0, 0, 0, DIM * (1 - left))
  love.graphics.rectangle("fill", 0, 0, WIDTH, HEIGHT)
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.translate(0, math.floor(RISE * left * left))
  love.graphics.draw(self.covers[bottom], 0, 0)
  paint()
  love.graphics.pop()
end

-- The bar on top: the region, unless the page has a name of its own.
function PadFrame:drawTop(title)
  self.skies = self.skies or PadPainter.skies()
  local font, facts = self.font, self.facts()
  font.draw(title or facts.region, S.x + 6, S.y + 1, INK.title)
  local time = PadFrame.clock(facts)
  local x = S.x + S.width - 6 - font.measure(time)
  font.draw(time, x, S.y + 1, INK.time)
  love.graphics.draw(self.skies[PadFrame.sky(facts.hour)], x - 17, S.y + 3)
end

-- A small arrow to the right, a column at a time: a polygon this small loses
-- pixels.
function PadFrame.arrow(x, y)
  love.graphics.setColor(PassPainter.color(RED))
  for column = 0, 3 do love.graphics.rectangle("fill", x + column, y + 1 + column, 1, 7 - column * 2) end
  love.graphics.setColor(1, 1, 1, 1)
end

-- The answers to a question, from the right edge; `cursor` is the picked one.
function PadFrame:drawAnswers(answers, cursor, y)
  local x = S.x + S.width - 6
  for index = #answers, 1, -1 do
    x = x - self.font.measure(answers[index])
    self.font.draw(answers[index], x, y, index == cursor and INK.picked or INK.word)
    if index == cursor then PadFrame.arrow(x - 7, y + 3) end
    x = x - 14
  end
end

-- `question`: text, revealed (how many letters are there), typing, answers
-- and cursor.
function PadFrame:drawQuestion(question)
  self.font.draw(question.text, S.x + 6, PadFrame.FOOT, { colors = INK.word.colors, limitChars = question.revealed })
  if not question.typing then self:drawAnswers(question.answers, question.cursor, PadFrame.FOOT) end
end

function PadFrame:drawWords(text)
  self.font.draw(text, S.x + 6, PadFrame.FOOT, INK.word)
end

-- Words in the middle of a space.
function PadFrame:middle(text, x, y, width, look)
  self.font.draw(text, math.floor(x + (width - self.font.measure(text, look)) / 2), y, look)
end

-- No more letters of `text` than fit in `width`.
function PadFrame:fitted(text, width, look)
  local font, count = self.font, self.font.countChars(text)
  while count > 1 and font.measure(text, look) > width do
    count = count - 1
    text = font.truncate(text, count)
  end
  return text
end

return PadFrame
