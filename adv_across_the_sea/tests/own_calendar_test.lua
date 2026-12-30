-- Whose date it is for what happens once a day (src/OwnCalendar.lua): run from
-- the repository's root with luajit adv_across_the_sea/tests/own_calendar_test.lua.
package.path = "./?.lua;" .. package.path
local OwnCalendar = require("adv_across_the_sea.src.OwnCalendar")

local checks, failures = 0, 0
local function check(cond, what)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. what) end
end

local function isReal() return math.abs(OwnCalendar.now() - os.time()) <= 1 end
check(isReal(), "with no other mod, the computer's")
OwnCalendar.follow(function() return nil end)
check(isReal(), "nor when the day and night mod has none to say")
local real = OwnCalendar.today(os.time)
OwnCalendar.follow(function() return os.time() + 86400 end)
check(OwnCalendar.today(OwnCalendar.now) ~= real, "a night slept is another day")
print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
