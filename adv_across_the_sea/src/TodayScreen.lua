-- Draws TODAY, of the POKéPAD: the days of the week as tabs, the events of the
-- one that is open and, at the bottom, where the chosen one is.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PadFrame = require(folder .. "PadFrame")
local PassPainter = require(folder .. "PassPainter")
local TodayPainter = require(folder .. "TodayPainter")

local TodayScreen = {}
TodayScreen.__index = TodayScreen

local S, C, ink = PadPainter.SCREEN, PadPainter.COLORS, PadPainter.ink
local ROW, TAB, STRIP, CHIP = TodayPainter.ROW, TodayPainter.TAB, TodayPainter.STRIP, TodayPainter.CHIP
local ICON, NAME, RIGHT, GAP = 54, 73, 213, 4 -- where each part of a row is
local INSIDE = 22 -- where the drawing is with no region before it
local BAR = { x = 221, y = 50, width = 3, height = 79 }
local NOTHING, NOTHING_HINT = "Nothing you know of.", "What you find on your way goes here."

TodayScreen.ROWS = 5 -- how many fit

local INK = {
  day = ink("8c8064", nil, true), today = PadFrame.INK.name, open = PadFrame.INK.chosen,
  name = PadFrame.INK.word, chosen = PadFrame.INK.held, done = ink("a0967e", "ece2c4"),
  status = ink("308854", nil, true), over = ink("a0967e", nil, true),
}
local REGION = {}
for id, region in pairs(TodayPainter.REGIONS) do REGION[id] = ink(region.ink, nil, true) end

-- `frame`: src/PadFrame.lua's.
function TodayScreen.new(frame)
  return setmetatable({ frame = frame, font = frame.font }, TodayScreen)
end

local function box(hex, x, y, width, height)
  love.graphics.setColor(PassPainter.color(hex))
  love.graphics.rectangle("fill", x, y, width, height)
  love.graphics.setColor(1, 1, 1, 1)
end

function TodayScreen:drawWeek(day, today)
  love.graphics.draw(self.art.strip, STRIP.x, STRIP.y)
  for number, name in ipairs(PadFrame.DAYS) do
    local x = TAB.x + (number - 1) * TAB.pitch
    if number == day then love.graphics.draw(self.art.tab, x, TAB.y) end
    self.frame:middle(name, x, TAB.y + 1, TAB.width,
      number == day and INK.open or number == today and INK.today or INK.day)
    if number == today and number ~= day then box(C.brass, x + 6, TAB.y + 12, TAB.width - 12, 1) end
  end
end

function TodayScreen:drawChip(region, y)
  love.graphics.draw(self.art.chips[region], ROW.x + 4, y + 2)
  self.frame:middle(TodayPainter.REGIONS[region].name, ROW.x + 4, y, CHIP.width, REGION[region])
end

-- What is at the right of a row; where it begins.  `canOpen`: with an arrow.
function TodayScreen:drawStatus(event, y, canOpen)
  local look, x = event.done and INK.over or INK.status, RIGHT
  if canOpen then
    x = x - 4
    PadFrame.arrow(x, y + 3)
    x = x - 4
  end
  if event.done then
    x = x - 7
    love.graphics.draw(self.art.check, x, y + 4)
    x = x - 4
  end
  x = x - self.font.measure(event.status, look)
  self.font.draw(event.status, x, y, look)
  return x
end

-- In place of the days, what is open and how it goes.
function TodayScreen:drawOpen(event)
  love.graphics.draw(self.art.strip, STRIP.x, STRIP.y)
  self:drawChip(event.region, STRIP.y + 1)
  self.font.draw(event.name, ICON + 2, STRIP.y + 1, INK.name)
  self:drawStatus(event, STRIP.y + 1)
end

function TodayScreen:drawRow(line, event, isChosen)
  local top, art = ROW.y + (line - 1) * ROW.pitch, self.art
  local y = top + 1
  if isChosen then love.graphics.draw(art.held, ROW.x, top) end
  -- What is inside an event is all of its region.
  local shift = event.region and 0 or INSIDE - ICON
  if event.region then self:drawChip(event.region, y) end
  love.graphics.draw(art.icons[event.icon or ""][event.done == true], ICON + shift, top)
  local room = self:drawStatus(event, y, isChosen and event.rows) - GAP - NAME - shift
  local look = event.done and INK.done or isChosen and INK.chosen or INK.name
  self.font.draw(self.frame:fitted(event.name, room, look), NAME + shift, y, look)
end

-- A bar beside the list, when it does not fit.
local function drawBar(top, count)
  if count <= TodayScreen.ROWS then return end
  box("d6c69a", BAR.x, BAR.y, BAR.width, BAR.height)
  local size = math.floor(BAR.height * TodayScreen.ROWS / count)
  local y = BAR.y + math.floor((BAR.height - size) * top / (count - TodayScreen.ROWS))
  box(C.brass, BAR.x, y, BAR.width, size)
  box(C.bright, BAR.x, y, 1, size)
end

function TodayScreen:drawList(list)
  if #list.events == 0 then
    return self.frame:middle(NOTHING, S.x, ROW.y + 2 * ROW.pitch, S.width, INK.done)
  end
  for line = 1, TodayScreen.ROWS do
    local number = list.top + line
    if list.events[number] then self:drawRow(line, list.events[number], number == list.chosen) end
  end
  drawBar(list.top, #list.events)
end

-- `week`: src/TodayWeek.lua's; `today`: the weekday, 1 is Sunday.
function TodayScreen:draw(week, today)
  self.art = self.art or TodayPainter.all()
  local chosen, inside = week:chosenEvent(), week.inside
  self.frame:draw(function()
    self.frame:drawTop("TODAY")
    if inside then self:drawOpen(inside.event) else self:drawWeek(week.day, today) end
    self:drawList(week:list())
    self.frame:drawWords(chosen and chosen.hint or NOTHING_HINT)
  end)
end

return TodayScreen
