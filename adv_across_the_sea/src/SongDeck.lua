-- Songs of our own among the game's.  They are notes only (SongNotes.lua): the
-- instruments are the ones of the player's own game, by the number of the
-- voice group and the place in it, or one of the four channels of the sound
-- chip, which need no recording.
--
-- The engine plays its songs in a thread that reads them from the game's
-- import, where these are not.  So these are played here, a piece at a time,
-- and handed to the engine the way that thread does it: from there on the
-- volume, the fades and the pauses are the engine's.
local SongBytes = require((...):gsub("[^.]+$", "") .. "SongBytes")

local SongDeck = {}
SongDeck.__index = SongDeck

local GROUPS = 90000 -- the voice groups of these songs, by the song's number
local REVERB = 178 -- as nearly every song of the game
local AHEAD = 4 -- pieces that wait for the engine
local MARKS = 64 -- places to go back to after a pause, one a piece

-- `songs`: by number, as in MapmakerSongs.lua; or a function that gives the
-- song of a number, and its notes, the first time that it is asked for.
-- `player` is the engine's src/core/game3/m4a_player.lua.
function SongDeck.new(audio, player, songs)
  local self = setmetatable({ audio = audio, player = player, songs = {}, bytes = {} }, SongDeck)
  if type(songs) == "function" then
    self.read = songs
  else
    for number, song in pairs(songs) do self:add(number, song) end
  end
  return self
end

function SongDeck:add(number, song, notes)
  self.songs[number], self.bytes[number] = song, SongBytes.tracks(song, notes)
end

local function instruments(pack, song)
  local out = {}
  for i, row in ipairs(song.tracks) do
    local group = row.group and pack.voicegroups[row.group]
    out[i - 1] = row.chip or group and group[row.voice]
  end
  return out
end

-- Puts a song in what the engine has read of the game's.
function SongDeck:put(number)
  local pack, song, tracks = self.audio._pack, self.songs[number], self.bytes[number]
  pack.voicegroups[GROUPS + number] = instruments(pack, song)
  pack.index.songs[number] = { voicegroupId = GROUPS + number, reverb = REVERB, loop = song.loop ~= nil }
  pack.songCache[number] = { tracks = #tracks, trackData = tracks, trackEntries = {}, priority = 1, reverb = REVERB }
end

function SongDeck:fill()
  if not self.audio._pack then return end
  for number in pairs(self.songs) do self:put(number) end
end

-- Is this number one of ours?  It is read now, if it had not been.
function SongDeck:has(number)
  if self.songs[number] then return true end
  local song, notes
  if number and self.read then song, notes = self.read(number) end
  if not song then return false end
  self:add(number, song, notes)
  if self.audio._pack then self:put(number) end
  return true
end

-- The engine has just told its thread to play one of ours: the thread is told
-- to stop, and what it may have made already is not listened to.
function SongDeck:start(number)
  local audio = self.audio
  self.playing, self.marks, self.at, self.wasPaused = nil, {}, 0, false
  if not (audio._worker and audio._cmdCh and audio._pack) then return end
  audio._bgmEpoch = audio._bgmEpoch + 1
  audio._cmdCh:push({ cmd = "stop" })
  local slot = { voices = {} }
  if self.player.start(audio._pack, audio._cache, slot, number) then self.playing = slot end
end

local function isOn(self)
  local audio = self.audio
  return self.playing and audio._bgmGen == self.playing.songId and audio._worker and audio._outCh and audio._pack
end

-- After a pause it goes on from what was heard, not from what was made.
function SongDeck:goBack()
  local audio = self.audio
  self.at = self.player.stopAt(self.playing, self.marks, audio._bgmBaseAt, self.at, audio._pack, audio._cache)
  self.wasPaused = false
end

function SongDeck:piece()
  local audio, length = self.audio, self.player.BUFFER_SAMPLES
  self.marks[#self.marks + 1] = self.player.snapshotSlot(self.playing, self.at)
  if #self.marks > MARKS then table.remove(self.marks, 1) end
  local rate = audio._bgmRate or self.player.SAMPLE_RATE
  local sound = self.player.renderBuffered(self.playing, length, { master = 1, mono = audio._mono, sampleRate = rate })
  audio._outCh:push({ gen = self.playing.songId, epoch = audio._bgmEpoch, at = self.at, n = length, data = sound,
    rate = rate })
  self.at = self.at + length
end

-- At most one piece a frame: it lasts much longer than a frame.
function SongDeck:feed()
  if not isOn(self) then return end
  if self.audio._bgmPaused then
    self.wasPaused = true
    return
  end
  if self.wasPaused then self:goBack() end
  if self.audio._outCh:getCount() < AHEAD then self:piece() end
end

function SongDeck:install()
  local audio, deck = self.audio, self
  local install, playSong, pump = audio.install, audio.playSong, audio.pumpBgm
  function audio.install(...)
    local ready, why = install(...)
    deck:fill()
    return ready, why
  end
  function audio.playSong(id, ...)
    local number, before = tonumber(id), audio._bgmEpoch
    local isOurs = deck:has(number)
    local result = playSong(id, ...)
    if isOurs and audio._bgmEpoch ~= before then deck:start(number) end
    return result
  end
  function audio.pumpBgm(...)
    deck:feed()
    return pump(...)
  end
  self:fill()
end

return SongDeck
