-- One boarding pass of the first screen: a game the player has to bring, and
-- how far it is: missing, being read, on board, or not the right one.
local Words = require("src.own.BoardingWords")

local BoardingPass = {}

BoardingPass.WIDTH, BoardingPass.HEIGHT = 108, 46

local function rgb(hex)
  return { tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255 }
end

local DARK, CREAM, INK, SHADE = rgb("2a1650"), rgb("faecc8"), rgb("4a2c5c"), rgb("1d1b4b")
local GOLD, GREEN, RED, GREY = rgb("e8a838"), rgb("3c966e"), rgb("c4464e"), rgb("968496")
local STUB = 30 -- how wide the part to the right of the cut is

local function box(colour, x, y, width, height)
  love.graphics.setColor(colour)
  love.graphics.rectangle("fill", x, y, width, height)
end

local function paper(x, y)
  local width, height = BoardingPass.WIDTH, BoardingPass.HEIGHT
  box(SHADE, x + 2, y + 2, width, height)
  box(DARK, x, y, width, height)
  box(CREAM, x + 1, y + 1, width - 2, height - 2)
  box(INK, x + 1, y + 1, width - 2, 11)
  local cut = x + width - STUB
  for row = y + 14, y + height - 4, 3 do box(GREY, cut, row, 1, 1) end
  box(DARK, cut - 1, y + height - 2, 3, 2)
end

-- Each state's mark on the stub, around its middle.
local MARKS = {}

function MARKS.missing(fonts, x, y)
  box(GREY, x - 9, y - 9, 19, 19)
  box(CREAM, x - 8, y - 8, 17, 17)
  Words.write(fonts.small, "?", x + 1, y - 5, GREY, true)
end

function MARKS.ready(_, x, y)
  love.graphics.setColor(GREEN)
  love.graphics.setLineWidth(2)
  love.graphics.setLineStyle("rough")
  love.graphics.circle("line", x + 0.5, y + 0.5, 10)
  love.graphics.line(x - 5, y, x - 1, y + 4, x + 6, y - 4)
end

function MARKS.working(fonts, x, y, pass)
  Words.write(fonts.small, ("%d%%"):format(pass.fraction * 100), x + 1, y - 5, INK, true)
end

function MARKS.wrong(_, x, y)
  love.graphics.setColor(RED)
  love.graphics.setLineWidth(2)
  love.graphics.setLineStyle("rough")
  love.graphics.line(x - 7, y - 7, x + 7, y + 7)
  love.graphics.line(x + 7, y - 7, x - 7, y + 7)
end

local NOTES = {
  missing = { "missing", GREY }, ready = { "on board", GREEN }, wrong = { "not this one", RED },
}

local function bar(x, y, width, fraction)
  box(INK, x, y, width, 5)
  box(CREAM, x + 1, y + 1, width - 2, 3)
  box(GOLD, x + 1, y + 1, math.floor((width - 2) * fraction), 3)
end

-- pass = { name, state, fraction }, its top left corner at x, y.
function BoardingPass.draw(fonts, pass, x, y)
  paper(x, y)
  Words.write(fonts.small, "BOARDING PASS", x + 5, y + 2, CREAM)
  Words.write(fonts.small, "POKéMON", x + 5, y + 13, INK)
  local room = BoardingPass.WIDTH - STUB - 8
  local font = fonts.big:getWidth(pass.name) <= room and fonts.big or fonts.serif
  Words.write(font, pass.name, x + 5, y + 22, DARK)
  local note = NOTES[pass.state]
  if note then
    Words.write(fonts.small, note[1], x + 5, y + 35, note[2])
  else
    bar(x + 5, y + 37, BoardingPass.WIDTH - STUB - 10, pass.fraction)
  end
  MARKS[pass.state](fonts, x + BoardingPass.WIDTH - STUB / 2, y + 28, pass)
  love.graphics.setColor(1, 1, 1)
end

return BoardingPass
