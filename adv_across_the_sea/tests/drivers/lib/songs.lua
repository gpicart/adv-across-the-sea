-- What the drivers know of the music: which song is on, and that it sounds,
-- also on a machine with no audio device.
local Audio = require("src.core.game3.audio")

local Songs = { MEETING = 0x7F01, BATTLE = 0x7F02 }
local QUEUE, AHEAD = 32, 0.5 -- places for pieces, and seconds that it keeps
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
  function self.stop() on = false end
  function self.isPlaying() return on end
  function self.tell() return 0 end
  function self.setVolume() end
  function self.setFilter() end
  return self
end

function Songs.listen()
  Audio._bgmRate = Audio._bgmRate or require("src.core.game3.m4a_player").SAMPLE_RATE
  Audio._bgmSource = speaker()
end

function Songs.current() return Audio._currentSong and Audio._currentSong.id end
function Songs.isHeard(song) return Songs.current() == song and (loud[song] or 0) > 0 end
function Songs.isTheMaps() return Audio._mapSong ~= nil and Songs.current() == Audio._mapSong end

return Songs
