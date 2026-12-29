-- When each thing of the title screen moves (src/TitlePainter.lua draws it):
-- the ship sails in, the name comes down, and then PRESS START blinks.
-- In frames of the game, 60 a second.
local TitleTimes = {}

local SAIL, BIG, SMALL = { 0, 300 }, { 110, 50 }, { 165, 35 } -- first frame, how long
local SAIL_FROM, BIG_FROM, SMALL_FROM = -226, -56, -22
local WAVE_STEP, FOAM_STEP = 14, 9
local BOB_EVERY = 160
local BLINK, BLINK_SHOWN = 56, 38

TitleTimes.FRAMES = 8 -- pictures of what moves (tools/title)

-- From `from` to 0, slower and slower.
local function arrive(frame, times, from)
  local left = 1 - math.max(0, math.min(1, (frame - times[1]) / times[2]))
  return math.floor(from * left * left * left + 0.5)
end

-- Pictures and places at a frame.  `ready` is the frame since which START is
-- listened to, nil before: then everything has arrived, also when a button
-- cut it short.
function TitleTimes.at(frame, ready)
  local arrived = ready and math.huge or frame
  return {
    sea = math.floor(frame / WAVE_STEP) % TitleTimes.FRAMES,
    foam = math.floor(frame / FOAM_STEP) % TitleTimes.FRAMES,
    ship = arrive(arrived, SAIL, SAIL_FROM),
    bob = frame % BOB_EVERY < BOB_EVERY / 2 and 0 or 1,
    small = arrive(arrived, SMALL, SMALL_FROM),
    big = arrive(arrived, BIG, BIG_FROM),
    press = ready ~= nil and (frame - ready) % BLINK < BLINK_SHOWN,
  }
end

return TitleTimes
