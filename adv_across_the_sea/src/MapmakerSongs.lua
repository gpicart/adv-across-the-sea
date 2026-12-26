-- The mapmaker's own songs, a storm front: his POKéMON bring the weather.
-- MEETING is for when he comes, BATTLE for his battles; both have the same
-- melody.  An original composition of this mod.  How a part is written is in
-- SongNotes.lua.
--
--   tempo    half the quarter notes in a minute; `ticks` a step, `steps` a bar
--   loop     the bar it goes back to when the `bars` are over
--   gates    how much of its length a note of the track sounds
--   tracks   the first ones keep their voice when there are too many.
--            Instruments: `group` and `voice` in the player's game, or `chip`
local MapmakerSongs = {}

-- Numbers that no song of the games has.
MapmakerSongs.MEETING, MapmakerSongs.BATTLE = 0x7F01, 0x7F02

local function square(channel, duty, sustain)
  return { type = channel, wavParam = duty, attack = 0, decay = 2, sustain = sustain, release = 1, key = 60 }
end

local function saw()
  local wave = {}
  for i = 1, 32 do wave[i] = math.floor(15 - 15 * (i - 1) / 32 + 0.5) end
  return { type = 3, attack = 0, decay = 7, sustain = 12, release = 1, key = 60, wave = wave }
end

local RAIN = { 6, 5, 4, 3, 5, 4, 3, 2 } -- how it falls
local DROPS = { 5, 3, 4, 2 }

local MEETING_CHORDS = "Cm|Ab|Bb|G|Cm|Fm|Ab G|Cm G"
local MEETING = {
  tempo = 56, ticks = 6, steps = 16, loop = 1, bars = 9,
  gates = { bass = 0.75, square = 0.4 },
  tracks = {
    { name = "horn", group = 128, voice = 60, volume = 83, pan = 58, vibrato = 2 },
    { name = "drums", group = 128, voice = 0, volume = 53 },
    { name = "flute", group = 14, voice = 73, volume = 53, pan = 76, vibrato = 2 },
    { name = "bass", group = 14, voice = 35, volume = 108 },
    { name = "harp", group = 19, voice = 46, volume = 70, pan = 84 },
    { name = "pizzicato", group = 14, voice = 45, volume = 78, pan = 44 },
    { name = "timpani", group = 128, voice = 47, volume = 68, tune = -16 },
    { name = "square", chip = square(1, 1, 1), volume = 75, pan = 36 },
  },
  parts = {
    { "harp", bar = 0, notes = "c6:1 g5:1 eb5:1 c5:1 g5:1 eb5:1 c5:1 g4:1 eb5:1 c5:1 g4:1 eb4:1 c4:4" },
    { "timpani", bar = 0, notes = "c3:2> c3:1 c3:1 -:8 g2:2 c3:2" },
    { "horn", bar = 1, notes = "c5:4 g4:2' c5:2 eb5:4 d5:2' c5:2'|eb5:6 d5:2 c5:4 -:4"
      .. "|d5:4 bb4:2' d5:2 f5:4 eb5:2' d5:2'|b4:6 d5:2 g4:4 -:4"
      .. "|c5:4 g4:2' c5:2 g5:4 f5:2' eb5:2'|f5:6 eb5:2 ab4:4 -:4"
      .. "|g4:4 eb4:2 c5:2 b4:4 g4:2 d5:2|c5:6 -:10" },
    { "flute", bar = 1, level = 96, notes = "-:16|-:12 c6:2 ab5:2|-:16|-:8 g5:2 b5:2 d6:4"
      .. "|-:16|-:12 c6:2 ab5:2|eb5:8 f5:8|g5:4 -:4 g5:2 f5:2 d5:2 b4:2" },
    { "bass", bar = 1, chords = MEETING_CHORDS, bass = "R.....r.R...f...", floor = 28 },
    { "square", bar = 1, chords = MEETING_CHORDS, run = { 4, 0, 3, 0, 2, 0, 3, 0 }, floor = 72, level = 70 },
    { "pizzicato", bar = 1, chords = MEETING_CHORDS, run = { 0, 0, 2, 0, 0, 3, 2, 0 }, floor = 55, level = 82 },
    { "drums", bar = 1, bars = 8, hits = {
      [36] = "x.....x.........", [38] = "............-...", [42] = "o.-.o.-.o.-.o.-." } },
  },
}

local BEAT = { [36] = { "X..x..x...x.....", "X..x..x...x..x.." }, [38] = "....X.......X...",
  [42] = "o.-.o.-.o.-.o.-." }
local FILL, CRASH = { [38] = "..........x.xxXX" }, { [57] = "X..............." }
local DRIVE, LOW_DRIVE = "R.rR.rR.rR.rR.r.", "R..r..r..r..r.r."
local OPENS, FIRST = "Cm|Cm|Ab|G", "Cm|Ab|Bb|G|Cm|Fm|Ab G|Cm"
local AGAIN, EYE = "Cm|Ab|Bb|G|Cm|Fm|Ab G|Ab Bb", "Eb|Bb|Ab|Eb|Cm|Fm|Ab|G"
local BREAKS = "Fm|Fm|Cm|Cm|Ab|Bb|G|G"
local CALL = "c5:4 g4:2 c5:2 eb5:4> d5:2 c5:2|eb5:6 d5:2 c5:4 ab4:4"
  .. "|d5:4 bb4:2 d5:2 f5:4> eb5:2 d5:2|b4:6 d5:2 g5:6 -:2"
local ANSWER = "|c5:4 g4:2 c5:2 g5:4> f5:2 eb5:2|f5:6 eb5:2 ab5:6 -:2|g5:4 eb5:2 c5:2 f5:4 d5:2 b4:2"

local BATTLE = {
  tempo = 80, ticks = 6, steps = 16, loop = 4, bars = 36,
  gates = { bass = 0.85, rain = 0.6, drops = 0.6, low = 0.85 },
  tracks = {
    { name = "flute", group = 14, voice = 73, volume = 60, pan = 70, vibrato = 2 },
    { name = "horn", group = 128, voice = 60, volume = 93, pan = 60, vibrato = 2 },
    { name = "drums", group = 128, voice = 0, volume = 76 },
    { name = "trumpet", group = 128, voice = 56, volume = 121, pan = 72, vibrato = 2 },
    { name = "strings", group = 128, voice = 48, volume = 69, pan = 48 },
    { name = "bass", group = 128, voice = 33, volume = 84 },
    { name = "timpani", group = 128, voice = 47, volume = 71, tune = -16 },
    { name = "harp", group = 19, voice = 46, volume = 67, pan = 86 },
    { name = "rain", chip = square(1, 1, 3), volume = 71, pan = 36 },
    { name = "drops", chip = square(2, 1, 3), volume = 65, pan = 92 },
    { name = "low", chip = saw(), volume = 60 },
  },
  parts = {
    -- It comes nearer.
    { "rain", bar = 0, chords = OPENS, run = RAIN, floor = 60, level = 84 },
    { "drops", bar = 1, chords = "Cm|Ab|G", run = DROPS, floor = 55, level = 70 },
    { "drums", bar = 0, bars = 1, hits = CRASH },
    { "drums", bar = 2, bars = 1, hits = { [57] = "x..............." } },
    { "drums", bar = 3, bars = 1, hits = { [38] = "........x.x.xxXX" } },
    { "bass", bar = 0, chords = OPENS, bass = "R...........r.r.", floor = 24 },
    { "timpani", bar = 0, notes = "c3:2> c3:1 c3:1 -:12|c3:2> c3:1 c3:1 -:8 g2:2 g2:2|ab2:2> ab2:1 ab2:1 -:12|"
      .. ("g2:1 "):rep(12) .. "g2:1> g2:1> g2:1> g2:1>" },
    { "horn", bar = 0, level = 108, notes = "-:16|c4:4> g3:2 c4:2 eb4:8>|eb4:4> c4:2 eb4:2 ab4:8>|g4:4 b4:4 d5:8>" },
    -- The melody, first the horn's.
    { "bass", bar = 4, chords = FIRST, bass = DRIVE, floor = 28 },
    { "low", bar = 4, chords = FIRST, bass = LOW_DRIVE, floor = 40 },
    { "drums", bar = 4, bars = 8, hits = BEAT },
    { "drums", bar = 4, bars = 1, hits = CRASH },
    { "drums", bar = 11, bars = 1, hits = FILL },
    { "horn", bar = 4, level = 108, notes = CALL .. ANSWER .. "|c5:10 -:6" },
    { "rain", bar = 4, chords = FIRST, run = RAIN, floor = 60, level = 84 },
    { "strings", bar = 4, chords = FIRST, hold = 1, floor = 60, level = 80 },
    -- And then the trumpet's, with the horn under it.
    { "bass", bar = 12, chords = AGAIN, bass = DRIVE, floor = 28 },
    { "low", bar = 12, chords = AGAIN, bass = LOW_DRIVE, floor = 40 },
    { "drums", bar = 12, bars = 8, hits = BEAT },
    { "drums", bar = 12, bars = 1, hits = CRASH },
    { "drums", bar = 19, bars = 1, hits = FILL },
    { "trumpet", bar = 12, level = 104, notes = CALL .. ANSWER .. "|c5:4 eb5:4 d5:4 f5:4" },
    { "horn", bar = 12, level = 90, notes = "g4:4 eb4:2 g4:2 g4:4 g4:4|c5:6 bb4:2 ab4:4 eb4:4"
      .. "|f4:4 f4:2 f4:2 bb4:4 bb4:4|g4:6 b4:2 d5:6 -:2|g4:4 eb4:2 g4:2 c5:4 c5:4|ab4:6 ab4:2 c5:6 -:2"
      .. "|c5:4 c5:2 ab4:2 b4:4 b4:2 g4:2|ab4:4 c5:4 bb4:4 d5:4" },
    { "rain", bar = 12, chords = AGAIN, run = RAIN, floor = 60, level = 86 },
    { "drops", bar = 12, chords = AGAIN, run = DROPS, floor = 55, level = 70 },
    -- The eye of the storm.
    { "flute", bar = 20, level = 104, notes = "g5:4 d5:2 g5:2 bb5:8|f5:4 d5:2 f5:2 bb5:4 ab5:4"
      .. "|ab5:6 g5:2 eb5:4 c5:4|eb5:10 -:6|g5:4 eb5:2 g5:2 c6:8|ab5:6 g5:2 f5:8"
      .. "|eb5:4 c5:2 eb5:2 ab5:4 c6:4|b5:8 g5:8" },
    { "harp", bar = 20, chords = EYE, run = { 1, 2, 3, 4, 5, 4, 3, 2 }, floor = 51, level = 86 },
    { "strings", bar = 24, chords = "Cm|Fm|Ab|G", hold = 2, floor = 55, level = 84 },
    { "bass", bar = 20, chords = EYE, bass = "R.......r.......", floor = 28 },
    { "drums", bar = 20, bars = 1, hits = { [57] = "x..............." } },
    { "drums", bar = 24, bars = 4, hits = { [42] = "o...o...o...o.-." } },
    { "drums", bar = 26, bars = 2, hits = { [36] = "X.......X......." } },
    { "drums", bar = 27, bars = 1, hits = { [38] = "--ooooxxxxxxXXXX" } },
    -- It breaks.
    { "bass", bar = 28, chords = BREAKS, bass = DRIVE, floor = 28 },
    { "low", bar = 28, chords = BREAKS, bass = LOW_DRIVE, floor = 40 },
    { "drums", bar = 28, bars = 8, hits = BEAT },
    { "drums", bar = 28, bars = 1, hits = CRASH },
    { "drums", bar = 35, bars = 1, hits = FILL },
    { "horn", bar = 28, level = 108, notes = "c5:4> ab4:2 c5:2 f5:8>|-:8 f5:4 eb5:4|eb5:4> c5:2 eb5:2 g5:8>"
      .. "|-:8 g5:4 f5:4|eb5:4 c5:2 eb5:2 ab5:8>|f5:4 d5:2 f5:2 bb5:8>|b5:8> g5:8|d5:4 f5:4 g5:6 -:2" },
    { "strings", bar = 28, level = 96, notes = "ab4:16|c5:8 ab4:8|g4:16|c5:8 g4:8|ab4:16|bb4:16|d5:16|b4:16" },
    { "rain", bar = 28, chords = BREAKS, run = { 1, 3, 2, 4, 3, 5, 4, 6 }, floor = 60, level = 86 },
    { "drops", bar = 28, chords = BREAKS, run = { 1, 2, 3, 4 }, floor = 55, level = 68 },
  },
}

MapmakerSongs.byNumber = { [MapmakerSongs.MEETING] = MEETING, [MapmakerSongs.BATTLE] = BATTLE }

-- His battles start with his song.  `owns(trainer)`: is it one of his?
function MapmakerSongs.install(bridge, owns)
  local start = bridge.start
  function bridge.start(mod, game, foe, opts, ...)
    if opts and opts.trainerId and not opts.song and owns(opts.trainerId) then opts.song = MapmakerSongs.BATTLE end
    return start(mod, game, foe, opts, ...)
  end
end

return MapmakerSongs
