-- What is on the air in Hoenn: GABBY and TY's HOENN ON AIR
-- (src/HoennNews.lua), PROF. BIRCH's FIELD NOTES, CONTEST HOUR
-- (src/ContestHour.lua) and three of music (src/RadioStations.lua).
local RadioStations = require((...):gsub("[^.]+$", "") .. "RadioStations")

local RadioHoenn = {}

local NEWS, NOTES, CHILL, CONTESTS, SOUND, BATTLE = 5.5, 9.0, 11.5, 14.0, 17.0, 19.5
local DAWN, DUSK = 6, 18
local SEEN = 3 -- how many POKéMON PROF. BIRCH tells of before he begins again
local GABBY_AND_TY, LADY = 17, 22 -- their pictures, among Emerald's
local FIRST, LAST = 101, 134 -- Hoenn's roads

-- What happens to PROF. BIRCH while he watches one.
local TROUBLES = { "It's looking at me… It's coming this way! Aaah!", "It's asleep. I'll go closer… It's NOT asleep!",
  "It has taken my sandwich!", "I'm up a tree. I'll be fine. I think.", "It likes me! Ow! It likes to bite me!",
  "It ran away with my pencil!", "Shh! I'm in the grass with it.", "There's another one behind me, isn't there?" }

function RadioHoenn.roads()
  local out = {}
  for number = FIRST, LAST do
    out[#out + 1] = { map = "EM_ROUTE" .. number, place = "on ROUTE " .. number }
  end
  out[#out + 1] = { map = "EM_PETALBURG_WOODS", place = "in PETALBURG WOODS" }
  for _, part in ipairs({ "NORTH", "SOUTH", "NORTHWEST", "SOUTHWEST" }) do
    out[#out + 1] = { map = "EM_SAFARI_ZONE_" .. part, place = "in the SAFARI ZONE" }
  end
  return out
end

-- `own`: news (src/HoennNews.lua), badges(), isChampion() and player().
function RadioHoenn.onAir(own)
  local function round()
    local out = { "GABBY: This is HOENN ON AIR!", "GABBY: I'm GABBY, and TY has the camera!",
      "TY: It's the RADIO, GABBY. Nobody can see it." }
    for _, words in ipairs(own.news:all(own)) do out[#out + 1] = words end
    out[#out + 1] = "GABBY: That's all! If you see us on the road, let's have a battle!"
    return out
  end
  return { name = "HOENN ON AIR", host = "With GABBY and TY", round = round,
    picture = function() return { front = GABBY_AND_TY } end }
end

-- `own`: wilds (src/WildNews.lua), name(species), random(n).
function RadioHoenn.fieldNotes(own)
  local function round()
    local out = { "BIRCH: Huff, puff… Hello! These are my FIELD NOTES." }
    for _ = 1, SEEN do
      local news = own.wilds:pick()
      if news then
        out[#out + 1] = ("BIRCH: I can see %s %s!"):format(own.name(news.species), news.place)
        out[#out + 1] = "BIRCH: " .. TROUBLES[own.random(#TROUBLES)]
      end
    end
    out[#out + 1] = "BIRCH: If you find my BAG in the grass, please keep it for me!"
    return out
  end
  return { name = "FIELD NOTES", host = "With PROF. BIRCH", round = round,
    picture = function() return { file = "birch" } end }
end

-- `contest`: src/ContestHour.lua's.
function RadioHoenn.contestHour(contest)
  return { name = "CONTEST HOUR", host = "With the CONTEST LADY", round = function() return contest:round() end,
    picture = function() return { front = LADY } end }
end

-- The march by day and the lullaby by night.
local function hoennSound(songs)
  local march, lullaby = RadioStations.marchAndLullaby("hoenn", songs,
    { name = "HOENN SOUND", host = "By day and by night" })
  march.from, march.to = DAWN, DUSK
  return { march, lullaby }
end

-- `own`: as the three above ask, contest, and songs, the engine's numbers by
-- name.
function RadioHoenn.stations(own)
  local list = { { at = NEWS, programs = { RadioHoenn.onAir(own) } },
    { at = NOTES, programs = { RadioHoenn.fieldNotes(own) } },
    { at = CHILL, programs = { RadioStations.chill("hoenn", "HOENN", own.songs) } },
    { at = CONTESTS, programs = { RadioHoenn.contestHour(own.contest) } },
    { at = SOUND, programs = hoennSound(own.songs) },
    { at = BATTLE, programs = { RadioStations.battle("hoenn", "HOENN", own.songs) } } }
  return function() return list end
end

RadioHoenn.WORDS = { TROUBLES } -- for the suites

return RadioHoenn
