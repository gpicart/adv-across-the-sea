-- Draws the PHONE of the POKéPAD: the contacts of a region on the left, and
-- on the right the card of the one under the cursor.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PassPainter = require(folder .. "PassPainter")
local PhonePainter = require(folder .. "PhonePainter")

local PhoneScreen = {}
PhoneScreen.__index = PhoneScreen

local S, C = PadPainter.SCREEN, PadPainter.COLORS
local ROW, CARD, WINDOW = PhonePainter.ROW, PhonePainter.CARD, PhonePainter.WINDOW
local FOOT = S.y + S.height - S.bottom + 2
local RED = "be2c2c"

PhoneScreen.ROWS = 6 -- how many fit

local function ink(hex, shadow, small)
  local clear = { 0, 0, 0, 0 }
  return { small = small, colors = { fg = PassPainter.color(hex), bg = clear,
    shadow = shadow and PassPainter.color(shadow) or clear } }
end

local INK = {
  title = ink("f8dc82", "3c2c14"), region = ink("ffffff", "283460"), row = ink("383c54", "ece2c4"),
  name = ink(RED, "e4d4ac"), place = ink("383c54", nil, true), ready = ink("206c3c", nil, true),
  news = ink(RED, nil, true), key = ink(RED, nil, true), word = ink("5c5c6c", nil, true),
}

function PhoneScreen.new(font)
  return setmetatable({ font = font }, PhoneScreen)
end

local function triangle(x, y, way)
  if way == "left" then return love.graphics.polygon("fill", x + 4, y, x + 4, y + 8, x, y + 4) end
  if way == "right" then return love.graphics.polygon("fill", x, y, x, y + 8, x + 4, y + 4) end
  if way == "up" then return love.graphics.polygon("fill", x, y + 4, x + 8, y + 4, x + 4, y) end
  love.graphics.polygon("fill", x, y, x + 8, y, x + 4, y + 4)
end

local function colored(hex, draw, ...)
  love.graphics.setColor(PassPainter.color(hex))
  draw(...)
  love.graphics.setColor(1, 1, 1, 1)
end

function PhoneScreen:drawTop(view)
  local font = self.font
  font.draw("PHONE", S.x + 6, S.y + 1, INK.title)
  local right = S.x + S.width - 7
  if view.regions > 1 then
    colored(C.bright, triangle, right - 4, S.y + 4, "right")
    right = right - 9
  end
  local x = right - font.measure(view.region)
  font.draw(view.region, x, S.y + 1, INK.region)
  if view.regions > 1 then colored(C.bright, triangle, x - 10, S.y + 4, "left") end
end

function PhoneScreen:drawRow(line, contact, isChosen)
  local y = ROW.y + (line - 1) * ROW.height
  if isChosen then
    love.graphics.draw(self.art.held, ROW.x, y)
    colored(RED, triangle, ROW.x + 4, y + 4, "right")
  end
  self.font.draw(contact.name, ROW.x + 11, y + 1, INK.row)
  if contact.mark then love.graphics.draw(self.art.marks[contact.mark], ROW.x + ROW.width - 11, y + 5) end
end

-- A bar beside the list, when it does not fit.
local function drawBar(top, count)
  if count <= PhoneScreen.ROWS then return end
  local x, y, height = ROW.x + ROW.width, ROW.y + 1, PhoneScreen.ROWS * ROW.height - 2
  colored(C.band, love.graphics.rectangle, "fill", x, y, 2, height)
  local size = math.max(8, math.floor(height * PhoneScreen.ROWS / count))
  local at = math.floor((height - size) * top / (count - PhoneScreen.ROWS))
  colored(C.bronze, love.graphics.rectangle, "fill", x, y + at, 2, size)
end

function PhoneScreen:middle(text, y, look)
  local x = CARD.x + (CARD.width - self.font.measure(text, look)) / 2
  self.font.draw(text, math.floor(x), y, look)
end

-- A long place alone, when it does not fit with what they want: the mark says
-- that, too.
function PhoneScreen:noteOf(contact, look)
  local fits = self.font.measure(contact.note, look) <= CARD.width - 4
  return fits and contact.note or contact.place or contact.note
end

-- `picture`: { image, whole }, whole when it fills the window.
function PhoneScreen:drawCard(contact, picture)
  love.graphics.draw(self.art.card, CARD.x, CARD.y)
  if not picture.whole then love.graphics.draw(self.art.sky, WINDOW.x, WINDOW.y) end
  if picture.image then
    local width, height = picture.image:getDimensions()
    local quad = love.graphics.newQuad(0, 0, width, WINDOW.height, width, height)
    love.graphics.draw(picture.image, quad, WINDOW.x + math.floor((WINDOW.width - width) / 2), WINDOW.y)
  end
  self:middle(contact.name, WINDOW.y + WINDOW.height, INK.name)
  local look = INK[contact.mark or "place"]
  self:middle(self:noteOf(contact, look), WINDOW.y + WINDOW.height + 15, look)
end

function PhoneScreen:drawFoot(view)
  local x = S.x + 6
  local keys = { { "A", "Call" }, { "B", "Back" } }
  if view.regions > 1 then table.insert(keys, 2, { "L R", "Region" }) end
  for _, key in ipairs(keys) do
    self.font.draw(key[1], x, FOOT, INK.key)
    x = x + self.font.measure(key[1], INK.key) + 5
    self.font.draw(key[2], x, FOOT, INK.word)
    x = x + self.font.measure(key[2], INK.word) + 14
  end
  local count = ("%d/%d"):format(view.chosen, #view.contacts)
  self.font.draw(count, S.x + S.width - 7 - self.font.measure(count, INK.word), FOOT, INK.word)
end

-- `view`: region (its name), regions (how many there are), contacts, chosen
-- (a number), top (how many are above the first line), picture (the chosen
-- one's, of src/PhonePictures.lua).
function PhoneScreen:draw(view)
  self.art = self.art or PhonePainter.all()
  love.graphics.push("all")
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(self.art.cover, 0, 0)
  self:drawTop(view)
  for line = 1, PhoneScreen.ROWS do
    local contact = view.contacts[view.top + line]
    if contact then self:drawRow(line, contact, view.top + line == view.chosen) end
  end
  drawBar(view.top, #view.contacts)
  self:drawCard(view.contacts[view.chosen], view.picture)
  self:drawFoot(view)
  love.graphics.pop()
end

return PhoneScreen
