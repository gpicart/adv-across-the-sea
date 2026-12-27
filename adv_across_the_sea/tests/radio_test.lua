-- The RADIO without the game: the pages of what is said, the dial and its
-- hours, and that Johto's programs tell what is there.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local RadioTalk, RadioDial = Kit.module("RadioTalk"), Kit.module("RadioDial")
local RadioJohto, WildNews, RadioStory = Kit.module("RadioJohto"), Kit.module("WildNews"), Kit.module("RadioStory")
local PlaceChart, OwnWilds, Johto = Kit.module("PlaceChart"), Kit.module("OwnWilds"), Kit.module("Johto")

-- The pages: here every letter is a pixel.
local function measure(text) return #text end
local function pages(sentences) return RadioTalk.pages(sentences, 10, measure) end
local cut = pages({ "one two three four five six", "end" })
t.equal(#cut, 3, "two lines a page, and a sentence begins one")
t.equal(table.concat(cut[1], "|") .. "/" .. table.concat(cut[2], "|"), "one two|three four/five six", "the lines")
t.equal(pages({ "extraordinary" })[1][1], "extraordinary", "a long word is not lost")

-- The dial.
local hour, rounds = 5, 0
local function program(name, from, to)
  return { name = name, from = from, to = to, picture = function() return name end, round = function()
    rounds = rounds + 1
    return { name, "bye" }
  end }
end
local stations = { { at = 4.5, programs = { program("early", 4, 10), program("later") } },
  { at = 7.5, programs = { program("night", 18, 24) } } }
local dial = RadioDial.new({ hour = function() return hour end, pages = pages, count = string.len })
dial:open("johto", stations)
t.equal(dial.program.name .. dial:revealed(), "early0", "what is on at five")
dial:hurry()
t.check(dial:isSaid() and dial.page == 1, "A shows the page whole")
dial:hurry()
t.equal(dial.page, 2, "and then goes on")
dial:tick(60)
t.equal(dial.page .. " " .. rounds, "1 2", "a program begins again by itself")
hour = 10
dial:next()
t.equal(dial.program.name, "later", "another begins at its hour")
t.check(dial:turn(1) and dial.program == nil, "a station with nothing on the air")
dial:tick(60)
dial:hurry()
hour = 18
dial:next()
t.equal(dial.program.name, "night", "until its program begins")
dial:open("kanto", {})
t.check(dial.program == nil and not dial:turn(1) and #dial:lines() == 0, "no station at all")
dial:hurry()
dial:open("johto", stations)
t.equal(dial:station().at, 7.5, "a region's dial stays where it was")
dial:turn(1)
t.equal(dial:station().at, 4.5, "round the dial")

-- Where the wild ones are: every road said has them, at every hour.
local chart = PlaceChart.new(Johto)
local roads = WildNews.roads(Johto.wilds, function(map)
  local place = chart:of(map)
  return place and place.name
end)
t.check(#roads > 15, "Johto's roads: " .. #roads)
local tables = {}
local own = setmetatable({ species = setmetatable({}, { __index = function(_, name) return name end }) }, OwnWilds)
for _, part in ipairs({ "morning", "day", "night" }) do
  for map, wild in pairs(Johto.wilds) do tables[map] = own:tableOf(wild, part) end
  local news, last = WildNews.new({ Encounters = { tableFor = function(map) return tables[map] end } }, roads), nil
  for _ = 1, 200 do
    local told, isThere = news:pick(), false
    for _, road in ipairs(roads) do
      for _, slot in ipairs(road.place == told.place and tables[road.map].land and tables[road.map].land.slots or {}) do
        isThere = isThere or slot.species == told.species
      end
    end
    if not isThere or told.place == last then t.check(false, told.species .. " on " .. told.place .. ", " .. part) end
    last = told.place
  end
end
t.check(WildNews.new({ Encounters = { tableFor = function() end } }, roads):pick() == nil, "nobody anywhere")

-- What is on in Johto.
local caught, isTaken = {}, false
local wilds = { pick = function() return { species = 1, place = "on ROUTE 35" } end }
local tower = { written = function() return "04217" end, password = function() return "HONEY", "a sweet one" end }
local map, isEmpty, RadioSignals = "JO_VIOLET_CITY", false, Kit.module("RadioSignals")
local list = RadioJohto.stations({ lucky = tower, buena = tower, wilds = wilds,
  random = function() return 1 end, name = function() return "YANMA" end, entry = function() return "It sees." end,
  caught = function() return caught end, isTaken = function() return isTaken end, rocket = { front = 1 },
  signal = RadioSignals.new({ map = function() return map end, songs = { MUS_SEALED_CHAMBER = 7 },
    isHideoutEmpty = function() return isEmpty end }) })
dial = RadioDial.new({ hour = function() return hour end, count = string.len,
  pages = function(words) return words end })
hour = 9
dial:open("johto", list())
t.check(dial.pages[1]:find("nobody") and dial.picture.file == "oak", "the POKéDEX SHOW with an empty POKéDEX")
caught = { 193 }
dial:open("johto", list())
t.equal(dial.pages[1] .. dial.picture.mon, "Today's POKéMON is YANMA!193", "and with one in it")
hour = 15
dial:open("johto", list())
t.equal(dial.pages[3], "OAK: YANMA has been seen on ROUTE 35.", "PROF. OAK tells what there is")
dial:turn(1)
t.equal(dial.pages[3], "Once more! That's 0 4 2 1 7!", "the LUCKY NUMBER, a digit at a time")
dial:turn(1)
t.check(dial.pages[1]:find("only a tape"), "BUENA is not there by day")
hour = 18
dial:next()
t.equal(dial.pages[3], "Are you ready? It's… HONEY!", "and at 18 she says the PASSWORD")
dial:turn(1)
hour = 15
isTaken = true
dial:open("johto", list())
t.equal(dial.program.name, "TEAM ROCKET", "TEAM ROCKET on the air")
for _, station in ipairs(list()) do t.equal(station.programs[1].name, "TEAM ROCKET", "also on " .. station.at) end

-- Who gives it in the other regions: right after what the game gives there.
local RadioGivers = Kit.module("RadioGivers")
local key, scripts, texts = RadioGivers.scripts(RadioGivers.LIST[1], 77)
local bundle = { events = { LAB = { objects = { { scriptKey = "oak" } } }, TOWN = {} }, scripts = {
  oak = { { op = "goto", target = "dex", [1] = "dex" } },
  dex = { { op = "setflag", [1] = 5 }, { op = "special", [1] = 9 }, { op = "setvar", [1] = 1, [2] = 1 },
    { op = "loadword", value = "text" }, { op = "end" } },
  other = { { op = "setflag", [1] = 5 } } } }
t.equal(RadioGivers.insert(bundle, "LAB", 5, key), 1, "the scene that sets the flag")
t.equal(bundle.scripts.dex[4].target, "radio:kanto", "once all of it is written down")
t.equal(#bundle.scripts.other, 1, "and no other place")
t.equal(RadioGivers.insert(bundle, "TOWN", 5, key), 0, "nobody there")
for _, row in ipairs(RadioGivers.LIST) do
  local _, rows, words = RadioGivers.scripts(row, 77)
  for _, steps in pairs(rows) do
    for _, one in ipairs(steps) do
      if one.op == "loadword" then t.check(words[one.value], one.value .. " is written") end
    end
  end
  for name, said in pairs(words) do
    for line in (said:gsub("\\p", "\n") .. "\n"):gmatch("(.-)\n") do t.check(#line <= 40, name .. ": " .. line) end
  end
end
t.check(scripts[key .. ":held"] and texts[key .. ":has"], "whoever has one is told of the stations")

-- The questions that give it.
local function ends(steps, answers)
  for _, step in ipairs(steps) do
    if step[1] == "set" then return step[2] end
    local isYes = step[1] == "ask" and table.remove(answers, 1) or step[1] == "ifSet" and step[2] == "RADIO_ROCKETS_OFF"
    local found = (step.yes or step.no) and ends(isYes and step.yes or step.no or {}, answers)
    if found then return found end
  end
end
t.equal(ends(RadioStory.QUIZ, { true, true, false, true }), "RADIO_GIVEN", "yes, no, yes")
t.equal(ends(RadioStory.QUIZ, { true, true, true, true }), nil, "a wrong answer gives nothing")
t.equal(ends(RadioStory.QUIZ, { true, true, false, false }), nil, "nor the last one")

-- The odd signals.
for _, place in ipairs({ "JO_MAHOGANY_TOWN", "JO_ROUTE_43_GATE", "JO_LAKE_OF_RAGE", "JO_ROCKET_HIDEOUT_B1F" }) do
  map = place
  t.equal(list()[2].programs[1].name, "?????", "an odd signal in " .. place)
end
t.check(table.concat(list()[1].programs[1].round()):find("machine"), "stronger near the machine")
isEmpty = true
t.equal(list()[1].programs[1].name, "TEAM ROCKET", "it ends with the hideout")
map, isTaken = "JO_RUINS_OF_ALPH", false
local odd = list()[3].programs[1]
t.equal(odd.songs()[1].id .. odd.calls, "7unown", "the one of the ruins is always there")
t.equal(list()[1].programs[1], odd, "the same on every station")

t.finish()
