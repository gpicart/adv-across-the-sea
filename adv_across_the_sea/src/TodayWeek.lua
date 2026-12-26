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
  self.day, self.events, self.chosen, self.top = day, self.book:list(day), 1, 0
end

function TodayWeek:turn(by) self:show(TodayBook.beside(self.day, by)) end

-- Up and down; whether it moved.
function TodayWeek:move(by, held) return ListCursor.move(self, #self.events, self.rows, by, held) end

return TodayWeek
