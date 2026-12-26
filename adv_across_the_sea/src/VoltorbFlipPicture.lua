-- How VOLTORB FLIP looks (src/VoltorbFlipScreen.lua), after HeartGold's: a
-- green table, red cards, and a colour for each line.  All of it is drawn
-- here, but for the letters.
local folder = (...):gsub("[^.]+$", "")
local Pixels = require(folder .. "Pixels")
local PadPainter = require(folder .. "PadPainter")
local VoltorbFlip = require(folder .. "VoltorbFlip")

local VoltorbFlipPicture = {}
VoltorbFlipPicture.__index = VoltorbFlipPicture

local WIDTH, HEIGHT, CARD, PITCH = 240, 160, 22, 26
local LEFT, TOP, SIDE = 4, 4, VoltorbFlip.SIDE
local PANEL = { x = 164, y = 4, width = 72 }
local INK, WHITE = { 40, 40, 56 }, { 255, 255, 255 }
local TABLE = { { 58, 173, 115 }, { 49, 156, 99 }, { 33, 115, 74 } }
-- The lines, from the first: light, plain and dark.
local LINES = {
  { { 255, 156, 132 }, { 231, 99, 82 }, { 173, 58, 49 } }, { { 123, 214, 99 }, { 66, 173, 66 }, { 33, 115, 41 } },
  { { 255, 214, 99 }, { 239, 165, 49 }, { 173, 107, 24 } }, { { 123, 189, 255 }, { 57, 140, 239 }, { 33, 82, 173 } },
  { { 231, 156, 255 }, { 189, 99, 231 }, { 123, 49, 165 } },
}
local BACK = { { 239, 132, 115 }, { 206, 74, 66 }, { 165, 41, 49 }, { 115, 24, 41 } }
local FRONT = { { 255, 251, 239 }, { 247, 231, 206 }, { 214, 189, 156 }, { 156, 123, 99 } }
local BALL = { red = { 239, 74, 66 }, dark = { 181, 41, 49 }, light = { 255, 148, 132 }, white = { 247, 247, 247 },
  gray = { 198, 198, 214 } }
local BLAST = { { 231, 66, 57 }, { 255, 165, 49 }, { 255, 239, 132 }, { 255, 255, 255 } }

local SMALL = { -- 5 by 7
  [0] = ".###.##.####.####.####.####.##.###.", [1] = "..##..###...##...##...##...##..####",
  [2] = ".###.##.##...##..##..##..##...#####", [3] = "####....##...##.###....##...#####..",
  [4] = "...##..###.#.##.#.#######...##...##", [5] = "######....####....##...####.##.###.",
  [6] = ".###.##...####.##.####.####.##.###.", [7] = "#####...##...##..##..##...##...##..",
  [8] = ".###.##.####.##.###.##.####.##.###.", [9] = ".###.##.####.##.####...##..##.###..",
}
local BIG = { -- 8 by 11
  [1] = { "...##...", "..###...", ".####...", "...##...", "...##...", "...##...", "...##...", "...##...",
    "...##...", ".######.", ".######." },
  [2] = { ".#####..", "#######.", "##...##.", ".....##.", "....###.", "...###..", "..###...", ".###....",
    "###.....", "#######.", "#######." },
  [3] = { ".#####..", "#######.", "##...##.", ".....##.", "..####..", "..####..", ".....##.", "##...##.",
    "##...##.", "#######.", ".#####.." },
}
local NOTES = { [0] = { 3, 3 }, [1] = { 14, 3 }, [2] = { 3, 13 }, [3] = { 14, 13 } } -- where each is written
local TINY = { [1] = { ".#.", "##.", ".#.", ".#.", "###" }, [2] = { "##.", "..#", ".#.", "#..", "###" },
  [3] = { "##.", "..#", ".#.", "..#", "##." } }

local function digit(c, value, x, y, rgb)
  for at = 0, 34 do
    if SMALL[value]:sub(at + 1, at + 1) == "#" then c:dot(rgb, x + at % 5, y + math.floor(at / 5)) end
  end
end

-- Its rows of # and dots, with a line of another colour around it.
local function outlined(c, rows, x, y, rgb, around)
  for pass, by in ipairs({ 1, 0 }) do
    for line, row in ipairs(rows) do
      for column = 1, #row do
        if row:sub(column, column) == "#" then
          c:box(pass == 1 and around or rgb, x + column - 1 - by, y + line - 1 - by, 1 + by * 2, 1 + by * 2)
        end
      end
    end
  end
end

-- A VOLTORB `size` pixels wide, without its eyes.
local function voltorb(c, x, y, size)
  local half = size / 2
  for line = 0, size - 1 do
    for column = 0, size - 1 do
      local across, down = column + 0.5 - half, line + 0.5 - half
      local far = math.sqrt(across * across + down * down)
      if far <= half then
        local isUp, isShade = down < size * 0.12, across + down > half * 0.7
        local tone = isUp and (isShade and BALL.dark or across + down < -half * 0.8 and BALL.light or BALL.red)
          or (isShade and BALL.gray or BALL.white)
        c:dot(far > half - 1 and INK or tone, x + column, y + line)
      end
    end
  end
end

-- What makes it a VOLTORB and not a POKé BALL, on one 16 pixels wide: `#` ink,
-- `o` white.
local GLARE = { "..#..........#..", "..##........##..", "..o##......##o..", "..oo##....##oo..", "..ooo#....#ooo..",
  "...ooo....ooo..." }

local function glaring(c, x, y)
  voltorb(c, x, y, 16)
  for line, row in ipairs(GLARE) do
    for column = 1, #row do
      local dot = row:sub(column, column)
      if dot ~= "." then c:dot(dot == "#" and INK or WHITE, x + column - 1, y + line + 2) end
    end
  end
end

local function blank(c, x, tones)
  c:box(INK, x + 1, 0, CARD - 2, CARD)
  c:box(INK, x, 1, CARD, CARD - 2)
  c:box(tones[2], x + 1, 1, CARD - 2, CARD - 2)
  c:box(tones[1], x + 1, 1, CARD - 2, 1)
  c:box(tones[1], x + 1, 1, 1, CARD - 2)
  c:box(tones[3], x + 1, CARD - 2, CARD - 2, 1)
  c:box(tones[3], x + CARD - 2, 1, 1, CARD - 2)
end

-- The back: a POKé BALL in a pattern of diamonds.
local function back(c, x)
  blank(c, x, BACK)
  c:box(BACK[3], x + 3, 3, CARD - 6, CARD - 6)
  for line = 4, CARD - 5 do
    for column = 4, CARD - 5 do
      local isLine = (line + column) % 4 == 0 or (line - column) % 4 == 0
      c:dot(isLine and BACK[2] or BACK[3], x + column, line)
    end
  end
  for line = 0, 9 do
    for column = 0, 9 do
      local far = math.sqrt((column - 4.5) ^ 2 + (line - 4.5) ^ 2)
      local isBand, isButton = line == 4 or line == 5, far < 2
      if far < 5.2 then
        c:dot((far > 4.2 or isBand and not isButton) and BACK[4] or BACK[1], x + 6 + column, 6 + line)
      end
    end
  end
end

-- One row of cards: the back, a VOLTORB, 1, 2 and 3.
local function deck()
  return Pixels.image(CARD * 5, CARD, function(c)
    back(c, 0)
    for value = 0, 3 do blank(c, CARD * (value + 1), FRONT) end
    glaring(c, CARD + 3, 3)
    for value, rows in pairs(BIG) do outlined(c, rows, CARD * (value + 1) + 7, 6, INK, WHITE) end
  end)
end

local function counter(c, tones, x, y, sum, count)
  c:box(INK, x, y, CARD, CARD)
  c:box(tones[2], x + 1, y + 1, CARD - 2, CARD - 2)
  c:box(tones[1], x + 1, y + 1, CARD - 2, 1)
  c:box(tones[3], x + 1, y + CARD - 2, CARD - 2, 1)
  c:box(WHITE, x + 1, y + 10, CARD - 2, 1)
  digit(c, math.floor(sum / 10), x + 8, y + 2, INK)
  digit(c, sum % 10, x + 14, y + 2, INK)
  voltorb(c, x + 2, y + 12, 8)
  digit(c, count, x + 14, y + 12, INK)
end

-- The coloured ways that lead from the cards to what is written of them.
local function ways(c)
  for line, tones in ipairs(LINES) do
    local at = (line - 1) * PITCH + CARD / 2 - 3
    c:box(WHITE, LEFT + 8, TOP + at, PITCH * SIDE, 6)
    c:box(tones[2], LEFT + 8, TOP + at + 1, PITCH * SIDE, 4)
    c:box(WHITE, LEFT + at, TOP + 8, 6, PITCH * SIDE)
    c:box(tones[2], LEFT + at + 1, TOP + 8, 4, PITCH * SIDE)
  end
end

local function cloth(c)
  for y = 0, HEIGHT - 1 do
    for x = 0, WIDTH - 1 do
      c:dot((math.floor(x / 8) + math.floor(y / 8)) % 2 == 0 and TABLE[1] or TABLE[2], x, y)
    end
  end
end

local function tableOf(game)
  return Pixels.image(WIDTH, HEIGHT, function(c)
    cloth(c)
    ways(c)
    for line, tones in ipairs(LINES) do
      counter(c, tones, LEFT + SIDE * PITCH, TOP + (line - 1) * PITCH, game:row(line - 1))
    end
    for line, tones in ipairs(LINES) do
      local sum, count = game:column(line - 1)
      counter(c, tones, LEFT + (line - 1) * PITCH, TOP + SIDE * PITCH, sum, count)
    end
  end)
end

local function notes()
  return Pixels.image(28, 7, function(c)
    voltorb(c, 0, 0, 7)
    for value, rows in pairs(TINY) do outlined(c, rows, value * 7 + 1, 1, { 255, 230, 90 }, INK) end
  end)
end

function VoltorbFlipPicture.new(font)
  local g = love.graphics
  local self = setmetatable({ font = font, deck = deck(), notes = notes(), quads = {}, marks = {} }, VoltorbFlipPicture)
  for face = 0, 4 do self.quads[face] = g.newQuad(face * CARD, 0, CARD, CARD, CARD * 5, CARD) end
  for value = 0, 3 do self.marks[value] = g.newQuad(value * 7, 0, 7, 7, 28, 7) end
  return self
end

-- A new board is on the table.
function VoltorbFlipPicture:deal(game) self.table = tableOf(game) end

-- `turned`: from 0, its back, to 1.
function VoltorbFlipPicture:card(it, x, y, turned)
  local g, wide = love.graphics, math.abs(math.cos(turned * math.pi))
  g.setColor(TABLE[3][1] / 255, TABLE[3][2] / 255, TABLE[3][3] / 255, 0.7)
  g.rectangle("fill", x + 2, y + 2, CARD, CARD)
  g.setColor(1, 1, 1, 1)
  g.draw(self.deck, self.quads[turned > 0.5 and it.value + 1 or 0], x + CARD / 2 * (1 - wide), y, 0, wide, 1)
  if turned > 0 then return self.shade(it, x, y) end
  for value in pairs(it.notes) do
    g.draw(self.notes, self.marks[value], x + NOTES[value][1] - 1, y + NOTES[value][2] - 1)
  end
end

-- Over what nobody had turned when the round ended.
function VoltorbFlipPicture.shade(it, x, y)
  if it.seen then return end
  love.graphics.setColor(TABLE[3][1] / 255, TABLE[3][2] / 255, TABLE[3][3] / 255, 0.4)
  love.graphics.rectangle("fill", x, y, CARD, CARD)
  love.graphics.setColor(1, 1, 1, 1)
end

local function box(rgb, x, y, w, h)
  love.graphics.setColor(rgb[1] / 255, rgb[2] / 255, rgb[3] / 255, 1)
  love.graphics.rectangle("fill", x, y, w, h)
  love.graphics.setColor(1, 1, 1, 1)
end

local function frame(x, y, w, h)
  box(TABLE[3], x + 2, y + 2, w, h)
  box(INK, x, y, w, h)
  box(LINES[4][3], x + 1, y + 1, w - 2, h - 2)
  box(FRONT[1], x + 3, y + 3, w - 6, h - 6)
end

local WORD, NUMBER = PadPainter.ink("5c5c6c", nil, true), PadPainter.ink("be2c2c", "e4d4ac")
local TITLE, KEY = PadPainter.ink("383c54", "ece2c4"), PadPainter.ink("be2c2c", nil, true)

function VoltorbFlipPicture:right(text, y, look)
  self.font.draw(text, PANEL.x + PANEL.width - 7 - self.font.measure(text, look), y, look)
end

-- The level, what the round is worth and what the player has.
function VoltorbFlipPicture:sums(game, purse)
  local x, y, font = PANEL.x, PANEL.y, self.font
  frame(x, y, PANEL.width, 24)
  font.draw("LEVEL", x + 7, y + 5, TITLE)
  self:right(tostring(game.level), y + 5, NUMBER)
  frame(x, y + 26, PANEL.width, 58)
  font.draw("This round", x + 7, y + 29, WORD)
  self:right(tostring(game.coins), y + 40, NUMBER)
  font.draw("Your COINS", x + 7, y + 54, WORD)
  self:right(tostring(purse), y + 65, TITLE)
end

function VoltorbFlipPicture:keys(keys, y)
  for line, key in ipairs(keys) do
    self.font.draw(key[1], PANEL.x + 7, y + (line - 1) * 18, KEY)
    self:right(key[2], y + (line - 1) * 18, WORD)
  end
end

-- The four things one may write on a card.
function VoltorbFlipPicture:memo(chosen)
  local x, y, font = PANEL.x, PANEL.y + 86, self.font
  frame(x, y, PANEL.width, 66)
  font.draw("Memo", x + 7, y + 2, WORD)
  self:right("L  R", y + 2, KEY)
  for value = 0, 3 do
    local left, top = x + 10 + value % 2 * 28, y + 14 + math.floor(value / 2) * 25
    if value == chosen then box(BALL.red, left - 1, top - 1, CARD + 2, CARD + 2) end
    love.graphics.draw(self.deck, self.quads[value + 1], left, top)
  end
end

-- What the buttons do; `says`, one or two lines above them.
function VoltorbFlipPicture:foot(keys, says)
  local x, y = PANEL.x, PANEL.y + 86
  frame(x, y, PANEL.width, 66)
  for line, text in ipairs(says or {}) do self.font.draw(text, x + 7, y + 3 + (line - 1) * 12, TITLE) end
  self:keys(keys, says and y + 30 or y + 6)
end

-- What a VOLTORB does when it is turned: `age` goes from 0 to 1.
function VoltorbFlipPicture.blast(x, y, age)
  local g, middleX, middleY = love.graphics, LEFT + x * PITCH + CARD / 2, TOP + y * PITCH + CARD / 2
  for ring, rgb in ipairs(BLAST) do
    local far = math.floor((age * 1.3 - (ring - 1) * 0.12) * 60)
    if far > 0 then
      g.setColor(rgb[1] / 255, rgb[2] / 255, rgb[3] / 255, math.max(0, 1 - age))
      g.circle("fill", middleX, middleY, far)
    end
  end
  g.setColor(1, 1, 1, 1)
end

-- Around the card of the hand.
function VoltorbFlipPicture.hand(x, y, ticks)
  local far = ticks % 40 < 20 and 1 or 0
  for tone, by in ipairs({ INK, { 255, 230, 90 } }) do
    local out = far + 3 - tone
    for side = 0, 1 do
      for up = 0, 1 do
        local left, top = x + side * (CARD - 2) + (side * 2 - 1) * out, y + up * (CARD - 2) + (up * 2 - 1) * out
        box(by, left - side * 5, top, 7, 2)
        box(by, left, top - up * 5, 2, 7)
      end
    end
  end
end

-- `turning`: the card { x, y, share } that is on its way, or nil; `isOver`
-- shows them all.
function VoltorbFlipPicture:board(game, turning, isOver)
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(self.table, 0, 0)
  for y = 0, SIDE - 1 do
    for x = 0, SIDE - 1 do
      local here = game:cardAt(x, y)
      local turned = (here.seen or isOver) and 1 or 0
      if turning and turning.x == x and turning.y == y then turned = turning.share end
      self:card(here, LEFT + x * PITCH, TOP + y * PITCH, turned)
    end
  end
end

function VoltorbFlipPicture.handAt(x, y, ticks)
  VoltorbFlipPicture.hand(LEFT + x * PITCH, TOP + y * PITCH, ticks)
end

return VoltorbFlipPicture
