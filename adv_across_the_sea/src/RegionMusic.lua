-- A region's music.  Emerald's own import has nearly every song of
-- FireRed's under other names: on a region's map its versions are played.
local RegionRanges = require((...):gsub("[^.]+$", "") .. "RegionRanges")

local RegionMusic = {}

-- Songs a battle starts and ends with.
local function wrapBattle(numbers, profile, here)
  for _, name in ipairs({ "battleSong", "victorySong" }) do
    local own = profile[name]
    profile[name] = function(p, info, ...)
      local song = own(p, info, ...)
      if here() and not (info and (info.link or info.frontier)) then return numbers:regional(song) end
      return song
    end
  end
end

-- The bird, beast or other legend of the region that is met has its own.
local function wrapLegends(region, songs, bridge, here)
  local own = bridge.start
  function bridge.start(mod, game, foe, opts, ...)
    local name = foe and region.legendSongs[tonumber(foe.species)]
    if name and opts and opts.wild and not opts.song and here() then opts.song = songs[name] end
    return own(mod, game, foe, opts, ...)
  end
end

-- What a trainer's eyes start.
local function wrapEncounter(region, songs, sight, trainers)
  local own = sight.encounterMusic
  function sight.encounterMusic(trainer)
    if not RegionRanges.owns(region, "trainers", trainer) then return own(trainer) end
    local row = trainers.get(tonumber(trainer))
    local code = row and row.encounterMusic % 128 or 0
    return songs[region.encounterSongs[code] or region.encounterSongs[0]]
  end
end

-- Emerald's rules for the song of a map name Hoenn's songs for the water and
-- the bicycle.
local function wrapRides(numbers, audio, policy, here)
  local live, songs = policy.live, audio.songs
  local function regional(list)
    return setmetatable({
      MUS_SURF = numbers:regional(list.MUS_SURF), MUS_CYCLING = numbers:regional(list.MUS_CYCLING),
    }, { __index = list })
  end
  function policy.live(...)
    local state = live(...)
    if here() then state.songs = regional(state.songs) end
    return state
  end
  function audio.songs(...)
    local list = songs(...)
    return here() and regional(list) or list
  end
end

-- A warp waits, on a black screen, for the old map's song to fade out, which
-- takes longer than the screen's own fade: here both take the same.
local SCREEN_FADE = 1 -- frames a step, as the screen's (Warp)
local function shortenFade(policy)
  function policy.mapMusicFadeoutSpeed() return SCREEN_FADE end
end

-- `here()`: is the map being walked the region's?
function RegionMusic.install(region, numbers, engine, here)
  local songs = numbers.to.songs.byName
  wrapBattle(numbers, engine.BattleProfile, here)
  wrapLegends(region, songs, engine.BattleBridge, here)
  wrapEncounter(region, songs, engine.TrainerSight, engine.Trainers)
  wrapRides(numbers, engine.Audio, engine.AudioPolicy, here)
  shortenFade(engine.AudioPolicy)
end

-- The same songs on the maps of a region that is read from no game: those of
-- `host`, whose people walk there too.
function RegionMusic.lend(region, host, numbers, engine, here)
  local songs = numbers.to.songs.byName
  wrapBattle(numbers, engine.BattleProfile, here)
  wrapEncounter({ trainers = region.trainers, encounterSongs = host.encounterSongs }, songs, engine.TrainerSight,
    engine.Trainers)
  wrapRides(numbers, engine.Audio, engine.AudioPolicy, here)
end

return RegionMusic
