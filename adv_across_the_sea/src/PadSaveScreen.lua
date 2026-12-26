-- Draws saving on the POKéPAD: the player's photo, where they are and how far
-- they have come, the question on two lines, and the stamp when it is done.
local folder = (...):gsub("[^.]+$", "")
local PadFrame = require(folder .. "PadFrame")
local PadPainter = require(folder .. "PadPainter")
local PadPostcard = require(folder .. "PadPostcard")
local PassPainter = require(folder .. "PassPainter")

local PadSaveScreen = {}
PadSaveScreen.__index = PadSaveScreen

local S, C, INK = PadPainter.SCREEN, PadPainter.COLORS, PadFrame.INK
local LINES = 2 -- of words
local PHOTO = { x = 19, y = 33, width = 66, height = 77, window = 58, margin = 4, name = 61 }
local SKY = { "8cc8f0", "a0d4f4", "b8e0f8", "cceaf8" }
local PLATE = { x = 92, y = 33, width = 130, height = 16 }
local ROW = { x = 95, y = 53, right = 218, height = 18 }
local STAMP = { x = 137, y = 70, falls = 0.1, from = 14 } -- seconds and pixels
local LAST = S.y + S.height - S.bottom - PadFrame.LINE -- the first of the two lines

PadSaveScreen.WIDTH = S.width - 12 -- of the words

function PadSaveScreen.new(frame)
  return setmetatable({ frame = frame }, PadSaveScreen)
end

local function paintPhoto()
  local on = PassPainter.new(PHOTO.width + 2, PHOTO.height + 2)
  PadPostcard.sheet(on, PHOTO.width, PHOTO.height)
  local at, size = PHOTO.margin, PHOTO.window
  on:rect("24223a", at - 1, at - 1, size + 2, size + 2)
  local sky = PassPainter.new(size, size)
  sky:bands(SKY, 0, size)
  for y = 0, size - 1 do
    local x = 40 - math.floor(y / 2)
    sky:rect("dcf0fa", x, y, 3, 1)
    sky:rect("dcf0fa", x + 8, y, 2, 1)
  end
  on.data:paste(sky.data, at, at, 0, 0, size, size)
  return on:image()
end

local function paintPlate()
  local on = PassPainter.new(PLATE.width, PLATE.height)
  PadPainter.round(on, C.deep, 0, 0, PLATE.width, PLATE.height, 3)
  return on:image()
end

function PadSaveScreen:drawPhoto(facts)
  love.graphics.draw(self.art.photo, PHOTO.x, PHOTO.y)
  if facts.picture then
    self.crop = self.crop or love.graphics.newQuad(3, 4, PHOTO.window, PHOTO.window, 64, 64)
    love.graphics.draw(facts.picture, self.crop, PHOTO.x + PHOTO.margin, PHOTO.y + PHOTO.margin)
  end
  self.frame:middle(facts.name, PHOTO.x, PHOTO.y + PHOTO.name, PHOTO.width, INK.word)
end

function PadSaveScreen:drawRows(rows)
  local font = self.frame.font
  for index, row in ipairs(rows) do
    local y = ROW.y + (index - 1) * ROW.height
    local value = ROW.right - font.measure(row[2])
    font.draw(row[1], ROW.x, y, INK.word)
    font.draw(row[2], value, y, INK.picked)
    love.graphics.setColor(PassPainter.color("b8a474"))
    for x = ROW.x + font.measure(row[1]) + 4, value - 4, 4 do love.graphics.rectangle("fill", x, y + 10, 1, 1) end
    love.graphics.setColor(PassPainter.color(C.hem))
    if index < #rows then love.graphics.rectangle("fill", ROW.x, y + 15, ROW.right - ROW.x, 1) end
    love.graphics.setColor(1, 1, 1, 1)
  end
end

-- It comes down on the paper.
function PadSaveScreen:drawStamp(since)
  local left = 1 - math.min(1, since / STAMP.falls)
  love.graphics.setColor(1, 1, 1, 1 - left * 0.6)
  love.graphics.draw(self.art.stamp, STAMP.x, STAMP.y - math.floor(STAMP.from * left))
  love.graphics.setColor(1, 1, 1, 1)
end

function PadSaveScreen:paint(view)
  local frame, facts = self.frame, view.facts
  frame:drawTop("SAVE")
  self:drawPhoto(facts)
  love.graphics.draw(self.art.plate, PLATE.x, PLATE.y)
  frame:middle(frame:fitted(facts.place, PLATE.width - 8, INK.title), PLATE.x, PLATE.y + 1, PLATE.width, INK.title)
  self:drawRows(facts.rows)
  if view.saved then self:drawStamp(view.saved) end
  frame.font.draw(view.text, S.x + 6, LAST, { colors = INK.word.colors, linePitch = PadFrame.LINE })
  if view.answers then frame:drawAnswers(view.answers, view.cursor, LAST + PadFrame.LINE) end
end

-- `view`: facts ({ name, place, picture, rows }), text, answers and cursor
-- while it asks, and `saved`, the seconds since it was.
function PadSaveScreen:draw(view)
  self.art = self.art or { photo = paintPhoto(), plate = paintPlate(), stamp = PadPostcard.stamp() }
  self.frame:draw(function() self:paint(view) end, LINES)
end

return PadSaveScreen
