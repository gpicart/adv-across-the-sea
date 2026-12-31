-- The programs of music that every region has: CHILL MUSIC, BATTLE MUSIC, and
-- one with a march, for more wild POKéMON, and a lullaby, for fewer
-- (src/RadioMusic.lua plays them).
local folder = (...):gsub("[^.]+$", "")
local RadioSongs = require(folder .. "RadioSongs")

local RadioStations = {}

local MORE, FEWER = 2, 0.5

-- `numbers`: the songs by name.  One that not every game has may be missing.
local function named(list, numbers)
  local out = {}
  for _, song in ipairs(list) do
    local id = numbers[song.song]
    assert(id or song.crystalOnly, song.song)
    if id then out[#out + 1] = { id = id, name = song.name } end
  end
  return out
end

local function none() end

-- `region`: its id and its name, as in "Songs of KANTO".
function RadioStations.chill(region, name, numbers)
  local songs = named(RadioSongs[region].chill, numbers)
  return { name = "CHILL MUSIC", host = "Songs of " .. name, songs = function() return songs end, picture = none }
end

function RadioStations.battle(region, name, numbers)
  local songs = named(RadioSongs[region].battle, numbers)
  return { name = "BATTLE MUSIC", host = "Songs of " .. name, isBattle = true, picture = none,
    songs = function() return songs end }
end

-- The two of a program whose song depends on the day or the hour: the march
-- and the lullaby.  `about`: name, host, and picture or nil.
function RadioStations.marchAndLullaby(region, numbers, about)
  local function program(kind, rate, note)
    local songs = named({ RadioSongs[region][kind] }, numbers)
    return { name = about.name, host = about.host, rate = rate, note = note, songs = function() return songs end,
      picture = function() return about.picture end }
  end
  return program("march", MORE, "More wild POKéMON!"), program("lullaby", FEWER, "Fewer wild POKéMON!")
end

return RadioStations
