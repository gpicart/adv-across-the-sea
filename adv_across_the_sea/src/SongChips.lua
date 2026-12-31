-- Instruments for the songs of our own that are no recording: the channels of
-- the sound chip.
local SongChips = {}

-- `channel` 1 or 2; `duty` its colour, `sustain` how loud it stays (0 to 15).
function SongChips.square(channel, duty, sustain)
  return { type = channel, wavParam = duty, attack = 0, decay = 2, sustain = sustain, release = 1, key = 60 }
end

function SongChips.saw()
  local wave = {}
  for i = 1, 32 do wave[i] = math.floor(15 - 15 * (i - 1) / 32 + 0.5) end
  return { type = 3, attack = 0, decay = 7, sustain = 12, release = 1, key = 60, wave = wave }
end

-- A burst of noise: it dies the sooner the smaller `decay` is.
function SongChips.noise(decay)
  return { type = 4, wavParam = 0, attack = 0, decay = decay, sustain = 0, release = 0, key = 60 }
end

return SongChips
