-- Silver after the LEAGUE by the buttons: his answer in the DRAGON'S DEN, and
-- where he is on each day of the week (src/SilverWeek.lua).
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/silver_week.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, flag = J.Kit, J.flag
local U, M = Kit.U, Kit.M
local Story = require("tests.drivers.em_story_util")
local DEN, CENTER, CAVE = "JO_DRAGONS_DEN_B1F", "JO_LEAGUE_CENTER", "JO_DRAGONS_DEN_1F"
local STILL, STRONG = 30, 100 -- frames for a picture to settle, and a level
local MONDAY, TUESDAY, WEDNESDAY, SATURDAY = 2, 3, 4, 7

local date, weekday = os.date, SATURDAY
rawset(os, "date", function(format, at)
  local out = date(format, at)
  if type(out) == "table" then out.wday = weekday end
  return out
end)

local function setUp()
  J.begin(CAVE, 6, 15)
  Story.setLevel(M.Session.party[1], STRONG)
end

-- What a battle that is about to begin is like, won.
local function win(name)
  Kit.press("a", M.Battle.isActive, 900)
  U.wait(300)
  Kit.shot(name .. "-battle")
  Story.settle(Kit.game, { limit = 30000 })
  Kit.finish("a")
  M.Party.healAll(M.Session.party)
  Story.setLevel(M.Session.party[1], STRONG)
end

local function den()
  Kit.go(DEN, 21, 23, "left")
  Kit.check(flag("SILVER_OFF_DEN"), "nobody trains there before the LEAGUE")
  Kit.go("JO_BLACKTHORN_CITY", 13, 16, "up")
  Kit.setFlag(J.flagId("CHAMPION"))
  J.talkTo("JO_BLACKTHORN_CITY", 13, 16, "up", "kid")
  Kit.check(Kit.wasSaid("red hair"), "a kid of BLACKTHORN CITY saw him")
  Kit.go(DEN, 21, 23, "left")
  Kit.check(not flag("SILVER_OFF_DEN"), "he is there for the CHAMPION")
  U.wait(STILL)
  Kit.shot("den")
  Kit.press("a", M.Message.isOpen, 200)
  U.wait(60)
  Kit.shot("den-says")
  win("den")
  Kit.check(flag("SILVER_ANSWERED"), "he gave his answer")
  U.wait(STILL)
  Kit.press("a", M.Message.isOpen, 200)
  U.wait(60)
  Kit.shot("den-after")
  Kit.finish("a")
  Kit.check(Kit.wasSaid("not today"), "and trains again")
end

local function days()
  for _, name in ipairs({ "CHAMPION", "SILVER_ANSWERED" }) do Kit.setFlag(J.flagId(name)) end
  Kit.go(CAVE, 6, 15, "down")
  Kit.go(DEN, 21, 23, "left")
  Kit.check(flag("SILVER_OFF_DEN"), "not on a SATURDAY")
  weekday = TUESDAY
  Kit.go(CAVE, 6, 15, "down")
  J.talkTo(DEN, 21, 23, "left", "den-tuesday")
  Kit.check(Kit.wasSaid("not today"), "on a TUESDAY he trains")
end

local function toTheDoor()
  Kit.go(CENTER, 4, 3, "up")
  Kit.step("up")
  Kit.check(Kit.waitFor(M.Message.isOpen, 300), "he stops who goes to the ELITE FOUR")
end

local function center()
  for _, name in ipairs({ "CHAMPION", "SILVER_ANSWERED" }) do Kit.setFlag(J.flagId(name)) end
  weekday = MONDAY
  Kit.go(CENTER, 5, 9, "up")
  Kit.check(not flag("SILVER_OFF_CENTER") and J.var("SILVER_WAITS") == 1, "at INDIGO PLATEAU on a MONDAY")
  U.wait(STILL)
  Kit.shot("center")
  toTheDoor()
  U.wait(60)
  Kit.shot("center-hold")
  win("center")
  U.wait(STILL)
  Kit.shot("center-after")
  Kit.equal(Kit.where(), CENTER .. " 4,2", "the player is before the door")
  J.talkTo(CENTER, 5, 8, "left", "center-rests")
  Kit.check(Kit.wasSaid("One battle a day"), "one battle a day")
  Kit.go("JO_LEAGUE_PLATEAU", 11, 12, "up")
  Kit.go(CENTER, 4, 3, "up")
  Kit.equal(J.var("SILVER_WAITS"), 0, "and he lets one go on, the same day")
  J.setVar("SILVER_DAY", 0)
  weekday = WEDNESDAY
  Kit.go("JO_LEAGUE_PLATEAU", 11, 12, "up")
  Kit.go(CENTER, 5, 8, "left")
  Kit.press("a", M.Message.isOpen, 200)
  win("center-talk")
  Kit.equal(J.var("SILVER_WAITS"), 0, "talked to, he battles as well")
end

local PARTS = { den = den, days = days, center = center }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("silver week", only and { setUp, only } or { setUp, den, days, center })
