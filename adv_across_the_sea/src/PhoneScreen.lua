-- Draws the PHONE of the POKéPAD: on the left the tabs of a region and the
-- list of the open one, and on the right the card of what is under the
-- cursor, somebody or a road.
local folder = (...):gsub("[^.]+$", "")
local PadFrame = require(folder .. "PadFrame")
local PadPainter = require(folder .. "PadPainter")
local PassPainter = require(folder .. "PassPainter")
local PhonePainter = require(folder .. "PhonePainter")
local PhoneTabs = require(folder .. "PhoneTabs")

local PhoneScreen = {}
PhoneScreen.__index = PhoneScreen

local S, C, ink = PadPainter.SCREEN, PadPainter.COLORS, PadPainter.ink
local ROW, CARD, WINDOW = PhonePainter.ROW, PhonePainter.CARD, PhonePainter.WINDOW
local STRIP, TAB, ROAD = PhonePainter.STRIP, PhonePainter.TAB, PhonePainter.ROAD
local FOOT = S.y + S.height - S.bottom + 2
local RED = "be2c2c"
local CLOSED = 0.62 -- how much of a closed tab's drawing is seen
local ICON, WORD = 2, 20 -- where the drawing and the word are in a tab

-- How many fit, in a tab and on an open road, whose name takes a row.
PhoneScreen.ROWS = { tab = 5, road = 4 }

local INK = {
  title = ink("f8dc82", "3c2c14"), region = ink("ffffff", "283460"), row = ink("383c54", "ece2c4"),
  name = ink(RED, "e4d4ac"), place = ink("383c54", nil, true), ready = ink("206c3c", nil, true),
  ask = ink("a86410", nil, true), news = ink(RED, nil, true), key = ink(RED, nil, true),
  word = ink("5c5c6c", nil, true), count = ink("8c8064", nil, true), tab = ink(RED, nil, true),
  road = ink("ffffff", nil, true),
}
local TITLES = { people = "PEOPLE", battle = "BATTLE", roads = "ROADS" }
-- What the card says in a tab with nobody.
local NOBODY = {
  people = { name = "NOBODY", note = "No numbers yet" },
  battle = { name = "NOBODY", note = "No battles for now" },
  roads = { name = "NOBODY", note = "Beat TRAINERS first" },
}

function PhoneScreen.new(font)
  return setmetatable({ font = font, frame = PadFrame.new(font) }, PhoneScreen)
end

local function box(hex, x, y, width, height)
  love.graphics.setColor(PassPainter.color(hex))
  love.graphics.rectangle("fill", x, y, width, height)
  love.graphics.setColor(1, 1, 1, 1)
end

-- A column at a time: a polygon this small loses pixels.
local function arrow(hex, x, y, way)
  for column = 0, 3 do
    local cut = way == "right" and column or 3 - column
    box(hex, x + column, y + cut, 1, 7 - cut * 2)
  end
end

function PhoneScreen:drawTop(view)
  local font = self.font
  font.draw("PHONE", S.x + 6, S.y + 1, INK.title)
  local right = S.x + S.width - 7
  if view.regions > 1 then
    arrow(C.bright, right - 4, S.y + 5, "right")
    right = right - 9
  end
  local x = right - font.measure(view.region)
  font.draw(view.region, x, S.y + 1, INK.region)
  if view.regions > 1 then arrow(C.bright, x - 9, S.y + 5, "left") end
end

function PhoneScreen:drawTabs(open)
  local art, x = self.art, TAB.x
  love.graphics.draw(art.strip, STRIP.x, STRIP.y)
  for _, id in ipairs(PhoneTabs.ORDER) do
    if id == open then
      love.graphics.draw(art.tab, x, TAB.y)
      love.graphics.draw(art.icons[id], x + ICON, TAB.y + 1)
      self.font.draw(TITLES[id], x + WORD, TAB.y + 2, INK.tab)
      x = x + TAB.width + 1
    else
      love.graphics.setColor(1, 1, 1, CLOSED)
      love.graphics.draw(art.icons[id], x + ICON, TAB.y)
      love.graphics.setColor(1, 1, 1, 1)
      x = x + TAB.closed
    end
  end
end

function PhoneScreen:drawRoad(name)
  love.graphics.draw(self.art.road, ROAD.x, ROAD.y)
  arrow(C.bright, ROAD.x + 5, ROAD.y + 4, "left")
  self.font.draw(name, ROAD.x + 13, ROAD.y, INK.road)
end

-- Somebody, or a road with how many are on it, when its name leaves room.
function PhoneScreen:drawRow(y, item, isChosen)
  if isChosen then
    love.graphics.draw(self.art.held, ROW.x, y)
    arrow(RED, ROW.x + 4, y + 5, "right")
  end
  local x, right, look = ROW.x + 11, ROW.x + ROW.width - 5, item.contacts and INK.place or INK.row
  local name = self.font.measure(item.name, look)
  if item.contacts then
    local count = tostring(#item.contacts)
    local width = self.font.measure(count, INK.count)
    if x + name + width + (item.mark and 14 or 4) <= right then
      self.font.draw(count, right - width, y + 1, INK.count)
      right = right - width - 4
    end
  end
  if item.mark then
    right = right - 7
    love.graphics.draw(self.art.marks[item.mark], right, y + 5)
    right = right - 3
  end
  self.font.draw(self.frame:fitted(item.name, right - x, look), x, y + 1, look)
end

-- A bar beside the list, when it does not fit.
local function drawBar(top, count, y, rows)
  if count <= rows then return end
  local x, height = ROW.x + ROW.width, rows * ROW.height - 2
  box("d6c69a", x, y + 1, 2, height)
  local size = math.max(8, math.floor(height * rows / count))
  box(C.bronze, x, y + 1 + math.floor((height - size) * top / (count - rows)), 2, size)
end

function PhoneScreen:drawList(view)
  local y, rows = ROW.y, PhoneScreen.ROWS.tab
  if view.road then
    self:drawRoad(view.road)
    y, rows = ROAD.y + ROW.height, PhoneScreen.ROWS.road
  end
  for line = 1, rows do
    local item = view.items[view.top + line]
    if item then self:drawRow(y + (line - 1) * ROW.height, item, view.top + line == view.chosen) end
  end
  drawBar(view.top, #view.items, y, rows)
end

function PhoneScreen:middle(text, y, look)
  self.frame:middle(text, CARD.x, y, CARD.width, look)
end

-- A long place alone, when it does not fit with what they want: the mark says
-- that, too.
function PhoneScreen:noteOf(item, look)
  local fits = self.font.measure(item.note, look) <= CARD.width - 4
  return fits and item.note or item.place or item.note
end

-- `picture`: { image, whole }, whole when it fills the window.
function PhoneScreen:drawCard(item, picture)
  love.graphics.draw(self.art.card, CARD.x, CARD.y)
  if not picture.whole then love.graphics.draw(self.art.sky, WINDOW.x, WINDOW.y) end
  if picture.image then
    local width, height = picture.image:getDimensions()
    local quad = love.graphics.newQuad(0, 0, width, WINDOW.height, width, height)
    love.graphics.draw(picture.image, quad, WINDOW.x + math.floor((WINDOW.width - width) / 2), WINDOW.y)
  end
  self:middle(item.name, WINDOW.y + WINDOW.height, INK.name)
  local look = INK[item.mark or "place"]
  self:middle(self:noteOf(item, look), WINDOW.y + WINDOW.height + 15, look)
end

function PhoneScreen:drawFoot(view, item)
  local x, keys = S.x + 6, { { "B", "Back" } }
  if view.regions > 1 then table.insert(keys, 1, { "L R", "Region" }) end
  if item then table.insert(keys, 1, { "A", item.contacts and "Open" or "Call" }) end
  for _, key in ipairs(keys) do
    self.font.draw(key[1], x, FOOT, INK.key)
    x = x + self.font.measure(key[1], INK.key) + 4
    self.font.draw(key[2], x, FOOT, INK.word)
    x = x + self.font.measure(key[2], INK.word) + 10
  end
  if not item then return end
  local count = ("%d/%d"):format(view.chosen, #view.items)
  self.font.draw(count, S.x + S.width - 7 - self.font.measure(count, INK.word), FOOT, INK.word)
end

-- `view`: src/PhoneBook.lua's, with picture, of src/PhonePictures.lua: that of
-- what is under the cursor.
function PhoneScreen:draw(view)
  self.art = self.art or PhonePainter.all()
  local item = view.items[view.chosen]
  love.graphics.push("all")
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(self.art.cover, 0, 0)
  self:drawTop(view)
  self:drawTabs(view.tab)
  self:drawList(view)
  self:drawCard(item or NOBODY[view.tab], view.picture)
  self:drawFoot(view, item)
  love.graphics.pop()
end

return PhoneScreen
