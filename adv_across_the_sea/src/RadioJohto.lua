-- What is on the air in Johto, from Goldenrod City's RADIO TOWER, and what
-- TEAM ROCKET says on every station while the TOWER is theirs.  Where there is
-- an odd signal (src/RadioSignals.lua) nothing else is heard.
local RadioStations = require((...):gsub("[^.]+$", "") .. "RadioStations")

local RadioJohto = {}

local TALK, BENS, LUCKY, BUENA, CHILL, BATTLE = 4.5, 7.5, 8.5, 10.5, 14.5, 17
local BEN = 101 -- his picture, among FireRed's
local MORNING, DAY, EVENING, MIDNIGHT = 4, 10, 18, 24
local REED, BUENAS = 35, 22 -- their pictures, among Emerald's

-- What MARY says of a POKéMON, two at a time.
local MARY = { "So cute!", "So quick!", "I'd run away!", "I'd hug it!", "What a face!", "I want one!",
  "Mine bites.", "My brother has two!", "It snores, you know.", "I dream of it!" }

local OPENING = { "MARY: PROF. OAK's POKéMON TALK!", "MARY: With me, MARY, and the one and only PROF. OAK!" }

local ROCKETS = { "Ahem! We are TEAM ROCKET!", "After three years of getting ready, we have risen again!",
  "GIOVANNI! Can you hear us? We did it!", "Where is our boss? Is he listening?" }

-- { species, place } in words; `name(species)` is the game's.
local function told(news, name, random)
  local mon = name(news.species)
  return { ("OAK: %s has been seen %s."):format(mon, news.place),
    ("MARY: %s! %s"):format(mon, MARY[random(#MARY)]) }
end

local function add(out, more)
  for _, words in ipairs(more) do out[#out + 1] = words end
end

-- `own`: wilds (src/WildNews.lua), name(species), random(n).
function RadioJohto.oaksTalk(own)
  local function round()
    local out = { unpack(OPENING) }
    for _ = 1, 3 do
      local news = own.wilds:pick()
      if news then add(out, told(news, own.name, own.random)) end
    end
    out[#out + 1] = "MARY: Don't go away! There's more after this!"
    return out
  end
  return { name = "OAK's POKéMON TALK", host = "PROF. OAK and MARY", round = round,
    picture = function() return { file = "oak" } end }
end

-- `own`: caught(), the numbers of those in the POKéDEX, name(species),
-- entry(species), random(n).
function RadioJohto.pokedexShow(own)
  local species
  local function round()
    local caught = own.caught()
    species = #caught > 0 and caught[own.random(#caught)] or nil
    if not species then return { "Today we have nobody to talk about.", "Catch a POKéMON, and tune in tomorrow!" } end
    return { ("Today's POKéMON is %s!"):format(own.name(species)), own.entry(species) }
  end
  return { name = "POKéDEX SHOW", host = "From 4 to 10", from = MORNING, to = DAY, round = round,
    picture = function() return species and { mon = species } or { file = "oak" } end }
end

-- `lucky`: src/LuckyNumber.lua's.
function RadioJohto.luckyShow(lucky)
  local function round()
    local number = lucky:written()
    return { "REED: It's time for the LUCKY NUMBER SHOW!", ("This week's number is %s!"):format(number),
      ("Once more! That's %s!"):format(number:gsub("%d", "%0 "):sub(1, -2)),
      "Look at the ID No. of all your POKéMON, those in the BOXES too.",
      "Are the last digits the same? Then come to the RADIO TOWER, on the first floor!",
      "There's a new number every Friday. Good luck!" }
  end
  return { name = "LUCKY NUMBER SHOW", host = "With REED", round = round,
    picture = function() return { front = REED } end }
end

-- The evenings of 10.5, and what is heard there by day.  `buena`:
-- src/BuenaShow.lua's.
function RadioJohto.buenasShow(buena)
  local function picture() return { front = BUENAS } end
  local function round()
    local word, about = buena:password()
    return { "BUENA: Hi, everybody! It's me, BUENA!", ("Tonight's PASSWORD is %s!"):format(about),
      ("Are you ready? It's… %s!"):format(word), ("Don't forget it! %s!"):format(word),
      "Come and tell me in the RADIO TOWER, before 18 tomorrow!" }
  end
  return { name = "BUENA's PASSWORD", host = "From 18 to 24", from = EVENING, to = MIDNIGHT, round = round,
    picture = picture },
    { name = "BUENA's PASSWORD", host = "From 18 to 24", picture = picture, round = function()
      return { "BUENA: You're early! This is only a tape.", "The PASSWORD is on the air from 18 to 24." }
    end }
end

-- Crystal's songs if they are there, or the ones that Johto has without them:
-- which list of src/RadioSongs.lua, and its numbers.
local function songsOf(own)
  if own.crystal then return "johto", own.crystal end
  return "johtoLent", own.songs
end

-- BEN's march on SUNDAY, TUESDAY, THURSDAY and SATURDAY, and his lullaby on
-- the others.  `own`: songs, the engine's by name; crystal, src/GscMusic.lua's
-- or nil; weekday(), 1 on SUNDAY; fronts, where FireRed's pictures begin.
function RadioJohto.bensMusic(own)
  local list, numbers = songsOf(own)
  local march, lullaby = RadioStations.marchAndLullaby(list, numbers,
    { name = "POKéMON MUSIC", host = "With BEN", picture = { front = own.fronts + BEN } })
  return function() return own.weekday() % 2 == 1 and march or lullaby end
end

function RadioJohto.takeover(picture)
  return { name = "TEAM ROCKET", host = "On every station", round = function() return ROCKETS end,
    picture = function() return picture end }
end

-- `own`: as those above ask, with isTaken() and rocket, the picture of who
-- speaks for TEAM ROCKET; lucky and buena; signal(), the odd one that covers
-- the others here, or nil.
local function always(own)
  local show, talk = RadioJohto.pokedexShow(own), RadioJohto.oaksTalk(own)
  local list, numbers = songsOf(own)
  local chill, battle = RadioStations.chill(list, "JOHTO", numbers), RadioStations.battle(list, "JOHTO", numbers)
  local ben, lucky = RadioJohto.bensMusic(own), RadioJohto.luckyShow(own.lucky)
  local buenas = { RadioJohto.buenasShow(own.buena) }
  return function()
    return { { at = TALK, programs = { show, talk } }, { at = BENS, programs = { ben() } },
      { at = LUCKY, programs = { lucky } }, { at = BUENA, programs = buenas },
      { at = CHILL, programs = { chill } }, { at = BATTLE, programs = { battle } } }
  end
end

function RadioJohto.stations(own)
  local stations, rockets = always(own), RadioJohto.takeover(own.rocket)
  return function()
    local list, program = stations(), own.signal() or own.isTaken() and rockets
    for _, station in ipairs(program and list or {}) do station.programs = { program } end
    return list
  end
end

RadioJohto.WORDS = { MARY, OPENING, ROCKETS } -- for the suites

return RadioJohto
