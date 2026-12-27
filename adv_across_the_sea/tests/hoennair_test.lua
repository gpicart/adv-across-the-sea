-- Hoenn's RADIO without the game: GABBY and TY's news by what there is that
-- day, and what CONTEST HOUR reads in the tables of the CONTESTS.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local HoennNews, ContestHour, RadioHoenn = Kit.module("HoennNews"), Kit.module("ContestHour"), Kit.module("RadioHoenn")

local tv = { POKE_NEWS_COUNT = 4, POKENEWS_SLATEPORT = 1, POKENEWS_GAME_CORNER = 2, POKENEWS_LILYCOVE = 3,
  POKENEWS_BLENDMASTER = 4, POKENEWS_STATE_UPCOMING = 1, POKENEWS_STATE_ACTIVE = 2 }
local tides = {}
for hour = 0, 23 do tides[hour] = hour < 6 and 1 or 0 end
local session, hour, isThere, badges = {}, 3, false, 0

-- Two starters of a combo, and the moves that go after them.
local NONE = { 0, 0, 0, 0 }
local contests = { effects = { [1] = { appeal = 40 }, [2] = { appeal = 10 } }, moves = {
  [0] = { category = 0, effect = 1, comboStarterId = 0, comboMoves = NONE } } }
for kind = 0, 4 do
  contests.moves[kind * 3 + 1] = { category = kind, effect = 1, comboStarterId = kind + 1, comboMoves = NONE }
  contests.moves[kind * 3 + 2] = { category = kind, effect = 2, comboStarterId = 0, comboMoves = { kind + 1, 0, 0, 0 } }
  contests.moves[kind * 3 + 3] = { category = kind, effect = 2, comboStarterId = 0, comboMoves = NONE }
end
local berries = {
  [0] = { name = "CHERI", spicy = 10, dry = 0, sweet = 0, bitter = 0, sour = 0 },
  { name = "CHESTO", spicy = 0, dry = 10, sweet = 0, bitter = 0, sour = 0 },
  { name = "PECHA", spicy = 0, dry = 0, sweet = 10, bitter = 0, sour = 0 },
  { name = "RAWST", spicy = 0, dry = 0, sweet = 0, bitter = 10, sour = 0 },
  { name = "ASPEAR", spicy = 0, dry = 0, sweet = 0, bitter = 0, sour = 10 },
  { name = "ORAN", spicy = 10, dry = 10, sweet = 0, bitter = 10, sour = 10 },
}
local engine = { Tv = tv, Runtime = { getSession = function() return session end },
  Pokemon = { name = function() return "SURSKIT" end, moveName = function(id) return "MOVE" .. id end },
  Trend = { phraseString = function() return "SUPER BATTLE" end },
  FieldNatives = { SHOAL_TIDE = tides, isMirageIslandPresent = function() return isThere end },
  Rtc = { calcLocalTime = function() return { hours = hour } end },
  ContestRules = { data = function() return contests end }, BerryTrees = { berries = function() return berries end } }
local progress = { badges = function() return badges end, isChampion = function() return badges > 8 end,
  player = function() return "MAY" end }
local news = HoennNews.new(engine)
local function said() return table.concat(news:all(progress), " ") end

t.check(said():find("high tide at SHOAL CAVE until 6:00", 1, true), "the tide, and when it turns")
hour = 6
t.check(said():find("low tide at SHOAL CAVE until 0:00", 1, true), "and the other one")
t.check(said():find("SUPER BATTLE", 1, true), "what they say in DEWFORD TOWN")
t.check(not (said():find("SURSKIT") or said():find("island") or said():find("MAY") or said():find("Today")),
  "nothing that is not there")
session = { outbreak = { species = 1, map = "EM_ROUTE_102" }, pokeNews = {
  [0] = { kind = 3, state = 2, dayCountdown = 0 }, { kind = 1, state = 1, dayCountdown = 1 },
  { kind = 4, state = 1, dayCountdown = 0 }, { kind = 0, state = 0, dayCountdown = 0 } } }
isThere, badges = true, 1
t.check(said():find("Many wild SURSKIT are on ROUTE 102", 1, true), "the outbreak")
t.check(said():find("Today there's a clear-out sale on the roof", 1, true), "a sale that is on")
t.check(said():find("In 1 day there will be a half price sale", 1, true), "one to come")
t.check(said():find("BLEND MASTER in LILYCOVE's CONTEST HALL. Turn on a television!", 1, true),
  "one that begins on television")
t.check(said():find("island off ROUTE 130", 1, true) and said():find("MAY. 1 BADGE already", 1, true),
  "the island, and the player")
badges = 9
t.check(said():find("MAY, the CHAMPION of HOENN", 1, true), "who is the CHAMPION")

local contest = ContestHour.new(engine, function() return 1 end)
for number, kind in ipairs(ContestHour.KINDS) do
  local words = table.concat(contest:round(), " ")
  local first = (number - 1) * 3 + 1
  t.check(words:find("the " .. kind.name .. " CONTEST") and words:find(kind.block), "today, " .. kind.name)
  t.check(words:find(berries[number - 1].name) and not words:find("ORAN"), "its BERRY")
  t.check(words:find("MOVE" .. first .. " is worth 4 hearts", 1, true), "its move")
  t.check(words:find(("First MOVE%d, and then MOVE%d"):format(first, first + 1), 1, true), "and two together")
end
t.check(contest:round()[2]:find("COOL"), "and round again")

local seen
local notes = RadioHoenn.fieldNotes({ random = function() return 1 end, name = function() return "ABSOL" end,
  wilds = { pick = function() return seen end } })
t.equal(#notes.round(), 2, "nobody in the grass")
seen = { species = 1, place = "on ROUTE 120" }
t.equal(notes.round()[2], "BIRCH: I can see ABSOL on ROUTE 120!", "somebody in it")
t.equal(#RadioHoenn.roads(), 39, "the places he goes to")

t.finish()
