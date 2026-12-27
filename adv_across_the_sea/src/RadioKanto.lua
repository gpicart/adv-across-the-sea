-- What is on the air in Kanto: the SAFARI REPORT, BILL's WHO'S THAT POKéMON?
-- (src/RadioQuiz.lua), PLACES AND PEOPLE (src/LilysNotes.lua) and three of
-- music (src/RadioStations.lua).
local folder = (...):gsub("[^.]+$", "")
local LilysNotes = require(folder .. "LilysNotes")
local RadioStations = require(folder .. "RadioStations")

local RadioKanto = {}

local SAFARI, CHILL, QUIZ, BATTLE, PLACES, SING = 6.0, 9.0, 12.5, 14.5, 16.5, 18.5
local REPORTS, NOTES = 3, 3 -- how many each one tells before beginning again
local WARDEN, LILY = 145, 146 -- their pictures, among FireRed's
local FERN = 27 -- among Emerald's
local CLEFAIRY = 35
local BILL, COTTAGE = 73, "FR_ROUTE_25_SEA_COTTAGE" -- his picture on the map

local REMARKS = { "Tread softly there!", "Keep your BALLS ready!", "Give it some BAIT!", "It's a quick one!",
  "What a fine sight!", "Don't throw a ROCK at it!", "I almost fell off my chair!", "Hurry, hurry!" }
local MUMBLES = { "Hif fuff hefifoo!", "Ah howhee ho hoo!", "Hoo hah heff!", "Ho hihhihh!" }

-- The roads of Kanto and the SAFARI ZONE, for src/WildNews.lua.
function RadioKanto.roads()
  local out = {}
  for number = 1, 25 do out[number] = { map = "FR_ROUTE_" .. number, place = "on ROUTE " .. number } end
  for _, part in ipairs({ "CENTER", "EAST", "NORTH", "WEST" }) do
    out[#out + 1] = { map = "FR_SAFARI_ZONE_" .. part, place = "in the SAFARI ZONE" }
  end
  return out
end

-- Without his GOLD TEETH nobody understands him, and a helper repeats it.
local function told(own, hasTeeth, mon, place)
  if hasTeeth then
    return ("WARDEN: My helpers saw %s %s."):format(mon, place), "WARDEN: " .. REMARKS[own.random(#REMARKS)]
  end
  return "WARDEN: " .. MUMBLES[own.random(#MUMBLES)], ("HELPER: He means %s, %s!"):format(mon, place)
end

local SAFARI_WORDS = {
  [true] = { first = { "WARDEN: Good day! This is the SAFARI REPORT!" },
    last = "WARDEN: That's all! I have my teeth in, so I'm going to have lunch!" },
  [false] = { first = { "WARDEN: Hif if fuh hahahi hehoh!", "HELPER: This is the SAFARI REPORT, he says." },
    last = "HELPER: The WARDEN has lost his GOLD TEETH in the SAFARI ZONE. Please look for them!" },
}

-- `own`: wilds (src/WildNews.lua), name(species), random(n), hasTeeth(),
-- fronts, where the pictures of FireRed begin.
function RadioKanto.safariReport(own)
  local function round()
    local hasTeeth = own.hasTeeth()
    local words = SAFARI_WORDS[hasTeeth]
    local out = { unpack(words.first) }
    for _ = 1, REPORTS do
      local news = own.wilds:pick()
      if news then out[#out + 1], out[#out + 2] = told(own, hasTeeth, own.name(news.species), news.place) end
    end
    out[#out + 1] = words.last
    return out
  end
  return { name = "SAFARI REPORT", host = "With the WARDEN", round = round,
    picture = function() return { front = own.fronts + WARDEN } end }
end

-- BILL before the player has met him, still inside his own machine.
local function billInTrouble()
  return { name = "WHO'S THAT POKéMON?", host = "With BILL", picture = function() return { mon = CLEFAIRY } end,
    round = function()
      return { "BILL: Hiya! I'm a POKéMON… No, I'm not! I'm BILL!", "BILL: One of my machines went wrong!",
        "BILL: There's no show until somebody comes and helps me. My cottage is on ROUTE 25!" }
    end }
end

-- `own`: quiz (src/RadioQuiz.lua) and hasMetBill().
function RadioKanto.whosThat(own)
  local quiz, trouble, seen = own.quiz, billInTrouble(), nil
  local cottage = { home = COTTAGE, sprite = own.fronts + BILL, facing = "down", width = 68, height = 57 }
  local show = { name = trouble.name, host = trouble.host }
  function show.round()
    seen = nil
    if quiz:isDone() then
      return { "BILL: That's all for today, folks!", "BILL: Tomorrow I'll have another cry for you." }
    end
    return { "BILL: This is WHO'S THAT POKéMON?, from my cottage!", "BILL: Listen to this cry!" }
  end
  function show.picture() return seen or cottage end
  function show.ask()
    if quiz:isDone() then return end
    return { names = quiz:names(), cry = function() quiz:cry() end, answer = function(choice)
      local species, words = quiz:answer(choice)
      seen = { mon = species }
      return words
    end }
  end
  return function() return own.hasMetBill() and show or trouble end
end

-- `own`: badges(), isChampion(), player(), the name of who is playing.
function RadioKanto.placesAndPeople(own)
  local last = 0
  local function round()
    local notes = LilysNotes.known(own.badges(), own.isChampion())
    local out = { "LILY: PLACES AND PEOPLE! Brought to you by me, LILY!" }
    for _ = 1, math.min(NOTES, #notes) do
      last = last % #notes + 1
      for _, words in ipairs(notes[last]) do out[#out + 1] = (words:gsub("{PLAYER}", own.player())) end
    end
    out[#out + 1] = "LILY: Who will be next? Maybe you!"
    return out
  end
  last = own.random(LilysNotes.count()) -- not always from the same one
  return { name = "PLACES AND PEOPLE", host = "With LILY", round = round,
    picture = function() return { front = own.fronts + LILY } end }
end

-- The march on MONDAY, WEDNESDAY and FRIDAY, and the lullaby on the others.
-- `own`: songs, the engine's numbers by name; weekday(), 1 is Sunday.
function RadioKanto.singAlong(own)
  local march, lullaby = RadioStations.marchAndLullaby("kanto", own.songs,
    { name = "LET'S ALL SING!", host = "With FERN", picture = { front = FERN } })
  return function() return own.weekday() % 2 == 0 and march or lullaby end
end

-- `own`: as the four above ask.
function RadioKanto.stations(own)
  local whosThat, sing = RadioKanto.whosThat(own), RadioKanto.singAlong(own)
  local chill = RadioStations.chill("kanto", "KANTO", own.songs)
  local battle = RadioStations.battle("kanto", "KANTO", own.songs)
  local safari, places = RadioKanto.safariReport(own), RadioKanto.placesAndPeople(own)
  return function()
    return { { at = SAFARI, programs = { safari } }, { at = CHILL, programs = { chill } },
      { at = QUIZ, programs = { whosThat() } }, { at = BATTLE, programs = { battle } },
      { at = PLACES, programs = { places } }, { at = SING, programs = { sing() } } }
  end
end

RadioKanto.WORDS = { REMARKS, MUMBLES } -- for the suites

return RadioKanto
