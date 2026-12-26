-- Draws the keyboard for names on the POKéPAD's cover: who is being named and
-- the name so far on top, the letters as keys, and at their right what the
-- cursor can also go to: other letters, erasing and being done.
local folder = (...):gsub("[^.]+$", "")
local NamePictures = require(folder .. "NamePictures")
local PadPainter = require(folder .. "PadPainter")
local PassPainter = require(folder .. "PassPainter")

local PadNamesScreen = {}
PadNamesScreen.__index = PadNamesScreen

local C, ink = PadPainter.COLORS, PadPainter.ink
local RED, NAVY = "be2c2c", "383c54"
local CARD = { x = 17, y = 32, width = 206, height = 36 }
local NAME = { x = 59, title = 34, y = 48, line = 63, right = 219, pitch = 10, most = 15, room = 146 }
local KEYS = { x = 17, y = 70, width = 153, pitch = 15, height = 14 }
local SIDE = { x = 174, y = 70, width = 49, pitch = 20, height = 19 }
local TABS = { UPPER = "ABC", LOWER = "abc", OTHERS = "123" }
local BUTTONS = { { fill = "5c84c8", edge = "2c4880" }, { fill = "d8705c", edge = "8c3428" },
  { fill = "48a860", edge = "287040" } }
local BOUNCE = { 0, 1, 2, 1 }
local INK = {
  title = ink(RED, nil, true), letter = ink(NAVY, "e0d4b4"), chosen = ink(RED, "ecd08c"),
  count = ink("8c8268", nil, true), button = ink("ffffff", nil, true),
  ["♂"] = ink("3c78d8"), ["♀"] = ink("dc4858"),
}
local HELP = { { "A", "Write" }, { "B", "Erase" }, { "L R", "Letters" }, { "START", "OK" } }
local SAID = { { "A", "Next" } }

function PadNamesScreen.new(engine, frame, pieces)
  return setmetatable({ frame = frame, pieces = pieces, pictures = NamePictures.new(engine), painted = {} },
    PadNamesScreen)
end

local function letters(text)
  local out = {}
  for letter in text:gmatch("[%z\1-\127\194-\244][\128-\191]*") do out[#out + 1] = letter end
  return out
end

local function fill(hex, x, y, width, height)
  love.graphics.setColor(PassPainter.color(hex))
  love.graphics.rectangle("fill", x, y, width, height)
  love.graphics.setColor(1, 1, 1, 1)
end

-- A key with its side, seen from above.
function PadNamesScreen:key(width, height, face, edge)
  local key = table.concat({ width, height, face, edge }, " ")
  if not self.painted[key] then
    local on = PassPainter.new(width, height)
    PadPainter.round(on, edge, 0, 0, width, height, 3)
    PadPainter.round(on, PadPainter.shaded(face, 0.82), 1, 1, width - 2, height - 2, 2)
    PadPainter.round(on, face, 1, 1, width - 2, height - 4, 2)
    self.painted[key] = on:image()
  end
  return self.painted[key]
end

-- The name so far, a line for each letter it can have.  Of a very long one,
-- its end.
function PadNamesScreen:drawName(view)
  local written = letters(view.name)
  local seen = math.min(view.most, NAME.most)
  local pitch = math.min(NAME.pitch, math.floor(NAME.room / seen))
  local above = math.max(0, math.min(#written + 1, view.most) - seen)
  for place = 1, seen do
    local x, letter = NAME.x + (place - 1) * pitch, written[above + place]
    local isNext = above + place == #written + 1
    if letter then self.frame:middle(letter, x, NAME.y, pitch - 1, INK.letter) end
    local jump = isNext and BOUNCE[math.floor(self.frame.age * 6) % #BOUNCE + 1] or 0
    fill(isNext and RED or C.rule, x, NAME.line + 1 - jump, pitch - 2, isNext and 2 or 1)
  end
  local count, font = ("%d/%d"):format(#written, view.most), self.frame.font
  font.draw(count, NAME.right - font.measure(count, INK.count), NAME.title, INK.count)
end

function PadNamesScreen:drawTop(view)
  self.pieces:drawCard(CARD.x, CARD.y, CARD.width, CARD.height)
  self.pictures:draw(view.state, CARD.x + 1, CARD.y + 1, self.frame.age)
  local title = self.frame:fitted(view.title or view.kind, 128, INK.title)
  self.frame.font.draw(title, NAME.x, NAME.title, INK.title)
  if view.sign then
    self.frame.font.draw(view.sign, NAME.x + self.frame.font.measure(title, INK.title) + 4, NAME.title - 1,
      INK[view.sign])
  end
  self:drawName(view)
end

function PadNamesScreen:drawLetter(letter, x, y, width, look)
  if letter == "" then return end
  if letter ~= " " then return self.frame:middle(letter, x, y - 1, width, look) end
  local left = x + math.floor((width - 7) / 2)
  local hex = look == INK.chosen and RED or "a89c78"
  fill(hex, left, y + 8, 7, 1)
  fill(hex, left, y + 6, 1, 2)
  fill(hex, left + 6, y + 6, 1, 2)
end

-- Where the key of a column is, in a row of `count`: a page of few has wide
-- ones.
local function placeOf(column, count)
  local pitch = math.floor(KEYS.width / count)
  local left = KEYS.x + math.floor((KEYS.width - pitch * count) / 2)
  return left + (column - 1) * pitch, pitch - 1
end

-- Turning goes from left to right, a column at a time.
local function pageAt(view, share)
  return view.pages[view.to and view.turned > share and view.to or view.page]
end

function PadNamesScreen:drawKeys(view)
  for row = 1, 4 do
    local y = KEYS.y + (row - 1) * KEYS.pitch
    for _, page in ipairs({ view.page, view.to }) do
      local count = #view.pages[page].rows[row]
      for column = 1, count do
        if pageAt(view, (column - 0.5) / count) == view.pages[page] then
          local x, width = placeOf(column, count)
          love.graphics.draw(self:key(width, KEYS.height, "fffdf4", C.rule), x, y)
          self:drawLetter(view.pages[page].rows[row][column], x, y, width, INK.letter)
        end
      end
    end
  end
end

-- The one under the cursor, over its neighbours.
function PadNamesScreen:drawChosen(view)
  if view.to or not view.row then return end
  local row = view.pages[view.page].rows[view.row]
  local x, width = placeOf(view.column, #row)
  local y = KEYS.y + (view.row - 1) * KEYS.pitch
  local face = math.floor(self.frame.age * 3) % 2 == 0 and "ffe9a0" or "fff4c8"
  love.graphics.draw(self:key(width + 4, KEYS.height + 4, face, C.bronze), x - 2, y - 2)
  self:drawLetter(row[view.column], x, y, width, INK.chosen)
end

function PadNamesScreen:drawButtons(view)
  local after = view.pages[(view.to or view.page) % #view.pages + 1]
  for number, word in ipairs({ TABS[after.id] or "ABC", "ERASE", "OK" }) do
    local look, y = BUTTONS[number], SIDE.y + (number - 1) * SIDE.pitch
    if number == view.button then
      love.graphics.draw(self.pieces:box(SIDE.width + 4, SIDE.height + 4, C.bright, C.brown, 5), SIDE.x - 2, y - 2)
    end
    love.graphics.draw(self:key(SIDE.width, SIDE.height, look.fill, look.edge), SIDE.x, y)
    self.frame:middle(word, SIDE.x, y + 2, SIDE.width, INK.button)
  end
end

-- What is behind the cover when there is no map.
function PadNamesScreen:drawBehind()
  self.behind = self.behind or NamePictures.sea()
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(self.behind, 0, 0)
end

local function tabsOf(view)
  local tabs = {}
  for number, page in ipairs(view.pages) do tabs[number] = { name = TABS[page.id] or page.id } end
  return tabs, view.to or view.page
end

-- `view`: what src/PadNames.lua reads.
function PadNamesScreen:draw(view)
  if not view.hasMap then self:drawBehind() end
  self.frame:draw(function()
    self.pieces:drawTitle(view.kind)
    self.pieces:drawTabs(tabsOf(view))
    self:drawTop(view)
    self:drawKeys(view)
    self:drawButtons(view)
    self:drawChosen(view)
    self.pieces:drawKeys(view.said and SAID or HELP)
    if view.said then self.pieces:drawSaid({ text = (view.said:gsub("%s*\n%s*", " ")) }, self.frame.age) end
  end)
end

return PadNamesScreen
