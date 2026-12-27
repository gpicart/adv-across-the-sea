-- What is on the air in Johto, from Goldenrod City's RADIO TOWER, and what
-- TEAM ROCKET says on every station while the TOWER is theirs.
local RadioJohto = {}

local TALK = 4.5
local MORNING, DAY = 4, 10

-- What MARY says of a POKéMON, two at a time.
local MARY = { "So cute!", "So quick!", "I'd run away!", "I'd hug it!", "What a face!", "I want one!",
  "Mine bites.", "My brother has two!", "It snores, you know.", "I dream of it!" }

local OPENING = { "MARY: PROF. OAK's POKéMON TALK!", "MARY: With me, MARY, and the one and only PROF. OAK!" }

local ROCKETS = { "Ahem! We are TEAM ROCKET!", "After three years of getting ready, we have risen again!",
  "GIOVANNI! Can you hear us? We did it!", "Where is our boss? Is he listening?" }

-- { species, place } in words; `name(species)` is the game's.
local function told(news, name, random)
  local mon = name(news.species)
  return { ("OAK: %s has been seen on %s."):format(mon, news.place),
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

function RadioJohto.takeover(picture)
  return { name = "TEAM ROCKET", host = "On every station", round = function() return ROCKETS end,
    picture = function() return picture end }
end

-- `own`: as the two above ask, with isTaken() and rocket, the picture of who
-- speaks for TEAM ROCKET.
function RadioJohto.stations(own)
  local show, talk, rockets = RadioJohto.pokedexShow(own), RadioJohto.oaksTalk(own), RadioJohto.takeover(own.rocket)
  local list, taken = { { at = TALK, programs = { show, talk } } }, {}
  for i, station in ipairs(list) do taken[i] = { at = station.at, programs = { rockets } } end
  return function() return own.isTaken() and taken or list end
end

RadioJohto.WORDS = { MARY, OPENING, ROCKETS } -- for the suites

return RadioJohto
