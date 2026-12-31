-- The shows of Goldenrod's RADIO TOWER that give prizes, by the buttons: the
-- LUCKY NUMBER on the first floor, BUENA and the desk on the second, what is
-- on the air of both, TODAY and her number in the PHONE.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/shows.lua
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit = J.Kit
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal
local function own(name) return require("mods.adv_across_the_sea.src." .. name) end

local TOWN, FIRST, SECOND = "JO_GOLDENROD_CITY", "JO_RADIO_TOWER_1F", "JO_RADIO_TOWER_2F"
local STILL, SPOKEN, READ = 30, 100, 240 -- frames: a picture, a page of the RADIO, and one of a talk
local FULL = 30

-- The hour is Advance Day & Night's when it is there: a stand-in tells ours.
local hour, days, lucky, buena = 15, nil, nil, nil
local function setClock()
  local mods = Kit.game.mods
  local mod = mods.mods.adv_across_the_sea
  mods.mods.adv_day = setmetatable({ manifest = { id = "adv_day", version = "1.0.0" } }, { __index = mod })
  mods.exports.adv_day = { hour = function() return hour end, minute = function() return 5 end }
end

-- The same number and the same PASSWORD as the mod's.
local function setUp()
  setClock()
  J.begin(TOWN, 14, 20)
  days = own("RadioDays").new(os.time, function() return hour end)
  lucky = own("LuckyNumber").new(own("Johto"), { Runtime = { getSession = Kit.session } }, days)
  buena = own("BuenaShow").new(own("Johto"), {}, days)
end

local function menu() return require("src.ui.game3.start_menu") end
local function pad(id, name)
  Kit.finish()
  Kit.tap("start", 30)
  for index, entry in ipairs(menu().ENTRIES) do
    if entry.id == id then menu().cursor = index end
  end
  U.wait(4)
  Kit.tap("a", STILL)
  if name then Kit.shot(name) end
end

local function leave()
  for _ = 1, 4 do Kit.tap("b", 20) end
end

local function talk(map, name, shot)
  J.meet(map, name)
  Kit.said = {}
  Kit.press("a", M.Boxes.isOpen, 40)
  U.wait(STILL)
  if shot then Kit.shot(shot) end
end

-- Whoever has `same` of the last digits, looked at by the gentleman.
local function looksAt(same, item, shot)
  local mon = Kit.session().party[1]
  local number, other = lucky:number(), same < 5 and 10 ^ same or 0
  mon.otId = number + (number + other > 0xFFFF and -other or other)
  J.setVar("LUCKY_WEEK", 0)
  local had = J.has(item)
  J.meet(FIRST, "lucky")
  Kit.tap("a", READ)
  Kit.shot(shot)
  Kit.press("a", M.Boxes.isOpen, 40)
  U.wait(STILL)
  Kit.tap("a", READ)
  Kit.shot(shot .. "-found")
  Kit.finish("a")
  equal(J.has(item), had + 1, same .. " digits give " .. item)
  equal(J.var("LUCKY_WEEK"), days:week(), "for this week")
end

local function luckyNumber()
  looksAt(1, "ITEM_RARE_CANDY", "shows-1-lucky")
  looksAt(2, "ITEM_PP_UP", "shows-1-two")
  looksAt(5, "ITEM_MASTER_BALL", "shows-1-five")
  J.meet(FIRST, "lucky")
  Kit.said = {}
  Kit.press("a", function() return Kit.wasSaid("FRIDAY") or Kit.wasSaid("Friday") end, 20)
  check(Kit.wasSaid("this week"), "once a week")
  Kit.finish("a")
end

local function card()
  J.meet(SECOND, "buena")
  Kit.shot("shows-2-buena")
  Kit.tap("a", 60)
  Kit.finish("a")
  equal(J.has("ITEM_BLUE_CARD"), 1, "BUENA gives the BLUE CARD")
  pad("bag")
  for number = 1, 5 do
    Kit.tap("right", STILL)
    Kit.shot("shows-2-bag-" .. number)
  end
  leave()
end

local function lineOfPassword()
  local _, which = buena:secret()
  return which
end

-- Tells her a word of the list, by its line.
local function tell(line, shot)
  talk(SECOND, "buena")
  Kit.tap("a", 20)
  Kit.press("a", M.Boxes.isOpen, 40)
  U.wait(STILL)
  if shot then Kit.shot(shot) end
  for _ = 2, line do Kit.tap("down", 10) end
  Kit.tap("a", READ)
  if shot then Kit.shot(shot .. "-told") end
  Kit.finish("a")
end

local function password()
  tell(lineOfPassword(), "shows-3-password")
  equal(J.var("BUENA_POINTS"), 1, "the right one is a point")
  J.meet(SECOND, "buena")
  Kit.said = {}
  Kit.tap("a", 60)
  check(Kit.wasSaid("One PASSWORD a day"), "one a day")
  Kit.finish("a")
  hour = 19
  tell(lineOfPassword() % 3 + 1)
  equal(J.var("BUENA_POINTS"), 1, "a wrong one is none")
  J.setVar("BUENA_DAY", 0)
  J.setVar("BUENA_POINTS", FULL - 1)
  tell(lineOfPassword(), "shows-4-full")
  equal(J.var("BUENA_POINTS"), FULL, "the card is full")
  check(J.flag("BUENA_NUMBER"), "and she gives her number")
end

local function buys(line, item, cost, shot, second)
  local had, points = J.has(item), J.var("BUENA_POINTS")
  talk(SECOND, "desk", shot)
  for _ = 2, line do Kit.tap("down", 10) end
  Kit.tap("a", 60)
  if second then
    Kit.press("a", M.Boxes.isOpen, 40)
    U.wait(STILL)
    Kit.shot(shot .. "-vitamins")
    for _ = 2, second do Kit.tap("down", 10) end
    Kit.tap("a", 60)
  end
  Kit.finish("a")
  equal(J.has(item) - had, cost > 0 and 1 or 0, "the desk and " .. item)
  equal(points - J.var("BUENA_POINTS"), cost, "for " .. cost)
end

local function desk()
  buys(4, "ITEM_RARE_CANDY", 3, "shows-5-desk")
  buys(5, "ITEM_CALCIUM", 5, "shows-5-more", 4)
  J.setVar("BUENA_POINTS", 1)
  buys(1, "ITEM_ULTRA_BALL", 0, "shows-5-poor")
end

local function radio()
  Kit.setFlag(J.flagId("RADIO_GIVEN"))
  Kit.setFlag(J.flagId("RADIO_ROCKETS_OFF"))
  Kit.go(TOWN, 14, 20)
  pad("radio")
  Kit.tap("right", SPOKEN)
  Kit.tap("a", SPOKEN)
  Kit.shot("shows-6-lucky")
  Kit.tap("right", SPOKEN)
  for page = 1, 6 do
    Kit.shot("shows-6-buena-" .. page)
    Kit.tap("a", SPOKEN)
  end
  leave()
  hour = 15
  pad("radio")
  U.wait(SPOKEN)
  Kit.shot("shows-6-tape")
  leave()
end

local function book()
  J.setVar("BUENA_DAY", 0)
  J.setVar("LUCKY_WEEK", 0)
  pad("today", "shows-7-today")
  for number = 1, 4 do
    Kit.tap("down", 10)
    Kit.shot("shows-7-today-" .. number)
  end
  leave()
  pad("phone")
  for number = 1, 4 do
    Kit.tap("down", 10)
    Kit.shot("shows-8-phone-" .. number)
  end
  leave()
end

local function saved()
  Kit.saveAndContinue()
  equal(J.has("ITEM_BLUE_CARD"), 1, "the BLUE CARD is still there after CONTINUE")
  equal(J.var("BUENA_POINTS"), 1, "with its points")
end

return Kit.run("shows", { setUp, luckyNumber, card, password, desk, radio, book, saved })
