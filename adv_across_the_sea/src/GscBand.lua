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
--   sweet    over this key it is played softer the higher it goes: held up
--            there it is shrill.  It is the key that nine tenths of what the
--            game's songs give it do not pass.  Not for brass: the game plays
--            its trumpets and horns as hard up there, and softer they sound
--            dull at the top of each phrase
--   apart    how much of its length a quick note lasts, for one that is tongued:
--            stuck to the next one a trumpet sounds like an organ
--   share    how much of the others' volume it has in a mix, when its recording
--            is far louder than theirs
--   isChip   it is one of the chip's voices, and takes none of the recordings'
--   short    it dies by itself, so it neither trembles nor fades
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
  out.chip, out.level, out.isChip = tone, level, true
  out.low, out.high = out.low or 40, out.high or 100
  return out
end

GscBand.INSTRUMENTS = {
  piano = from(1, 1, 0.86, { home = 68, low = 40, short = true }),
  bells = from(161, 14, 1.35, { home = 86, low = 70, octave = 1, short = true }),
  celesta = from(163, 4, 0.95, { home = 82, low = 67, high = 93, octave = 1, short = true }),
  glock = from(58, 9, 1.5, { home = 84, low = 67, short = true }),
  marimba = from(100, 13, 1.1, { home = 83, low = 67, short = true }),
  organ = from(64, 17, 0.62, { home = 68, octave = -1, sweet = 84 }),
  accordion = from(95, 21, 0.72, { home = 74, low = 47, sweet = 76, share = 0.65 }),
  guitar = from(81, 24, 0.92, { home = 71, low = 60, high = 88, short = true }),
  steel = from(174, 25, 1.35, { home = 71, low = 60, high = 90, short = true }),
  rock = from(115, 29, 0.55, { home = 70, low = 40, high = 84 }),
  finger = from(158, 33, 0.72, { low = 28, high = 55 }),
  fretless = from(78, 35, 0.95, { low = 28, high = 55 }),
  slap = from(64, 36, 0.92, { low = 28, high = 55 }),
  synth = from(175, 38, 0.95, { low = 28, high = 55 }),
  pizzicato = from(55, 45, 1.15, { home = 72, low = 60, high = 88, short = true }),
  harp = from(94, 46, 1.35, { home = 78, low = 67, high = 96, short = true, sweet = 89 }),
  timpani = from(118, 47, 0.9, { home = 42, low = 40, high = 55, short = true, tune = -16 }),
  strings = from(55, 48, 0.8, { home = 74, low = 48, high = 93, sweet = 84 }),
  trumpet = from(53, 56, 1.3, { home = 72, low = 52, high = 88, apart = 0.7 }),
  tuba = from(15, 58, 0.8, { home = 50, low = 28, high = 58 }),
  horn = from(53, 60, 0.66, { home = 67, low = 46, high = 86 }),
  flute = from(15, 73, 0.84, { home = 82, low = 67, high = 95, sweet = 82 }),
  drums = from(128, 0, 1, { low = 0, high = 127, short = true }),
  square = chip(SongChips.square(1, 1, 5), 0.68),
  echo = chip(SongChips.square(2, 1, 5), 0.68),
  soft = from(52, 4, 1, { isChip = true, home = 78, low = 48, high = 100 }),
  lining = from(52, 7, 1, { isChip = true, home = 78, low = 48, high = 100 }), -- as soft, by the other square
  thin = chip(SongChips.square(1, 0, 4), 1),
  arp = from(52, 7, 0.8, { isChip = true, home = 74, low = 55, high = 88 }),
  pluck = chip(SongChips.square(2, 2, 0), 1),
  hat = chip(SongChips.noise(1), 0.42, { low = 0, high = 127, short = true }),
  open = chip(SongChips.noise(3), 0.42, { low = 0, high = 127, short = true }),
  low = from(23, 87, 0.68, { isChip = true, low = 28, high = 60 }),
  saw = chip(SongChips.saw(), 0.6, { low = 36 }),
}

local FAR, OUTSIDE = 9, 60 -- keys away from home, and what a key out of it costs

-- How far from its home an instrument plays `notes` moved by `shift`, in keys.
function GscBand.cost(instrument, notes, shift)
  local far, time = 0, 0
  for _, note in ipairs(notes) do
    local key = note.key + shift
    local out = (key < instrument.low or key > instrument.high) and OUTSIDE or 0
    far, time = far + (math.abs(key - instrument.home) + out) * note.length, time + note.length
  end
  return far / math.max(1, time)
end

-- How many keys to move `notes` for them to be where the instrument sings.
function GscBand.shift(instrument, notes)
  if not instrument.home then return 0 end
  local best, least = 0, math.huge
  for _, shift in ipairs({ 0, 12, -12, 24, -24 }) do
    local cost = GscBand.cost(instrument, notes, shift) - (shift == 0 and FAR or 0)
    if cost < least then best, least = shift, cost end
  end
  return best
end

local REST = 48 -- units of silence that end a phrase: less, and the ear hears the tune break
local REACH = 7 -- keys past its best ones that it can still play
local BROKEN = 6 -- how much worse a key is past those: the note would leave its tune

local FEW = 0.15 -- of a phrase: for less than that it stays where it is

local function outside(instrument, notes, shift)
  local out = 0
  for _, note in ipairs(notes) do
    local key = note.key + shift
    local past = math.max(key - instrument.high, instrument.low - key)
    if past > 0 then out = out + note.length * (past > REACH and BROKEN or 1) end
  end
  return out
end

-- The octaves that a phrase goes up or down to be all of it where the
-- instrument sounds like itself.  It goes as a whole: a note alone in another
-- octave breaks the tune.
local function octaves(instrument, notes, shift)
  local best, least, time = 0, outside(instrument, notes, shift), 0
  for _, note in ipairs(notes) do time = time + note.length end
  for _, more in ipairs({ -12, 12 }) do
    local out = outside(instrument, notes, shift + more) + FEW * time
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
