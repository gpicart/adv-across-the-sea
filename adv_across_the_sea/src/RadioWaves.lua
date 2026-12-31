-- Has the engine play the RADIO's music (src/RadioMusic.lua) wherever it would
-- play a map's: through doors, from a road to the next, on the BICYCLE and
-- over the water.  Battles, scenes and the places where the story wants
-- silence keep their own.
local RadioWaves = {}

local FADE = 4 -- as the engine counts it, sixteen frames each
local TURNS, FRAMES, LONGEST = 2, 59.7275, 600 -- of a song; frames a second; seconds

-- What the engine starts by itself when the player gets on or in.
local RIDES = { "MUS_SURF", "MUS_CYCLING", "MUS_RG_SURF", "MUS_RG_CYCLING", "MUS_UNDERWATER" }
local CRYSTAL_RIDES = { "Surf", "Bicycle" } -- what Johto has instead

local function wrapPlaces(policy, songs, music)
  local own = {}
  for _, name in ipairs({ "currLocationDefaultMusic", "warpDestinationMusic", "specialMapMusic",
    "transitionMapMusic" }) do own[name] = policy[name] end
  local function instead(name)
    policy[name] = function(...)
      local song, ours = own[name](...), music:song()
      local isQuiet = song == songs.MUS_NONE or song == songs.MUS_ABNORMAL_WEATHER
      return ours and not isQuiet and ours or song
    end
  end
  instead("currLocationDefaultMusic")
  instead("warpDestinationMusic")
  function policy.specialMapMusic(ctx)
    local ours, saved = music:song(), tonumber(ctx.savedMusic) or 0
    local isScene = saved ~= 0 and not music.rides[saved]
    if not ours or isScene or policy.currLocationDefaultMusic(ctx) ~= ours then return own.specialMapMusic(ctx) end
    return ours
  end
  function policy.transitionMapMusic(ctx, there)
    if not music:song() then return own.transitionMapMusic(ctx, there) end
    local song = policy.warpDestinationMusic(ctx, there)
    if song == ctx.currentMusic or ctx.flag("FLAG_DONT_TRANSITION_MUSIC") then return nil end
    return { song = song, fadeOut = 2 * FADE }
  end
end

local function wrapRides(audio, music)
  local changeTo, playMap = audio.changeMusicTo, audio.playMapSong
  function audio.changeMusicTo(id)
    if music:song() and music.rides[audio.resolveSong(id)] then return true end
    return changeTo(id)
  end
  function audio.playMapSong(id, ...)
    if music:song() and music.rides[audio.resolveSong(id)] then return true end
    return playMap(id, ...)
  end
end

-- How long a song takes to go round two times: its notes are gone through
-- without a sound.
function RadioWaves.length(audio, player, sequencer, id)
  local song = audio.isReady() and player.loadSongBin(audio._pack, audio._cache, id)
  if not song then return end
  local at, frames = sequencer.newPlayer(song), 0
  local function isRound()
    for _, track in ipairs(at.tracks) do
      if not track.done and (track.loopCount or 0) < TURNS then return false end
    end
    return true
  end
  while not isRound() and frames < LONGEST * FRAMES do
    sequencer.update(at, 1)
    frames = frames + 1
  end
  return frames / FRAMES
end

-- What src/RadioMusic.lua asks of the engine; here() and random are added.
function RadioWaves.player(engine)
  local audio, lengths = engine.Audio, {}
  -- The RADIO's song or, where it can't be heard, the one that should.
  local function play() audio.fadeOutAndPlay(audio.specialMapSong() or 0, FADE) end
  return {
    play = play, restore = play,
    heard = function() return audio.currentMapMusic() end,
    length = function(id)
      lengths[id] = lengths[id] or RadioWaves.length(audio, engine.M4aPlayer, engine.M4aSeq, id)
      return lengths[id]
    end,
  }
end

-- `songs`: the engine's numbers by name; `crystal`: src/GscMusic.lua's, or nil.
function RadioWaves.install(engine, music, songs, crystal)
  music.rides = {}
  for _, name in ipairs(RIDES) do music.rides[songs[name] or 0] = true end
  for _, name in ipairs(crystal and CRYSTAL_RIDES or {}) do music.rides[crystal[name] or 0] = true end
  wrapPlaces(engine.AudioPolicy, songs, music)
  wrapRides(engine.Audio, music)
  local update = engine.Audio.update
  function engine.Audio.update(dt)
    music:tick(dt or 1 / 60)
    return update(dt)
  end
end

-- The march and the lullaby.  The rules are the game's that is played, which
-- is known once it is there.
function RadioWaves.installRate(rules, music)
  local own = rules.encounterRate
  function rules.encounterRate(rate, ...) return own((tonumber(rate) or 0) * music:rate(), ...) end
end

return RadioWaves
