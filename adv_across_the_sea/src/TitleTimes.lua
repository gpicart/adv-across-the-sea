-- When each thing of the title screen moves (src/TitlePainter.lua draws it):
-- the ship sails in, the name comes down, a light goes over it, and then
-- PRESS START blinks.  In frames of the game, 60 a second.
local TitleTimes = {}

local SAIL, BIG, SMALL = { 0, 300 }, { 110, 50 }, { 165, 35 } -- first frame, how long
local SAIL_FROM, BIG_FROM, SMALL_FROM = -190, -56, -22
local SHINE_FIRST, SHINE_EVERY, SHINE_STEP = 215, 420, 2
local WAVE_STEP, SMOKE_STEP, FOAM_STEP = 14, 10, 7
local BOB_EVERY = 160
local BLINK, BLINK_SHOWN = 56, 38

TitleTimes.FRAMES, TitleTimes.SHINE_FRAMES = 8, 20 -- pictures of what moves (tools/title)

-- From `from` to 0, slower and slower.
local function arrive(frame, times, from)
  local left = 1 - math.max(0, math.min(1, (frame - times[1]) / times[2]))
  return math.floor(from * left * left * left + 0.5)
end

local function shine(frame)
  local at = frame - SHINE_FIRST
  if at < 0 then return nil end
  local picture = math.floor(at % SHINE_EVERY / SHINE_STEP)
  return picture < TitleTimes.SHINE_FRAMES and picture or nil
end

-- Pictures and places at a frame.  `ready` is the frame since which START is
-- listened to, nil before: then everything has arrived, also when a button
-- cut it short.
function TitleTimes.at(frame, ready)
  local arrived = ready and math.huge or frame
  return {
    sea = math.floor(frame / WAVE_STEP) % TitleTimes.FRAMES,
    smoke = math.floor(frame / SMOKE_STEP) % TitleTimes.FRAMES,
    foam = math.floor(frame / FOAM_STEP) % TitleTimes.FRAMES,
    ship = arrive(arrived, SAIL, SAIL_FROM),
    bob = frame % BOB_EVERY < BOB_EVERY / 2 and 0 or 1,
    small = arrive(arrived, SMALL, SMALL_FROM),
    big = arrive(arrived, BIG, BIG_FROM),
    shine = shine(frame),
    press = ready ~= nil and (frame - ready) % BLINK < BLINK_SHOWN,
  }
end

return TitleTimes
