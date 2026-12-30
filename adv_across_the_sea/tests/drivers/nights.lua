-- A night slept with Advance Day is a day for what this mod and Advance
-- Challenge count by days, in each region, and the save keeps it.  With the
-- folders of adv_day (gpicart/adv-day) and adv_scaling (gpicart/adv-challenge):
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> \
--     tools/driver.sh adv_across_the_sea/tests/drivers/nights.lua <adv_day> <adv_scaling>
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local check, equal = Kit.check, Kit.equal
local DAY = 86400

local function calendar() return require("mods.adv_across_the_sea.src.OwnCalendar") end
local function leaders() return require("mods.adv_scaling.src.LeaderRematch") end
local function wallClock() return require("src.core.game3.rtc").calcLocalTime(Kit.session()) end

local function nights()
  return math.floor((calendar().now() - os.time()) / DAY + 0.5)
end

-- Advance Day lets one night a real day be a day: as on the next one.
local function awaitTomorrow()
  local Days = require("mods.adv_day.src.Days")
  local isSpent = Days.isSpent
  function Days.isSpent() Days.isSpent = isSpent; return false end
end

local function sleepIn(map, x, y, slept)
  local day = Kit.game.mods.exports.adv_day
  Kit.go(map, x, y)
  equal(nights(), slept, map .. ": the nights so far")
  local before, leadersDay, days = calendar().today(calendar().now), leaders().today(), wallClock().days
  day.setTime(7)
  equal(day.sleepUntil(20), false, "at 7:00, NIGHT is today's")
  equal(calendar().today(calendar().now), before, "and nothing moves")
  awaitTomorrow()
  equal(day.sleepUntil(6), true, "at 20:00, MORNING is tomorrow's")
  equal(day.hour(), 6, "at 6:00")
  equal(nights(), slept + 1, "a night more")
  check(calendar().today(calendar().now) ~= before, "another day for what comes once a day")
  check(leaders().today() ~= leadersDay, "and for the leaders' rematches")
  equal(wallClock().days, days + 1, "and on the wall clock")
  equal(day.sleepUntil(6), true, "at 6:00, MORNING is tomorrow's again")
  equal(nights(), slept + 1, "but not a second day in one real day")
end

local function kanto() sleepIn("FR_PALLET_TOWN", 8, 12, 0) end
local function hoenn() sleepIn("EM_OLDALE_TOWN", 8, 12, 1) end
local function johto() sleepIn("JO_NEW_BARK_TOWN", 21, 20, 2) end
local function kept()
  local slept, days = nights(), wallClock().days
  Kit.saveAndContinue()
  equal(nights(), slept, "the save keeps the nights")
  equal(wallClock().days, days, "and the wall clock's day")
end

return Kit.run("nights", { kanto, hoenn, Kit.inJohto(johto), kept })
