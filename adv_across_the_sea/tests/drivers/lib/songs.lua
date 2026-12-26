-- What the drivers know of the music: which song is on, and that it sounds,
-- also on a machine with no audio device.
local Audio = require("src.core.game3.audio")

local Songs = { MEETING = 0x7F01, BATTLE = 0x7F02, FINAL = 0x7F03 }
local QUEUE, AHEAD = 32, 0.5 -- places for pieces, and seconds that it keeps
local PATIENCE = 120 -- frames
local STEP = 97 -- samples looked at, one in so many

local loud = {} -- by song: pieces of it that were not silence

local function isLoud(sound)
  for at = 0, sound:getSampleCount() - 1, STEP do
    if math.abs(sound:getSample(at, 1)) > 0.01 then return true end
  end
  return false
end

-- A speaker that takes as long as a real one with what it is given: one that
-- is always done would have the songs made without a rest.
local function speaker()
  local self, on, doneAt = {}, false, 0
  local function left() return math.max(0, doneAt - love.timer.getTime()) end
  function self.getFreeBufferCount() return left() < AHEAD and QUEUE or 0 end
  function self.queue(_, sound)
    doneAt = love.timer.getTime() + left() + sound:getSampleCount() / Audio._bgmRate
    local song = Audio._bgmGen
    if song and isLoud(sound) then loud[song] = (loud[song] or 0) + 1 end
    return true
  end
  function self.play() on = true return true end
  -- What it kept is thrown away, as the engine asks before another song.
  function self.stop() on, doneAt = false, 0 end
  function self.isPlaying() return on end
  function self.tell() return 0 end
  function self.setVolume() end
  function self.setFilter() end
  return self
end

local CENTER = 368 -- MUS_HEAL
local healing -- the last time that it was played: which song it cut, and how loud that one had been

local function hearFanfares()
  local play = Audio.playFanfare
  function Audio.playFanfare(id, ...)
    local cut = Songs.current()
    if id == CENTER then healing = { cut = cut, loud = loud[cut] or 0 } end
    return play(id, ...)
  end
end

-- Whether a POKéMON CENTER's music was played since the last time it was
-- asked, and the song that it cut went on after it.
function Songs.hasHealed()
  local last = healing
  healing = nil
  local now = last and loud[last.cut] or 0
  if last and now > last.loud then return true end
  print(("healing cut %s, loud %s then and %d now"):format(tostring(last and last.cut), tostring(last and last.loud),
    now))
  return false
end

function Songs.listen()
  hearFanfares()
  Audio._bgmRate = Audio._bgmRate or require("src.core.game3.m4a_player").SAMPLE_RATE
  Audio._bgmSource = speaker()
end

function Songs.current() return Audio._currentSong and Audio._currentSong.id end
-- Waits a little: the game runs faster than its music here.
function Songs.isHeard(song)
  for _ = 1, PATIENCE do
    if Songs.current() ~= song then break end
    if (loud[song] or 0) > 0 then return true end
    coroutine.yield()
  end
  print(("song %s is on and %s was loud %d times"):format(tostring(Songs.current()), song, loud[song] or 0))
  return false
end
function Songs.isTheMaps() return Audio._mapSong ~= nil and Songs.current() == Audio._mapSong end

return Songs
