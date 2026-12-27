-- The days as the RADIO TOWER of Goldenrod City counts them: the week of the
-- LUCKY NUMBER begins on Friday, and BUENA's PASSWORD is good from 18 until
-- 18 of the next day.
local bit = require("bit")

local RadioDays = {}
RadioDays.__index = RadioDays

local FIRST_FRIDAY, WEEK = 1, 7 -- the second of January of 1970
local DAY, NOON = 86400, 12
RadioDays.EVENING, RadioDays.MIDNIGHT = 18, 24 -- BUENA's hours

-- `now()`: the time, as os.time gives it; `hour()`: that of the mods.
function RadioDays.new(now, hour) return setmetatable({ now = now, hour = hour }, RadioDays) end

-- Days since 1970, by the calendar of the place.
function RadioDays:day()
  local date = os.date("*t", self.now())
  return math.floor(os.time({ year = date.year, month = date.month, day = date.day, hour = NOON }) / DAY)
end

-- Never 0, which is what a save says of what has not happened.
function RadioDays:week() return math.floor((self:day() - FIRST_FRIDAY) / WEEK) end

-- The day of the last show of BUENA's that has begun.
function RadioDays:show() return self:day() - (self.hour() < RadioDays.EVENING and 1 or 0) end

-- A number up to 65535 out of two, the same one every time.
function RadioDays.mix(a, b)
  local value = (a * 40503 + b * 24593 + 7919) % 0x10000
  for _ = 1, 3 do
    value = bit.bxor(value, bit.rshift(value, 7))
    value = (value * 25173 + 13849) % 0x10000
  end
  return bit.bxor(value, bit.rshift(value, 9))
end

return RadioDays
