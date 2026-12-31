-- The song goes on, softer, under the jingle of an item, as in Crystal.  The
-- engine stops it for every jingle, as this console's games do, and still does
-- for those that are not in `soft`.
local SongUnder = {}
SongUnder.__index = SongUnder

local SOFT = 0.5 -- of its volume
local LAST = 45 -- frames of a jingle, when it only dies away
local FALL, RISE = 0.1, 0.5 -- seconds that it takes to go down and to come back

-- `soft`: the numbers of the jingles; `here()`: is it so now?
function SongUnder.new(audio, soft, here)
  return setmetatable({ audio = audio, soft = soft, here = here, level = 1 }, SongUnder)
end

function SongUnder:isSoft(id) return self.here() and self.soft[self.audio.resolveSong(id)] == true end

-- One that stops the song while another had it soft: it stops now.
function SongUnder:stopNow()
  self.isUnder = false
  self.audio.pauseBgm()
end

function SongUnder:play(play, id, ...)
  local audio = self.audio
  local isSoft, wasOn = self:isSoft(id), audio._fanfareActive
  if self.isUnder and wasOn and not isSoft then self:stopNow() end
  if wasOn or not isSoft then return play(id, ...) end
  self.isUnder, self.isStarting = true, true
  local result = play(id, ...)
  self.isStarting = false
  return result
end

-- The volume, a frame nearer to where it goes.  A cry has its own meanwhile.
function SongUnder:move(dt)
  local audio = self.audio
  if not audio._fanfareActive then self.isUnder = false end
  local isOver = (audio._fanfareFrames or 0) < LAST
  local goal = self.isUnder and not isOver and SOFT or 1
  if self.level == goal and goal == 1 then return end
  local change = (1 - SOFT) * dt / (goal == 1 and RISE or FALL)
  self.level = goal == 1 and math.min(1, self.level + change) or math.max(SOFT, self.level - change)
  if audio._duckRestore then return end
  audio._duck = self.level
  audio.applyGain()
end

function SongUnder:install()
  local audio, under = self.audio, self
  local play, pause, update = audio.playFanfare, audio.pauseBgm, audio.update
  function audio.playFanfare(...) return under:play(play, ...) end
  function audio.pauseBgm(...)
    if not under.isStarting then return pause(...) end
  end
  function audio.update(dt, ...)
    local result = update(dt, ...)
    under:move(dt or 1 / 60)
    return result
  end
end

return SongUnder
