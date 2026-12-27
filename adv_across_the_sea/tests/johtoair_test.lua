-- Johto's RADIO without the game: its programs tell what is there, the
-- questions that give one, and the odd signals.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local RadioDial, RadioStory = Kit.module("RadioDial"), Kit.module("RadioStory")
local RadioJohto, WildNews = Kit.module("RadioJohto"), Kit.module("WildNews")
local PlaceChart, OwnWilds, Johto = Kit.module("PlaceChart"), Kit.module("OwnWilds"), Kit.module("Johto")
local hour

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
local weekday = 1 -- SUNDAY
local named = setmetatable({}, { __index = function(_, name) return name end })
local function stations(crystal) return RadioJohto.stations({ lucky = tower, buena = tower, wilds = wilds,
  random = function() return 1 end, name = function() return "YANMA" end, entry = function() return "It sees." end,
  weekday = function() return weekday end, songs = named, crystal = crystal, fronts = 10000,
  caught = function() return caught end, isTaken = function() return isTaken end, rocket = { front = 1 },
  signal = RadioSignals.new({ map = function() return map end, songs = { MUS_SEALED_CHAMBER = 7 },
    isHideoutEmpty = function() return isEmpty end }) }) end
local list = stations()
local dial = RadioDial.new({ hour = function() return hour end, count = string.len,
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
t.equal(dial.program.host, "With BEN", "BEN after them")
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

isTaken = false

-- Its music.
local function program(at, crystal) return stations(crystal)()[at].programs[1] end
t.equal(program(2).rate, 2, "BEN's march on SUNDAY")
weekday = 2
t.equal(program(2).rate, 0.5, "and his lullaby on MONDAY")
local gold = setmetatable({ SuicuneBattle = false }, { __index = named })
t.equal(#program(6, named).songs() - #program(6, gold).songs(), 1, "Gold has no song for SUICUNE")
t.equal(program(2, named).songs()[1].id, "PokemonLullaby", "with Crystal the songs are Crystal's")
t.check(program(5).songs()[1].id:find("^MUS_"), "and without it, the game's")

isTaken = true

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
