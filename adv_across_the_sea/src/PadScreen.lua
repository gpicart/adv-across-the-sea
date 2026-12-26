-- Draws the POKéPAD: the cover (src/PadPainter.lua), the region and the time
-- on top, the tiles of a page and the line of words at the bottom.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PadTiles = require(folder .. "PadTiles")
local PassPainter = require(folder .. "PassPainter")

local PadScreen = {}
PadScreen.__index = PadScreen

local WIDTH, HEIGHT = 240, 160
local S, C = PadPainter.SCREEN, PadPainter.COLORS
local FIRST, PITCH = { x = S.x + 6, y = S.y + 22 }, { x = 42, y = 48 }
local FOOT = S.y + S.height - S.bottom + 1
local NAME_WIDTH = PITCH.x
local DIM, OPENING, RISE = 0.5, 0.12, 28 -- how dark the map is; seconds and pixels it takes to come up
local SHINE = 0.5 -- seconds between one look of the cursor and the other
local DAYS = { "SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT" }

local function ink(hex, shadow, small)
  local clear = { 0, 0, 0, 0 }
  return { small = small, colors = { fg = PassPainter.color(hex), bg = clear,
    shadow = shadow and PassPainter.color(shadow) or clear } }
end

local INK = {
  region = ink("f8dc82", "3c2c14"), time = ink("ffffff", "283460"), hint = ink("383c54", "ece2c4"),
  name = ink("383c54", nil, true), chosen = ink("be2c2c", nil, true),
  answer = ink("383c54", "ece2c4"), picked = ink("be2c2c", "ece2c4"),
}

-- `facts()`: { region, weekday (1 is Sunday), hour, minute }; `darken(share)`
-- takes the light from the map around the screen.
function PadScreen.new(font, facts, darken)
  return setmetatable({ font = font, facts = facts, darken = darken, age = 0 }, PadScreen)
end

function PadScreen:open() self.age = 0 end

function PadScreen:tick(dt) self.age = self.age + dt end

-- The sky of an hour.
function PadScreen.sky(hour)
  if hour >= 6 and hour < 18 then return "sun" end
  return hour >= 18 and hour < 20 and "dusk" or "moon"
end

function PadScreen.clock(facts)
  return ("%s %d:%02d"):format(DAYS[facts.weekday], facts.hour, facts.minute)
end

function PadScreen:drawTop()
  local font, facts, art = self.font, self.facts(), self.art
  font.draw(facts.region, S.x + 6, S.y + 1, INK.region)
  local time = PadScreen.clock(facts)
  local x = S.x + S.width - 6 - font.measure(time)
  font.draw(time, x, S.y + 1, INK.time)
  love.graphics.draw(art.sky[PadScreen.sky(facts.hour)], x - 17, S.y + 3)
end

-- A name no wider than its tile's column.
function PadScreen:fitted(name)
  local font, count = self.font, self.font.countChars(name)
  while count > 1 and font.measure(name, INK.name) > NAME_WIDTH do
    count = count - 1
    name = font.truncate(name, count)
  end
  return name
end

function PadScreen:drawTile(place, held, isChosen)
  local art, font = self.art, self.font
  local x = FIRST.x + (place - 1) % PadTiles.COLUMNS * PITCH.x
  local y = FIRST.y + math.floor((place - 1) / PadTiles.COLUMNS) * PITCH.y
  if not held then return love.graphics.draw(art.pocket, x, y) end
  if isChosen then
    local look, margin = art.rings[math.floor(self.age / SHINE) % 2 + 1], PadPainter.RING.margin
    love.graphics.draw(look, x - margin, y - margin)
  end
  love.graphics.draw(art.tiles[held.tile.icon], x, y)
  local name = self:fitted(held.tile.name)
  local middle = x + PadPainter.TILE.width / 2
  font.draw(name, math.floor(middle - font.measure(name, INK.name) / 2), y + PadPainter.TILE.height + 1,
    isChosen and INK.chosen or INK.name)
end

-- A dot for each page, at the right of the bottom line.
local function drawPips(count, current)
  for number = 1, count do
    local x = S.x + S.width - 6 - (count - number + 1) * 7
    love.graphics.setColor(PassPainter.color(number == current and C.brass or C.rule))
    love.graphics.rectangle("fill", x + 1, FOOT + 5, 3, 5)
    love.graphics.rectangle("fill", x, FOOT + 6, 5, 3)
  end
  love.graphics.setColor(1, 1, 1, 1)
end

-- The question before leaving the game, with its two answers.
function PadScreen:drawQuestion(question)
  local font = self.font
  font.draw(question.text, S.x + 6, FOOT, { colors = INK.hint.colors, limitChars = question.revealed })
  if question.typing then return end
  local x = S.x + S.width - 6
  for index = #question.answers, 1, -1 do
    local answer, isPicked = question.answers[index], index == question.cursor
    x = x - font.measure(answer)
    font.draw(answer, x, FOOT, isPicked and INK.picked or INK.answer)
    if isPicked then
      love.graphics.setColor(PassPainter.color("be2c2c"))
      love.graphics.polygon("fill", x - 7, FOOT + 3, x - 7, FOOT + 11, x - 3, FOOT + 7)
      love.graphics.setColor(1, 1, 1, 1)
    end
    x = x - 14
  end
end

-- `view`: pages (src/PadPages.lua), entry, the one under the cursor, and
-- `question` when there is one.
function PadScreen:draw(view)
  self.art = self.art or PadPainter.all()
  local number, chosen = view.pages:find(view.entry)
  local page = view.pages.pages[number or 1]
  local left = 1 - math.min(1, self.age / OPENING)
  self.darken(DIM * (1 - left))
  love.graphics.push("all")
  love.graphics.setColor(0, 0, 0, DIM * (1 - left))
  love.graphics.rectangle("fill", 0, 0, WIDTH, HEIGHT)
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.translate(0, math.floor(RISE * left * left))
  love.graphics.draw(self.art.cover, 0, 0)
  self:drawTop()
  for place = 1, PadTiles.COLUMNS * PadTiles.LINES do
    if number == nil or number == 1 or page[place] then self:drawTile(place, page[place], place == chosen) end
  end
  if view.question then
    self:drawQuestion(view.question)
  else
    if page[chosen] then self.font.draw(page[chosen].tile.hint, S.x + 6, FOOT, INK.hint) end
    drawPips(#view.pages.pages, number)
  end
  love.graphics.pop()
end

return PadScreen
