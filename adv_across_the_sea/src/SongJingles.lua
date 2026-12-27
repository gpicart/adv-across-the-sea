-- Jingles of our own instead of the game's.  The engine plays them from a
-- recording that it makes in its thread, where songs of our own are not known
-- (src/SongDeck.lua): so they are recorded here, a piece a frame.  Until one is
-- ready the game's own is heard.
local SongJingles = {}
SongJingles.__index = SongJingles

local FRAMES, TICKS = 59.7275, 150 -- a second, and what the tempo counts up to
local TAIL = 1.5 -- seconds, for what goes on sounding
local PIECE = 4096 -- samples a frame

-- `instead`: the number of ours in `deck` by the game's; `here()`: are they
-- heard now?
function SongJingles.new(audio, player, deck, instead, here)
  return setmetatable({ audio = audio, player = player, deck = deck, instead = instead, here = here, ready = {} },
    SongJingles)
end

local function seconds(song) return song.bars * TICKS / (2 * song.tempo) / FRAMES end

-- The numbers of ours that are not recorded yet, one each time.
function SongJingles:next()
  for _, number in pairs(self.instead) do
    if self.ready[number] == nil and self.deck:has(number) then return number end
  end
end

function SongJingles:record(number)
  local audio, length = self.audio, seconds(self.deck.songs[number])
  local sound = self.player.bakeSong(audio._pack, audio._cache, number,
    { maxSec = length + TAIL, yieldEvery = PIECE })
  self.ready[number] = type(sound) == "userdata" and { sound = sound, frames = math.ceil(length * FRAMES) } or false
end

function SongJingles:work()
  if not self.recording then
    local number = self.audio._pack and self:next()
    if not number then return end
    self.recording = coroutine.create(function() self:record(number) end)
  end
  assert(coroutine.resume(self.recording))
  if coroutine.status(self.recording) == "dead" then self.recording = nil end
end

-- Ours, when the engine can play it.
function SongJingles:of(id)
  local number = self.here() and self.instead[self.audio.resolveSong(id)]
  local ready = number and self.ready[number]
  local index = self.audio._pack and self.audio._pack.index
  if not (ready and index and index.fanfares) then return nil end
  self.audio._fanfareSd[number] = ready.sound
  index.fanfares[number] = { frames = ready.frames }
  return number
end

-- The one of a catch is a sound for the engine, and not a jingle.
function SongJingles:wrapSounds()
  local audio, playSe, waitSe = self.audio, self.audio.playSe, self.audio.waitSe
  function audio.playSe(id, ...)
    local number = self:of(id)
    if number then return audio.playFanfare(number) end
    return playSe(id, ...)
  end
  function audio.waitSe(id, done, opts)
    local number = self:of(id)
    if number then return waitSe(number, done, { frames = self.ready[number].frames }) end
    return waitSe(id, done, opts)
  end
end

function SongJingles:install()
  local audio, play, pump = self.audio, self.audio.playFanfare, self.audio.pumpBgm
  function audio.playFanfare(id, ...) return play(self:of(id) or id, ...) end
  function audio.pumpBgm(...)
    if self.here() then self:work() end
    return pump(...)
  end
  self:wrapSounds()
end

return SongJingles
