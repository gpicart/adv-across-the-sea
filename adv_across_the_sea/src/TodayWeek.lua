-- The day TODAY is open at, with its list and the cursor on it.  Pure Lua.
local folder = (...):gsub("[^.]+$", "")
local ListCursor = require(folder .. "ListCursor")
local TodayBook = require(folder .. "TodayBook")

local TodayWeek = {}
TodayWeek.__index = TodayWeek

-- `book`: src/TodayBook.lua's; `today`: the weekday, 1 is Sunday; `rows`: how
-- many events are seen at once.
function TodayWeek.new(book, today, rows)
  local self = setmetatable({ book = book, rows = rows }, TodayWeek)
  self:show(today)
  return self
end

function TodayWeek:show(day)
  self.day, self.events, self.chosen, self.top, self.inside = day, self.book:list(day), 1, 0, nil
end

function TodayWeek:turn(by) self:show(TodayBook.beside(self.day, by)) end

-- The list that is seen: the day's, or that of the event that is open, which
-- has it as `event`.
function TodayWeek:list() return self.inside or self end

function TodayWeek:chosenEvent()
  local list = self:list()
  return list.events[list.chosen]
end

-- Opens the chosen event; whether it has something inside.
function TodayWeek:enter()
  local event = self:chosenEvent()
  if self.inside or not event or not event.rows then return false end
  self.inside = { event = event, events = event.rows(), chosen = 1, top = 0 }
  return true
end

-- Back to the day; whether an event was open.
function TodayWeek:leave()
  local wasInside = self.inside ~= nil
  self.inside = nil
  return wasInside
end

-- Up and down; whether it moved.
function TodayWeek:move(by, held)
  local list = self:list()
  return ListCursor.move(list, #list.events, self.rows, by, held)
end

return TodayWeek
