-- The song of the mapmaker's last battle, on the ship's deck: the melody of
-- MapmakerSongs.lua, longer, with a second one for the waves; at the end both
-- are heard at once.  How a part is written is in SongNotes.lua, and what the
-- rest of the table says in MapmakerSongs.lua.
local SongChips = require((...):gsub("[^.]+$", "") .. "SongChips")

local parts = {}
local function add(rows)
  for _, part in ipairs(rows) do parts[#parts + 1] = part end
end

local RAIN, DROPS = { 6, 5, 4, 3, 5, 4, 3, 2 }, { 5, 3, 4, 2 }
local CLIMB, SHORT_CLIMB = { 1, 3, 2, 4, 3, 5, 4, 6 }, { 1, 2, 3, 4 }
local HARP = { 1, 2, 3, 4, 5, 4, 3, 2 }
local DRIVE, LOW_DRIVE, EIGHTHS = "R.rR.rR.rR.rR.r.", "R..r..r..r..r.r.", "R.r.r.r.R.r.r.r."
local BEAT = { [36] = { "X..x..x.X..x..x.", "X..x..x.X..x.xx." }, [38] = "....X..-....X.-.",
  [42] = "o.-.o.-.o.-.o.-.", [46] = "..............x." }
local FILL, CRASH = { [38] = "........x.xxXXXX" }, { [57] = "X..............." }

local function groove(bar, bars, chords)
  add({
    { "bass", bar = bar, chords = chords, bass = DRIVE, floor = 28 },
    { "low", bar = bar, chords = chords, bass = LOW_DRIVE, floor = 40 },
    { "drums", bar = bar, bars = bars, hits = BEAT },
    { "drums", bar = bar, bars = 1, hits = CRASH },
    { "drums", bar = bar + bars - 1, bars = 1, hits = FILL },
  })
end

-- Two chords' notes that fall and drop, or climb.
local function storm(bar, chords, runs, floor, level)
  add({
    { "rain", bar = bar, chords = chords, run = runs[1], floor = 60 + floor, level = level },
    { "drops", bar = bar, chords = chords, run = runs[2], floor = 55 + floor, level = level - 16 },
  })
end
local FALLS, CLIMBS = { RAIN, DROPS }, { CLIMB, SHORT_CLIMB }

-- A roll of the timpani on one note, louder at its end.
local function roll(note) return (note .. ":1 "):rep(12) .. (note .. ":1> "):rep(4) end
local function boom(note, rest) return ("%s:2> %s:1 %s:1 %s"):format(note, note, note, rest or "-:12") end

local CALL = "c5:4 g4:2 c5:2 eb5:4> d5:2 c5:2|eb5:6 d5:2 c5:4 ab4:4"
  .. "|d5:4 bb4:2 d5:2 f5:4> eb5:2 d5:2|b4:6 d5:2 g5:6 -:2"
  .. "|c5:4 g4:2 c5:2 g5:4> f5:2 eb5:2|f5:6 eb5:2 ab5:6 -:2|g5:4 eb5:2 c5:2 f5:4 d5:2 b4:2"

-- The open sea, before the storm.
add({
  { "horn", bar = 0, level = 110, notes = "c4:8> g3:4 c4:4|eb4:8> d4:4 c4:4|eb4:12 d4:4|c4:8 ab3:8"
    .. "|f4:8> c4:4 f4:4|ab4:8> g4:4 f4:4|g4:8> b4:8|d5:8> g4:8" },
  { "trumpet", bar = 4, level = 96, notes = "c5:16|f5:8 c5:8|b4:8 d5:8|g5:16>" },
  { "strings", bar = 0, chords = "Cm|Cm|Ab|Ab", hold = 1, floor = 48, level = 84 },
  { "bass", bar = 0, chords = "Cm|Cm|Ab|Ab", bass = "R...........r.r.", floor = 24 },
  { "bass", bar = 4, chords = "Fm|Fm|G|G", bass = EIGHTHS, floor = 28 },
  { "timpani", bar = 0, notes = table.concat({ boom("c3"), boom("c3", "-:8 g2:2 g2:2"), boom("ab2"),
    boom("ab2", "-:8 ab2:2 ab2:2"), boom("f2"), boom("f2", "-:8 f2:2 f2:2"), ("g2:2 "):rep(8), roll("g2") }, "|") },
  { "harp", bar = 0, chords = "Cm|Cm|Ab|Ab", run = HARP, floor = 48, level = 80 },
  { "rain", bar = 2, chords = "Ab|Ab|Fm|Fm|G|G", run = RAIN, floor = 60, level = 78 },
  { "drops", bar = 4, chords = "Fm|Fm|G|G", run = DROPS, floor = 55, level = 70 },
  { "drums", bar = 0, bars = 1, hits = CRASH },
  { "drums", bar = 4, bars = 1, hits = CRASH },
  { "drums", bar = 4, bars = 3, hits = { [36] = "X.......X......." } },
  { "drums", bar = 6, bars = 1, hits = { [38] = "x...x...x.x.x.x." } },
  { "drums", bar = 7, bars = 1, hits = { [36] = "X...X...X...X...", [38] = "ooooxxxxxxxxXXXX" } },
})

-- His melody, the horn's, and the trumpet answers.
local FIRST = "Cm|Ab|Bb|G|Cm|Fm|Ab G|Cm"
groove(8, 8, FIRST)
add({
  { "horn", bar = 8, level = 112, notes = CALL .. "|c5:10 -:6" },
  { "trumpet", bar = 8, level = 92, notes = "-:16|-:16|-:16|-:8 d5:2' g5:2' b5:4|-:16"
    .. "|-:8 c5:2' f5:2' c6:4|-:16|-:6 g4:2' c5:2' eb5:2' g5:4>" },
  { "rain", bar = 8, chords = FIRST, run = RAIN, floor = 60, level = 84 },
  { "strings", bar = 8, chords = FIRST, hold = 1, floor = 60, level = 84 },
})

-- The trumpet's, with the horn under it.  The strings wait until the cymbal
-- is over: it would take their voice.
local AGAIN = "Cm|Ab|Bb|G|Cm|Fm|Ab G|Ab Bb"
groove(16, 8, AGAIN)
storm(16, AGAIN, FALLS, 0, 86)
add({
  { "trumpet", bar = 16, level = 108, notes = CALL .. "|c5:4 eb5:4 d5:4 f5:4" },
  { "horn", bar = 16, level = 86, notes = "g4:4 eb4:2 g4:2 g4:4 g4:4|c5:6 bb4:2 ab4:4 eb4:4"
    .. "|f4:4 f4:2 f4:2 bb4:4 bb4:4|g4:6 b4:2 d5:6 -:2|g4:4 eb4:2 g4:2 c5:4 c5:4|ab4:6 ab4:2 c5:6 -:2"
    .. "|c5:4 c5:2 ab4:2 b4:4 b4:2 g4:2|ab4:4 c5:4 bb4:4 d5:4" },
  { "strings", bar = 16, level = 88, notes = "-:8 c6:8|c6:8 ab5:8|bb5:8 d6:8|d6:16|eb6:8 c6:8|c6:16"
    .. "|c6:8 b5:8|c6:8 -:8" },
})

-- The waves.
local WAVES = "Ab|Eb|Bb|Cm|Ab|Eb|Fm|G"
groove(24, 8, WAVES)
storm(24, WAVES, CLIMBS, 0, 84)
add({
  { "trumpet", bar = 24, level = 108, notes = "c5:6 eb5:2 ab5:8|g5:6 eb5:2 bb4:8|d5:6 f5:2 bb5:8|g5:4 f5:4 eb5:8"
    .. "|c5:6 eb5:2 ab5:6 bb5:2|bb5:6 ab5:2 g5:8|ab5:6 g5:2 f5:4 c5:4|b4:4 d5:4 g5:8" },
  { "horn", bar = 24, level = 86, notes = "eb4:4 ab4:2 c5:2 eb5:8|bb4:8 g4:8|d4:4 f4:2 bb4:2 d5:8|eb5:4 d5:4 c5:8"
    .. "|c5:8 eb5:8|g4:4 bb4:2 eb5:2 eb5:8|c5:8 ab4:8|g4:8 b4:8" },
  { "strings", bar = 25, chords = "Eb|Bb|Cm|Ab|Eb|Fm|G", hold = 1, floor = 67, level = 84 },
})

-- Thunder, from the horn to the trumpet and back.
local THUNDER = "Fm|Fm|Cm|Cm|Ab|Bb|G"
groove(32, 7, THUNDER)
storm(32, THUNDER, CLIMBS, 0, 86)
parts[#parts].level = 68
add({
  { "horn", bar = 32, level = 112, notes = "c5:4> ab4:2 c5:2 f5:8>|-:16|eb5:4> c5:2 eb5:2 g5:8>|-:16"
    .. "|eb5:4 c5:2 eb5:2 ab5:8>|f5:4 d5:2 f5:2 bb5:8>|d5:8> b4:8|b4:4> -:12" },
  { "trumpet", bar = 32, level = 108, notes = "-:16|c5:4> ab4:2 c5:2 ab5:8>|-:16|eb5:4> c5:2 eb5:2 c6:8>"
    .. "|c5:4 ab4:2 c5:2 eb5:8>|d5:4 bb4:2 d5:2 f5:8>|g5:8> d5:8|g5:4> -:12" },
  { "strings", bar = 32, level = 96, notes = "ab4:16|c5:8 ab4:8|g4:16|c5:8 g4:8|ab4:16|bb4:16|d5:16" },
  { "timpani", bar = 39, notes = "g2:2> g2:1 g2:1 g2:2> -:10" },
  { "bass", bar = 39, chords = "G", bass = "R...............", floor = 28 },
  { "drums", bar = 39, bars = 1, hits = { [57] = "X...............", [36] = "X..............." } },
  { "harp", bar = 39, notes = "-:4 g5:1 d5:1 b4:1 g4:1 d5:1 b4:1 g4:1 d4:1 g4:4" },
})

-- The eye of the storm: his melody in the major.
local EYE = "C|G|Am|F|C|G|F|G"
add({
  { "flute", bar = 40, level = 112, notes = "c5:4 g4:2 c5:2 e5:4> d5:2 c5:2|d5:6 b4:2 g4:8"
    .. "|c5:4 a4:2 c5:2 e5:4> g5:2 e5:2|f5:6 e5:2 c5:8|c5:4 g4:2 c5:2 g5:4> f5:2 e5:2|d5:6 g5:2 b5:8"
    .. "|a5:4 g5:2 f5:2 c6:8|b5:8 g5:8" },
  { "harp", bar = 40, chords = EYE, run = HARP, floor = 48, level = 88 },
  { "bass", bar = 40, chords = EYE, bass = "R.......r.......", floor = 28 },
  { "strings", bar = 44, chords = "C|G|F|G", hold = 1, floor = 60, level = 84 },
  { "horn", bar = 44, level = 70, notes = "e4:16|d4:8 g4:8|f4:8 a4:8|g4:8 b4:8" },
  { "drums", bar = 40, bars = 1, hits = { [57] = "x..............." } },
  { "drums", bar = 44, bars = 4, hits = { [42] = "o...o...o...o.-." } },
})

-- It comes back, higher each time.
local BACK = "Gm|Eb|A|A"
add({
  { "horn", bar = 48, level = 106, notes = "c4:4 g3:2 c4:2 eb4:8>|eb4:4 c4:2 eb4:2 ab4:8>|f4:4 c4:2 f4:2 ab4:8>"
    .. "|bb4:4 f4:2 bb4:2 d5:8>|d5:4 bb4:2 d5:2 g5:8>|eb5:4 bb4:2 eb5:2 g5:8>|a4:4> e5:4> c#5:4> e5:4>|a4:16>" },
  { "trumpet", bar = 52, level = 102, notes = "bb4:4 g4:2 bb4:2 d5:8>|g5:4 eb5:2 g5:2 bb5:8>"
    .. "|c#5:4> a4:4> e5:4> g5:4>|e5:8> a5:8>" },
  { "strings", bar = 49, chords = "Ab|Fm|Bb", hold = 1, floor = 55, level = 88 },
  { "bass", bar = 48, chords = "Cm|Ab|Fm|Bb", bass = EIGHTHS, floor = 28 },
  { "bass", bar = 52, chords = BACK, bass = "RrrrRrrrRrrrRrrr", floor = 28 },
  { "low", bar = 52, chords = BACK, bass = LOW_DRIVE, floor = 40 },
  { "rain", bar = 48, chords = "Cm|Ab|Fm|Bb|" .. BACK, run = CLIMB, floor = 60, level = 84 },
  { "drops", bar = 50, chords = "Fm|Bb|" .. BACK, run = DROPS, floor = 55, level = 70 },
  { "timpani", bar = 48, notes = table.concat({ boom("c3"), boom("ab2"), boom("f2"), boom("bb2"), boom("g2"),
    boom("eb3"), ("a2:2 "):rep(8), roll("a2") }, "|") },
  { "drums", bar = 48, bars = 1, hits = CRASH },
  { "drums", bar = 48, bars = 4, hits = { [36] = "X.......X......." } },
  { "drums", bar = 52, bars = 4, hits = { [36] = "X...X...X...X..." } },
  { "drums", bar = 52, bars = 2, hits = { [38] = "....x.......x.x." } },
  { "drums", bar = 54, bars = 2, hits = { [38] = { "x.x.x.x.x.x.x.x.", "xxxxxxxxXXXXXXXX" } } },
})

-- A tone up.
local HIGHER = "Dm|Bb|C|A|Dm|Gm|Bb A|Dm F"
groove(56, 8, HIGHER)
storm(56, HIGHER, FALLS, 2, 88)
add({
  { "trumpet", bar = 56, level = 112, notes = "d5:4 a4:2 d5:2 f5:4> e5:2 d5:2|f5:6 e5:2 d5:4 bb4:4"
    .. "|e5:4 c5:2 e5:2 g5:4> f5:2 e5:2|c#5:6 e5:2 a5:6 -:2|d5:4 a4:2 d5:2 a5:4> g5:2 f5:2|g5:6 f5:2 bb5:6 -:2"
    .. "|a5:4 f5:2 d5:2 g5:4 e5:2 c#5:2|d5:4 f5:4 a5:4 c6:4" },
  { "horn", bar = 56, level = 90, notes = "a4:4 f4:2 a4:2 a4:4 a4:4|d5:6 c5:2 bb4:4 f4:4"
    .. "|g4:4 g4:2 g4:2 c5:4 c5:4|a4:6 c#5:2 e5:6 -:2|a4:4 f4:2 a4:2 d5:4 d5:4|bb4:6 bb4:2 d5:6 -:2"
    .. "|d5:4 d5:2 bb4:2 c#5:4 c#5:2 a4:2|a4:4 d5:4 f5:4 a5:4" },
  { "strings", bar = 56, level = 92, notes = "-:8 d6:8|d6:8 bb5:8|c6:8 e6:8|e6:16|f6:8 d6:8|d6:16"
    .. "|d6:8 c#6:8|d6:8 -:8" },
})

-- The waves, the trumpet's, and his melody under them.
local BOTH = "Bb|F|C|Dm|Bb|F|Gm|G"
groove(64, 8, BOTH)
storm(64, BOTH, CLIMBS, 2, 88)
add({
  { "trumpet", bar = 64, level = 112, notes = "d5:6 f5:2 bb5:8|a5:6 f5:2 c5:8|e5:6 g5:2 c6:8|a5:4 g5:4 f5:8"
    .. "|d5:6 f5:2 bb5:6 c6:2|c6:6 bb5:2 a5:8|bb5:6 a5:2 g5:4 d5:4|b4:4 d5:4 g5:8>" },
  { "horn", bar = 64, level = 98, notes = "d5:4 bb4:2 d5:2 f5:4> d5:4|c5:4 a4:2 c5:2 f5:4> c5:4"
    .. "|c5:4 g4:2 c5:2 e5:4> g4:4|d5:4 a4:2 d5:2 f5:4> d5:4|d5:4 bb4:2 d5:2 f5:4> d5:4"
    .. "|c5:4 a4:2 c5:2 f5:4> a4:4|bb4:4 g4:2 bb4:2 d5:8>|g4:4 b4:4 d5:8>" },
  { "strings", bar = 65, chords = "F|C|Dm|Bb|F|Gm|G", hold = 1, floor = 67, level = 88 },
})

return {
  tempo = 84, ticks = 6, steps = 16, loop = 8, bars = 72,
  gates = { bass = 0.85, rain = 0.6, drops = 0.6, low = 0.85 },
  tracks = {
    { name = "trumpet", group = 128, voice = 56, volume = 127, pan = 72, vibrato = 2 },
    { name = "horn", group = 128, voice = 60, volume = 88, pan = 58, vibrato = 2 },
    { name = "drums", group = 128, voice = 0, volume = 73 },
    { name = "flute", group = 14, voice = 73, volume = 76, pan = 70, vibrato = 2 },
    { name = "timpani", group = 128, voice = 47, volume = 74, tune = -16 },
    { name = "bass", group = 128, voice = 33, volume = 77 },
    { name = "strings", group = 128, voice = 48, volume = 72, pan = 48 },
    { name = "harp", group = 19, voice = 46, volume = 70, pan = 86 },
    { name = "rain", chip = SongChips.square(1, 1, 3), volume = 66, pan = 36 },
    { name = "drops", chip = SongChips.square(2, 1, 3), volume = 60, pan = 92 },
    { name = "low", chip = SongChips.saw(), volume = 54 },
  },
  parts = parts,
}
