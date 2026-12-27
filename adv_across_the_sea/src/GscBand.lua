-- The instruments that play the songs of Johto: those of the player's own
-- Emerald, by the number of the voice group and the place in it, and the four
-- channels of the sound chip.
--
--   level    how hard it has to be played to sound like the others (measured)
--   octave   how far it sounds from the key it is given
--   low, high  the keys where it sounds like itself: what is out of them goes
--            to the nearest octave that is not
--   home     the middle of what the game's songs give it: a melody far from it
--            goes there by octaves
--   vibrato  for what is held
--   short    it dies by itself, so it is never cut
local SongChips = require((...):gsub("[^.]+$", "") .. "SongChips")

local GscBand = {}

local function from(group, voice, level, more)
  local out = more or {}
  out.group, out.voice, out.level = group, voice, level
  out.low, out.high = out.low or 48, out.high or 96
  return out
end

local function chip(tone, level, more)
  local out = more or {}
  out.chip, out.level = tone, level
  out.low, out.high = out.low or 40, out.high or 100
  return out
end

GscBand.INSTRUMENTS = {
  piano = from(1, 1, 0.86, { home = 68, low = 40, short = true }),
  bells = from(161, 14, 1.35, { home = 76, low = 55, octave = 1, short = true }),
  celesta = from(163, 4, 0.95, { home = 82, low = 67, high = 93, octave = 1, short = true }),
  glock = from(58, 9, 1.5, { home = 84, low = 67, short = true }),
  marimba = from(100, 13, 1.1, { home = 72, low = 48, short = true }),
  organ = from(64, 17, 0.62, { home = 68, octave = -1 }),
  church = from(113, 19, 1.05, { home = 64, high = 76 }),
  accordion = from(95, 21, 0.72, { home = 74, low = 47, vibrato = 1 }),
  guitar = from(81, 24, 0.92, { home = 65, low = 40, high = 88, short = true }),
  steel = from(174, 25, 1.35, { home = 62, low = 40, high = 90, short = true }),
  rock = from(115, 29, 0.55, { home = 70, low = 40, high = 84, vibrato = 2 }),
  finger = from(158, 33, 0.72, { low = 28, high = 55 }),
  fretless = from(78, 35, 0.95, { low = 28, high = 55 }),
  slap = from(64, 36, 0.92, { low = 28, high = 55 }),
  synth = from(175, 38, 0.95, { low = 28, high = 55 }),
  pizzicato = from(55, 45, 1.15, { home = 67, low = 36, high = 88, short = true }),
  harp = from(94, 46, 1.35, { home = 70, low = 36, high = 96, short = true }),
  timpani = from(118, 47, 0.9, { home = 42, low = 36, high = 55, short = true, tune = -16 }),
  strings = from(55, 48, 0.8, { home = 74, low = 48, high = 93, vibrato = 1 }),
  cello = from(55, 48, 0.8, { home = 52, low = 36, high = 60 }),
  trumpet = from(53, 56, 1.3, { home = 72, low = 52, high = 88, vibrato = 2 }),
  tuba = from(15, 58, 0.8, { home = 50, low = 28, high = 58 }),
  horn = from(53, 60, 0.66, { home = 67, low = 46, high = 86, vibrato = 1 }),
  oboe = from(149, 68, 1.25, { home = 66, low = 54, high = 75, vibrato = 2 }),
  flute = from(15, 73, 0.84, { home = 79, low = 55, high = 95, vibrato = 2 }),
  panpipe = from(166, 75, 1.45, { home = 81, low = 65, high = 91, octave = 1, vibrato = 2 }),
  whistle = from(151, 78, 0.8, { home = 80, low = 60, high = 96, octave = 2, vibrato = 2 }),
  koto = from(106, 107, 1.05, { home = 60, low = 41, high = 72, short = true }),
  drums = from(128, 0, 1, { low = 0, high = 127, short = true }),
  square = chip(SongChips.square(1, 1, 5), 0.68),
  echo = chip(SongChips.square(2, 1, 5), 0.68),
  soft = from(52, 4, 1, { home = 78, low = 48, high = 100 }),
  thin = chip(SongChips.square(1, 0, 4), 1),
  pluck = chip(SongChips.square(2, 2, 0), 0.68),
  hat = chip(SongChips.noise(1), 0.42, { low = 0, high = 127, short = true }),
  open = chip(SongChips.noise(3), 0.42, { low = 0, high = 127, short = true }),
  saw = chip(SongChips.saw(), 0.6, { low = 36 }),
}

local FAR, OUTSIDE = 9, 60 -- keys away from home, and what a key out of it costs

-- How many keys to move `notes` for them to be where the instrument sings.
function GscBand.shift(instrument, notes)
  if not instrument.home then return 0 end
  local best, least = 0, math.huge
  for _, shift in ipairs({ 0, 12, -12, 24, -24 }) do
    local cost, time = 0, 0
    for _, note in ipairs(notes) do
      local key = note.key + shift
      local out = (key < instrument.low or key > instrument.high) and OUTSIDE or 0
      cost, time = cost + (math.abs(key - instrument.home) + out) * note.length, time + note.length
    end
    cost = cost / math.max(1, time) - (shift == 0 and FAR or 0)
    if cost < least then best, least = shift, cost end
  end
  return best
end

local REST = 24 -- units of silence that end a phrase
local REACH = 4 -- keys past its best ones that it can still play

local function outside(instrument, notes, shift)
  local out = 0
  for _, note in ipairs(notes) do
    local key = note.key + shift
    if key > instrument.high or key < instrument.low then out = out + note.length end
  end
  return out
end

-- The octaves that a phrase goes up or down to be all of it where the
-- instrument sounds like itself.  It goes as a whole: a note alone in another
-- octave breaks the tune.
local function octaves(instrument, notes, shift)
  local best, least = 0, outside(instrument, notes, shift)
  for _, more in ipairs({ -12, 12 }) do
    local out = outside(instrument, notes, shift + more)
    if out < least then best, least = more, out end
  end
  return best
end

-- Calls `play(note, key)` for each of `notes`, moved by `shift`.
function GscBand.sing(instrument, notes, shift, play)
  local phrase, finish = {}, nil
  local function close()
    local more = shift + octaves(instrument, phrase, shift)
    for _, note in ipairs(phrase) do play(note, note.key + more) end
    phrase = {}
  end
  for _, note in ipairs(notes) do
    if finish and note.at - finish >= REST then close() end
    phrase[#phrase + 1], finish = note, note.at + note.length
  end
  close()
end

-- The key it is given to sound as `key`.
function GscBand.key(instrument, key)
  while key < instrument.low - REACH do key = key + 12 end
  while key > instrument.high + REACH do key = key - 12 end
  return key - 12 * (instrument.octave or 0)
end

return GscBand
