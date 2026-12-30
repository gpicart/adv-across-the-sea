-- TODAY without the game: the list of a day, and that what it says of Johto
-- and Hoenn is what is there.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local TodayBook, TodayPlaces = Kit.module("TodayBook"), Kit.module("TodayPlaces")
local TodayJohto, TodayHoenn = Kit.module("TodayJohto"), Kit.module("TodayHoenn")
local BugContest, OwnCalendar, Johto = Kit.module("BugContest"), Kit.module("OwnCalendar"), Kit.module("Johto")
local _, emerald = Kit.constants()

local weekday, region = 7, "hoenn"
local clock = { weekday = function() return weekday end, region = function() return region end }

local function said(rows)
  local out = {}
  for i, row in ipairs(rows) do out[i] = row.name .. (row.done and "*" or "") end
  return table.concat(out, ", ")
end

-- The list.
local book = TodayBook.new(clock)
book:add({ region = "kanto", name = "K", hint = "there" })
book:add({ region = "hoenn", name = "DONE", state = function() return { status = "Done", done = true } end })
book:add({ region = "hoenn", name = "H", hint = "there",
  state = function() return { status = "2", hint = "here" } end })
book:add({ region = "hoenn", name = "NONE", state = function() end })
book:add({ region = "hoenn", name = "NEWS", news = true })
book:add({ region = "johto", name = "TUE", days = { [3] = true } })
book:add({ region = "johto", name = "SECRET", known = function() return false end })
t.equal(said(book:list(7)), "H, NEWS, DONE*, K", "the player's region first, and what is done after the rest")
t.equal(said(book:list(3)), "DONE, H, NONE, TUE, K", "another day: no news, and nothing done")
t.equal(book:list(7)[1].hint .. book:list(7)[1].status, "here2", "how it goes today")
t.equal(book:list(3)[2].hint .. book:list(3)[2].status, "there", "and nothing of it on another day")
region = "johto"
t.equal(said(book:list(3)), "TUE, K, DONE, H, NONE", "from another region")
t.check(not pcall(book.add, book, { region = "sinnoh", name = "X" }), "a region that is not one")
t.check(not pcall(book.add, book, { region = "kanto" }), "an event with no name")
t.equal(TodayBook.beside(7, 1) .. TodayBook.beside(1, -1) .. TodayBook.beside(3, 1), "174", "round the week")

-- The week as it is open: two of its events are seen at once.
weekday, region = 3, "johto"
local week = Kit.module("TodayWeek").new(book, 3, 2)
week:move(1)
week:move(1)
t.equal(week.chosen .. week.top, "31", "the list goes down with the cursor")
for _ = 1, 9 do week:move(1, true) end
t.equal(week.chosen, #week.events, "a held button stops at the end")
week:turn(1)
t.equal(week.day .. week.chosen .. week.top .. #week.events, "4104", "another day begins at its first event")
weekday, region = 7, "hoenn"

-- Every event has its drawing, all of them of the same size.
local TodayIcons = Kit.module("TodayIcons")
for name, icon in pairs(TodayIcons) do
  t.equal(#icon.rows, 16, name .. ": its height")
  for _, line in ipairs(icon.rows) do
    t.equal(#line, 16, name .. ": its width")
    for letter in line:gmatch("%a") do t.check(icon.colors[letter], name .. ": a colour for " .. letter) end
  end
end

-- A save, as the mod sees it.
local function newSave()
  local kept = {}
  return { get = function(_, key) return kept[key] end, set = function(_, key, value) kept[key] = value end }
end

local places = TodayPlaces.new(newSave())
local seen = places:watch("JO_ROUTE_29")
t.check(not seen(), "a place nobody went to")
places:entered("JO_ROUTE_29")
places:entered("EM_ROUTE101")
t.check(seen() and not places:been("EM_ROUTE101"), "only the places that matter are written down")

-- Johto: each one is on that map, on that day, and gives by that flag.
local byId = {}
for _, place in ipairs(Johto.places) do byId[place.id] = place end
local function has(steps, wanted, value)
  for _, step in ipairs(steps or {}) do
    if step[1] == wanted and step[2] == value then return true end
    for _, branch in ipairs({ "yes", "no" }) do
      if type(step[branch]) == "table" and has(step[branch], wanted, value) then return true end
    end
  end
  return false
end
local NAMES = { "sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday" }
local listed = {}
for _, row in ipairs(TodayJohto.WEEK) do
  local isThere = false
  for _, person in ipairs(byId[row.map].people) do
    local talk = person.talk
    if type(talk) == "table" and has(talk, "ifDay", NAMES[row.day]) and has(talk, "set", row.flag) then
      isThere = true
    end
  end
  t.check(isThere, row.name .. " is on " .. row.map)
  listed[NAMES[row.day]] = true
end
for _, place in ipairs(Johto.places) do
  for _, person in ipairs(place.people or {}) do
    local step = type(person.talk) == "table" and person.talk[1]
    if step and step[1] == "ifDay" then t.check(listed[step[2]], place.id .. ": who waits for a day is on TODAY") end
  end
end
local trees, count = TodayJohto.trees(Johto.places), 0
for name in pairs(Johto.story.vars) do if name:find("^TREE_") then count = count + 1 end end
t.equal(#trees, count, "every fruit tree")

-- The save's flags and variables, by number.
local flags, vars = {}, {}
local engine = {
  Flags = {
    getFlag = function(_, _, id) return flags[id] == true end,
    getVar = function(_, _, id) return vars[id] or 0 end,
  },
  Space = { getStore = function() end },
}
local running, over = nil, false
local contest = { state = function() return running end, isOver = function() return over end }
local function now() return 1000000 end

local function rowOf(rows, name)
  for _, row in ipairs(rows) do if row.name == name then return row end end
end
local function statusOf(rows, name)
  local row = rowOf(rows, name)
  return row and row.status .. (row.done and "*" or "")
end

local johto = TodayBook.new(clock)
places = TodayPlaces.new(newSave())
local cut = {}
local SilverWeek = Kit.module("SilverWeek")
local silver = { where = function() return SilverWeek.DAYS[weekday] end, hasFought = function() return over end }
local lucky, buena = { written = function() return "04217" end }, { points = function() return 7 end }
function lucky.isDone() return over end
function buena.isDone() return over end
local hasCard = false
function buena.hasCard() return hasCard end
TodayJohto.addTo(johto, engine, Johto,
  { contest = contest, haircuts = { isReady = function(_, _, number) return not cut[number] end }, silver = silver,
    lucky = lucky, buena = buena }, places, now)
t.equal(#johto:list(3), 0, "nothing of Johto before going there")
for _, place in ipairs(Johto.places) do places:entered(place.id) end
weekday = 3
t.equal(said(johto:list(3)), "BUG CONTEST, TUSCANY, HAIRCUTS, LUCKY NUMBER, FRUIT TREES", "a Tuesday in Johto")
t.equal(statusOf(johto:list(3), "LUCKY NUMBER"), "04217", "the week's number")
hasCard = true
t.equal(statusOf(johto:list(3), "BUENA"), "7 points", "BUENA, once there is a BLUE CARD")
t.equal(statusOf(johto:list(3), "HAIRCUTS"), "Open", "one brother of the salon")
t.check(rowOf(johto:list(3), "HAIRCUTS").hint:find("older"), "the older one, on a Tuesday")
t.check(rowOf(johto:list(4), "HAIRCUTS").hint:find("younger"), "and the other on the next day")
t.check(not rowOf(johto:list(2), "HAIRCUTS"), "nobody on a Monday")
cut[2] = true
t.equal(statusOf(johto:list(3), "HAIRCUTS"), "Open", "what his brother did is another matter")
cut[1] = true
t.equal(statusOf(johto:list(3), "HAIRCUTS"), "Done*", "when he has done it")
t.equal(statusOf(johto:list(3), "BUG CONTEST"), "Open", "the contest")
running = {}
t.equal(statusOf(johto:list(3), "BUG CONTEST"), "On now", "while the player is in it")
running, over = nil, true
t.equal(statusOf(johto:list(3), "BUG CONTEST"), "Done*", "and after it")
t.equal(statusOf(johto:list(3), "LUCKY NUMBER"), "Done*", "the number was looked for")
for day = 1, 7 do
  t.equal(rowOf(johto:list(day), "BUG CONTEST") ~= nil, BugContest.DAYS[day] == true, "the contest's days: " .. day)
end
t.equal(statusOf(johto:list(3), "FRUIT TREES"), count .. " ripe", "all the trees")
vars[Johto.vars + Johto.story.vars[trees[1].var]] = OwnCalendar.today(now)
t.equal(statusOf(johto:list(3), "FRUIT TREES"), count - 1 .. " ripe", "one was picked today")
for _, tree in ipairs(trees) do vars[Johto.vars + Johto.story.vars[tree.var]] = OwnCalendar.today(now) end
t.equal(statusOf(johto:list(3), "FRUIT TREES"), "Done*", "all of them were")
flags[Johto.flags + Johto.story.flags.TUSCANY_GAVE] = true
t.check(not rowOf(johto:list(3), "TUSCANY"), "her present was given")
t.check(not rowOf(johto:list(3), "SILVER"), "Silver has not said where he trains")
flags[Johto.flags + Johto.story.flags.SILVER_ANSWERED] = true
t.equal(statusOf(johto:list(3), "SILVER"), "In the DEN", "on a Tuesday")
weekday, over = 4, false
t.equal(statusOf(johto:list(4), "SILVER"), "PLATEAU", "on a Wednesday he waits")
over = true
t.equal(statusOf(johto:list(4), "SILVER"), "Done*", "for one battle")
t.check(not rowOf(johto:list(7), "SILVER"), "and on a Saturday nobody knows")
weekday = 3

-- Hoenn.
local on, session, hour, isMirage = {}, { pokeNews = {} }, 4, false
engine.Rse = { flag = function(name)
  t.check(emerald.flags.byName[name], "a flag of Emerald: " .. name)
  return on[name] == true
end }
engine.Rtc = { calcLocalTime = function() return { hours = hour } end }
engine.FieldNatives = { isMirageIslandPresent = function() return isMirage end,
  SHOAL_TIDE = { [0] = 1, 1, 1, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 1, 1, 1 } }
engine.Tv = { POKENEWS_SLATEPORT = 1, POKENEWS_GAME_CORNER = 2, POKENEWS_LILYCOVE = 3, POKENEWS_BLENDMASTER = 4,
  POKENEWS_STATE_ACTIVE = 2 }
engine.Runtime = { getSession = function() return session end }
engine.Pokemon = { name = function() return "SURSKIT" end }
local hoenn = TodayBook.new(clock)
TodayHoenn.addTo(hoenn, engine)
local function today() return hoenn:list(weekday) end
t.equal(said(today()), "", "nothing of Hoenn before going there")
on.FLAG_VISITED_FALLARBOR_TOWN = true
t.equal(statusOf(today(), "FREE BERRIES"), "2 left", "those of the towns the player knows")
t.equal(rowOf(today(), "FREE BERRIES").hint, "Ask the girl on Route 111.", "and where the first one is")
on.FLAG_DAILY_ROUTE_111_RECEIVED_BERRY = true
t.equal(rowOf(today(), "FREE BERRIES").hint, "Ask the man on Route 114.", "and then the next")
for _, town in ipairs({ "LILYCOVE_CITY", "MOSSDEEP_CITY", "PACIFIDLOG_TOWN" }) do on["FLAG_VISITED_" .. town] = true end
t.equal(statusOf(today(), "FREE BERRIES"), "5 left", "with Lilycove's")
on.FLAG_HIDE_LILYCOVE_CONTEST_HALL_BLEND_MASTER_REPLACEMENT = true
t.equal(statusOf(today(), "FREE BERRIES"), "4 left", "without who is not there")
on.FLAG_DAILY_PICKED_LOTO_TICKET = true
t.equal(statusOf(today(), "POKéMON LOTTERY"), "Done*", "the lottery")
t.equal(statusOf(today(), "SHOAL CAVE"), "Low tide", "the tide")
t.equal(rowOf(today(), "SHOAL CAVE").hint, "By Route 125. It turns at 9:00.", "and when it turns")
hour = 22
t.equal(rowOf(today(), "SHOAL CAVE").hint, "By Route 125. It turns at 3:00.", "past midnight")
session.outbreak = { species = 283, map = "EM_ROUTE102" }
t.equal(rowOf(today(), "OUTBREAK").hint, "Many wild SURSKIT on Route 102.", "an outbreak")
isMirage = true
t.equal(statusOf(today(), "MIRAGE ISLAND"), "In sight!", "the island")
session.pokeNews = { [0] = { kind = 3, state = 2 }, { kind = 1, state = 1 } }
t.equal(statusOf(today(), "ROOFTOP SALE"), "On now", "a sale")
t.check(not rowOf(today(), "ENERGY GURU"), "one that has not come yet")
t.check(not rowOf(hoenn:list(1), "OUTBREAK"), "news are for today")
for _, shown in ipairs({ johto, hoenn }) do
  for _, event in ipairs(shown.events) do t.check(TodayIcons[event.icon], event.name .. " has a drawing") end
end

-- The trainers who want to fight again.
local wanted, can = { waiting = {}, asking = {}, fought = false }, false
local kanto = TodayBook.new(clock)
Kit.module("TodayRematches").addTo(kanto, "kanto", { canAny = function() return can end,
  ofToday = function() return wanted end, nameOf = function(_, person) return person.name end })
local function rematches() return rowOf(kanto:list(weekday), "REMATCHES") end
t.check(not rematches(), "nobody with a stronger team yet")
can = true
t.equal(rematches().status .. rematches().hint, "NobodySome trainers want one each day.", "nobody today")
wanted.asking[1] = { name = "BEN", place = "ROUTE 3" }
t.equal(rematches().hint, "Call BEN on the PHONE.", "one who will ask for it")
wanted.waiting[1] = { name = "MEGAN", place = "ROUTE 8" }
t.equal(rematches().status .. rematches().hint, "2 to fightMEGAN waits: ROUTE 8.", "and one who waits")
local inside = Kit.module("TodayWeek").new(kanto, weekday, 5)
t.check(inside:enter() and inside:chosenEvent().name == "MEGAN", "it opens, with who waits first")
inside:move(1)
t.equal(inside:chosenEvent().name .. inside:chosenEvent().status, "BENROUTE 3", "and where each one is")
t.check(not inside:enter() and inside:leave() and not inside:leave(), "and back")
inside:turn(1)
t.check(not inside:enter(), "on another day there is nothing inside")
wanted = { waiting = {}, asking = {}, fought = true }
t.check(rematches().done, "all of them were beaten")
t.check(TodayIcons[rematches().icon], "they have a drawing")

t.finish()
