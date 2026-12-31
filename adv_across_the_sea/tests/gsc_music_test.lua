-- The songs of Crystal for the band of Emerald, with a song of our own in
-- Crystal's language: nothing of Crystal's is here.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local _, emerald = Kit.constants()
local Audio, Score, Voices = Kit.module("GscAudio"), Kit.module("GscScore"), Kit.module("GscVoices")
local Harmony, Drums, Band = Kit.module("GscHarmony"), Kit.module("GscDrums"), Kit.module("GscBand")
local Arranger, Songs, Bytes = Kit.module("GscArranger"), Kit.module("GscSongs"), Kit.module("SongBytes")
local JohtoMusic, GscMusic = Kit.module("JohtoMusic"), Kit.module("GscMusic")
local QUARTER = 48

-- A song: C E G C in quarters over a held C, that goes round after a bar of
-- its own; what is said twice, and a drum.
local BANK, START = 0x3A, 0x4000
local HEADER = 3 * 3
local TEMPO, LENGTH, ROUND, AGAIN, CALL, DONE = 0xDA, 0xD8, 0xFD, 0xFD, 0xFE, 0xFF
local function word(address) return address % 256, math.floor(address / 256) end
local function put(out, ...) for _, byte in ipairs({ ... }) do out[#out + 1] = byte end end

local function program()
  local tune, low, hits = {}, {}, {}
  local first = START + HEADER
  put(tune, TEMPO, 0, 160, LENGTH, 12, 0xF3, 0xD4, 0x13) -- a quarter of C
  local loop = first + #tune
  put(tune, 0x13, 0x53, 0x83, 0x13, ROUND, 0, word(loop))
  local second = first + #tune
  put(low, LENGTH, 12, 0x10, 0xD6)
  local again = second + #low
  put(low, 0x17, AGAIN, 2, word(again)) -- half a bar, twice
  put(low, CALL, 0, 0, ROUND, 0, word(again))
  local sub = second + #low
  low[#low - 5], low[#low - 4] = word(sub)
  put(low, 0x13, 0x13, DONE)
  local third = second + #low
  put(hits, 0xE3, 3, LENGTH, 12, 0x43, 0x33, ROUND, 0, word(third + 4))
  local out = {}
  put(out, 0x80, word(first))
  put(out, 0x02, word(second))
  put(out, 0x03, word(third))
  for _, part in ipairs({ tune, low, hits }) do put(out, unpack(part)) end
  for i, byte in ipairs(out) do out[i] = string.char(byte) end
  local bytes = table.concat(out)
  return bytes .. ("\0"):rep(0x4000 - #bytes)
end

local function import(files)
  return { game = "crystal", read = function(_, name) return files[name] end }
end
local TABLE = ([[return { generation = 2, programFile = "programs.bin", bankOrder = { %d },
  songs = { Music_NewBarkTown = { bank = %d, address = %d }, Music_JohtoWildBattle = { bank = %d, address = %d } },
  sfx = { Sfx_Item = { bank = %d, address = %d } } }]]):format(BANK, BANK, START, BANK, START, BANK, START)
local own = import({ ["data/generated/audio.lua"] = TABLE, ["programs.bin"] = program() })

-- What is read.
t.equal(Audio.new(import({})), nil, "an import with no songs")
local audio = Audio.new(own)
local score = Score.read(audio, audio:find("Music_NewBarkTown"))
local function told(notes)
  local out = {}
  for i, note in ipairs(notes) do out[i] = note.at / QUARTER .. ":" .. (note.key or note.drum) end
  return table.concat(out, " ")
end
t.equal(score.tempo, 160, "its tempo")
t.equal(told(score.channels[1].notes), "0:72 1:72 2:76 3:79 4:72", "the tune")
t.equal(score.channels[1].loop / QUARTER, 1, "goes round after its first note")
t.equal(score.channels[1].finish / QUARTER, 5, "and is four long")
t.equal(#score.channels[3].notes >= 4, true, "what is said a number of times, and what is called")
t.equal(told(score.channels[4].notes):sub(1, 7), "0:4 1:3", "the drums")

t.equal(score.channels[3].notes[1].fade, nil, "the wave has a shape where the others have how they fade")
t.check(score.channels[1].notes[1].fade, "and the others have it")

-- All of it going round together.
local song = Voices.straight(score, 4 * QUARTER)
t.check(song.loop and song.finish > song.loop, "it goes round")
for number = 1, 3, 2 do
  local last = song.channels[number][#song.channels[number]]
  t.equal(last.at + last.length, song.finish, "channel " .. number .. " is written to the end")
end
for number, notes in pairs(song.channels) do for _, note in ipairs(notes) do note.number = number end end
local roles = Voices.roles(song, 4 * QUARTER)
t.equal(roles.lead[1].number, 1, "the high one sings")
t.equal(roles.bass[1].number, 3, "the low one is the bass")

-- The chords.
local function chordOf(...)
  local notes = {}
  for i, key in ipairs({ ... }) do notes[i] = { at = 0, length = 96, key = key } end
  local chord = Harmony.find(notes, 96, 96)[1]
  return chord.root .. " " .. chord.third .. " " .. chord.fifth
end
t.equal(chordOf(48, 64, 67), "0 4 7", "C major")
t.equal(chordOf(45, 60, 64), "9 3 7", "A minor")
t.equal(chordOf(47, 62, 65), "11 3 6", "B diminished")
local chord = { root = 9, third = 3, fifth = 7 }
t.equal(table.concat(Harmony.keys(chord, 60, 3), " "), "60 64 69", "its notes from a key up")
t.equal(Harmony.root(chord, 33), 33, "and its root")

-- What is added never plays a note that the song itself does not have.
local bare = Harmony.find({ { at = 0, length = 96, key = 48 }, { at = 0, length = 96, key = 63 } }, 96, 96)[1]
t.equal(table.concat(Harmony.keys(bare, 60, 3), " "), "60 63 72", "C and E flat alone get no G")

-- The drums and the band.
for name, rhythm in pairs(Drums.RHYTHMS) do
  local steps
  for _, part in ipairs({ rhythm, rhythm.fill }) do
    for key, patterns in pairs(part) do
      if type(patterns) ~= "table" then patterns = { patterns } end
      for _, pattern in ipairs(type(key) == "number" and patterns or {}) do
        steps = steps or #pattern
        t.equal(#pattern, steps, "a bar of " .. name)
      end
    end
  end
end
for name, instrument in pairs(Band.INSTRUMENTS) do
  local moved = 12 * (instrument.octave or 0)
  for _, key in ipairs({ 20, 60, 120 }) do
    local given = Band.key(instrument, key) + moved
    local reached = given >= instrument.low - 7 and given <= instrument.high + 7
    t.check(reached and (given - key) % 12 == 0, name .. " can play it")
  end
end
local HIGH = { { key = 90, length = 10 } }
t.equal(Band.shift(Band.INSTRUMENTS.tuba, HIGH) < 0, true, "a melody goes where the instrument is at home")
t.equal(Band.shift(Band.INSTRUMENTS.drums, HIGH), 0, "but not the drums")
local PIPE, played = { home = 68, low = 52, high = 75 }, {}
local PHRASES = { { at = 0, length = 24, key = 70 }, { at = 24, length = 48, key = 80 },
  { at = 120, length = 24, key = 70 } }
Band.sing(PIPE, PHRASES, 0, function(_, key) played[#played + 1] = key end)
t.equal(table.concat(played, " "), "58 68 70", "a phrase that is too high goes down whole, and only that one")

-- Every row can be played, also with this song.
local count = 0
for name, row in pairs(Songs.byName) do
  count = count + 1
  t.check(row.level, name .. " has its level")
  local ready, notes = Arranger.arrange(score, row)
  local tracks = Bytes.tracks(ready, notes)
  t.check(#tracks > 1 and #tracks <= 16, name .. " has no more tracks than there can be")
  for i, bytes in ipairs(tracks) do
    local track = ready.tracks[i]
    t.check(track.chip or track.group and track.voice, name .. ": an instrument for " .. track.name)
    t.check(track.volume > 0 and track.volume <= 127, name .. ": its volume")
    local to = bytes:byte(-4) + bytes:byte(-3) * 256
    t.check(bytes:byte(-5) == 0xB2 and to > 0 and to < #bytes, track.name .. " goes back")
    local last = 0
    for _, note in ipairs(notes[track.name]) do
      t.check(note.at >= last and note.key >= 0 and note.key <= 127 and note.level <= 127, name .. ": a note")
      last = note.at
    end
  end
end
t.check(count > 100, "all the songs")

-- Who opens, who joins later and the root of a chord.
local function layered(row)
  local _, made = Arranger.arrange(score, row)
  return made
end
local HELD = { "timpani", "r===============", level = 1, floor = 40 }
local layers = layered({ turn = 1, enters = 1, intro = { lead = "horn" }, lead = "flute", drums = { "soft", "epic" },
  parts = { HELD, { "strings", "x===============", level = 1, from = 200 } } })
t.check(layers.leadhorn and layers.leadflute, "one opens and another sings")
t.equal(layers.leadhorn[#layers.leadhorn].at < layers.leadflute[1].at, true, "in that order")
t.equal(layers.part1timpani[1].key % 12, 0, "the kettledrum is on the root")
t.equal(layers.part2strings, nil, "who has not joined yet is not heard")

-- A song that counts in thirds of a beat has what is added on them, and a bar
-- is as long as any other.
local jig = layered({ thirds = true, enters = 0, lead = "flute", drums = "jig",
  parts = { { "arp", "123432123432", level = 1 } } })
local THIRD, astray = 8, 0
for _, notes in ipairs({ jig.drums, jig.part1arp }) do
  for _, note in ipairs(notes) do astray = astray + (note.at % THIRD == 0 and 0 or 1) end
end
t.check(#jig.drums > 0 and #jig.part1arp > 0, "a jig has its drums and what runs")
t.equal(astray, 0, "all of it in thirds")
local function stepsOf(rhythm)
  for key, bars in pairs(rhythm) do
    if type(key) == "number" then return #(type(bars) == "table" and bars[1] or bars) end
  end
end
for name, row in pairs(Songs.byName) do
  local steps = row.thirds and 12 or 4 * (row.beats or 4)
  for _, drums in ipairs(type(row.drums) == "table" and row.drums or { row.drums }) do
    t.equal(stepsOf(Drums.RHYTHMS[drums]), steps, name .. " has a rhythm that counts as it does")
  end
end

-- A place has the tune and the bass alike, and what is added takes turns.
local violet = Songs.byName.VioletCity
local town = Arranger.arrange(score, violet)
local volumes = {}
for _, track in ipairs(town.tracks) do volumes[track.name] = track.volume end
t.check(math.abs(volumes.leadflute - volumes.bassfinger) < 10, "the bass as loud as the tune")
t.check(volumes.part1strings < volumes.leadflute, "and what is added under them")
t.check(violet.parts[1].on == 0 and violet.parts[2].on == 1, "held strings and what runs never together")
local turns = layered({ turn = 1, enters = 0, lead = { "flute", "horn" }, also = { "soft", 0, 1, "flute" },
  parts = { { "strings", "x===============", level = 1, on = 1 } } })
t.equal(#turns.leadalsosoft, #turns.leadflute, "a square goes along with the flute, and only with it")
local isUnison = true
for i, note in ipairs(turns.leadalsosoft) do isUnison = isUnison and note.key == turns.leadflute[i].key end
t.check(isUnison, "in the same octave, or the square is what is heard")
t.check(turns.part1strings[1].at >= 96, "the strings wait for their turn")

-- A flute that goes up is played softer, and so is the square with it.
local high = layered({ turn = 1, enters = 0, up = 12, lead = "flute", also = { "soft", 0, 1, "flute" } })
local plain = layered({ turn = 1, enters = 0, up = 12, lead = "strings" })
local function top(list)
  local best = list[1]
  for _, note in ipairs(list) do if note.key > best.key then best = note end end
  return best
end
local sung, square = top(high.leadflute), top(high.leadalsosoft)
t.check(sung.key > 82 and sung.level < top(plain.leadstrings).level, "the highest one is not shrill")
local crest = top(layered({ turn = 1, enters = 0, up = 12, lead = "strings", also = { "soft", 0, 1, "strings" } })
  .leadalsosoft)
t.check(square.level < crest.level, "nor its square")

-- Each note as the game plays it: as hard as the others and until the next one,
-- with a breath only before the same key again.
local legato = layered({ turn = 1, enters = 0, lead = "strings" }).leadstrings
local hardest, softest = 0, 127
for i, note in ipairs(legato) do
  local after = legato[i + 1]
  if after and after.key == note.key then
    t.check(note.at + note.length < after.at, "it takes a breath before the same key")
  end
  hardest, softest = math.max(hardest, note.level), math.min(softest, note.level)
end
t.check(hardest - softest <= 1, "no accents")

-- Who goes under a tune in a jingle takes its key from what the others play.
local Chorus = Kit.module("GscChorus")
local CHORD = { { { at = 0, length = 24, key = 41 } }, { { at = 24, length = 24, key = 60 } } }
t.equal(Chorus.under({ at = 0, length = 24, key = 81 }, CHORD, 0), 77, "the nearest one that is heard then")
t.equal(Chorus.under({ at = 24, length = 24, key = 81 }, CHORD, 0), 72, "another when it changes")
t.equal(Chorus.under({ at = 0, length = 24, key = 83 }, CHORD, 2), 79, "all of it moved, too")
t.equal(Chorus.under({ at = 48, length = 24, key = 81 }, CHORD, 0), nil, "alone, nobody")
local TWO = { { { at = 0, length = 24, key = 77 } } }
t.equal(Chorus.under({ at = 0, length = 24, key = 81 }, TWO, 0, { [77] = true }), 72, "F and A lack a C")
t.equal(Chorus.under({ at = 0, length = 24, key = 76 }, CHORD, 0, {}), nil, "and what is no triad lacks nothing")
t.equal(next(Chorus.struck({ at = 24 }, { { notes = CHORD[1] }, { notes = CHORD[2] } })), 60, "who strikes with it")

-- In a jingle nobody strikes after the tune's last chord: Crystal's wave says
-- its last key twice, and the one of a new level has no bass.
local kept = score.channels
score.channels = {
  { notes = { { at = 0, length = 16, key = 71, volume = 12 }, { at = 48, length = 96, key = 80, volume = 12 } },
    finish = 144 },
  { notes = { { at = 0, length = 16, key = 76, volume = 12 }, { at = 48, length = 96, key = 83, volume = 12 } },
    finish = 144 },
  { notes = { { at = 0, length = 8, key = 68, volume = 1 }, { at = 48, length = 40, key = 76, volume = 1 },
    { at = 88, length = 24, key = 76, volume = 1 } }, finish = 144 },
}
local _, learnt = Arranger.arrange(score, Songs.byName.Sfx_LevelUp)
local latest = 0
for _, list in pairs(learnt) do
  for _, note in ipairs(list) do latest = math.max(latest, note.at) end
end
t.equal(latest, 24, "the last chord is the last thing struck")
t.equal(learnt.basstuba, nil, "with no bass under it")
local _, badge = Arranger.arrange(score, { mix = "jingle", turn = 4, enters = 0, lead = "trumpet",
  parts = { { "timpani", "r...r...r...r...", 1, level = 1 } } })
local strikes = badge.part1timpani
t.equal(strikes[#strikes].at, 24, "nor what is added")
score.channels = kept

-- Under its floor a trumpet leaves the tune to the square.
local floored = layered({ turn = 1, enters = 0, lead = "trumpet", floor = 200, also = { "soft", 0, 1, "trumpet" } })
t.check(not floored.leadtrumpet and #floored.leadalsosoft > 0, "only the square is heard")

-- One that ends does.
score.channels = { score.channels[1] }
score.channels[1].loop = nil
local once, notes = Arranger.arrange(score, Songs.byName.Sfx_Item)
t.equal(Bytes.tracks(once, notes)[1]:byte(-1), 0xB1, "a song that is played once ends")
once.tempos = { { at = 24, tempo = 99 } }
t.check(Bytes.tracks(once, notes)[1]:find("\187\99", 1, true), "and changes its tempo")

-- Who sings, stops and comes back plays each note once.
local _, again = Arranger.arrange(score, { turn = 1, lead = { "trumpet", "horn", "trumpet" }, second = false,
  bass = false })
local seen, twice = {}, false
for _, note in ipairs(again.leadtrumpet) do twice, seen[note.at] = twice or seen[note.at], true end
t.check(next(seen) and not twice, "the first one again, only once")

-- A battle has all its recordings as loud, and none of Crystal's drums that hiss.
local combat = Arranger.arrange(score, Songs.byName.JohtoWildBattle)
local loud
for _, track in ipairs(combat.tracks) do
  if not track.instrument.isChip and not track.name:find("^body") then
    t.check(not loud or loud == track.volume, track.name .. " as loud as the others")
    loud = track.volume
  end
  t.check(track.name ~= "hat" and track.name ~= "open", "no hats")
end

-- The tune stays over who goes along with it, as it was written.
local Octaves = Kit.module("GscOctaves")
local tune, along = {}, {}
for at = 0, 336, 48 do
  tune[#tune + 1] = { at = at, length = 48, key = 72 }
  along[#along + 1] = { at = at, length = 48, key = 68 }
end
local HORN = { home = 60, low = 50, high = 90 }
local HARP = { home = 80, low = 60, high = 96 }
t.equal(Band.shift(HORN, tune), -12, "alone, the horn would go down")
t.equal(Band.shift(HARP, along), 12, "and the harp up")
local up = Octaves.lead(HORN, tune, HARP, along, 0)
t.check(68 + Octaves.second(HARP, along, tune, up, 0) < 72 + up, "together, the horn is over the harp")

-- A phrase is not moved for one note, and never broken by a short rest.
local keys = {}
local LINE = { { at = 0, length = 90, key = 70 }, { at = 90, length = 6, key = 90 },
  { at = 120, length = 48, key = 70 } }
Band.sing({ low = 60, high = 88 }, LINE, 0, function(_, key) keys[#keys + 1] = key end)
t.equal(table.concat(keys, " "), "70 90 70", "it stays")

-- Only the strokes that fit beside four recordings, what matters first.
local Room = Kit.module("GscRoom")
local KICK, SNARE, RIM, SHAKEN = 36, 38, 40, 54
local function strokes(...)
  local out = {}
  for _, key in ipairs({ ... }) do out[#out + 1] = { at = 6, length = 6, key = key, level = 90 } end
  return out
end
local four = {}
for i = 1, 4 do four[i] = { { at = 0, length = i == 4 and 6 or 24 } } end
t.equal(#Room.fit(strokes(KICK, RIM, SHAKEN), four), 2, "two voices are free once the fourth ends")
four[4][1].length = 7
local left = Room.fit(strokes(SHAKEN, RIM, KICK), four)
t.check(#left == 1 and left[1].key == KICK, "with one voice, the kick")
t.equal(#Room.fit(strokes(SNARE, RIM), {}), 1, "a snare covers the rim")

-- A horn goes an octave under a trumpet, where it is not mud and has a voice.
local Body = Kit.module("GscBody")
local function line(length, ...)
  local out = {}
  for i, key in ipairs({ ... }) do out[i] = { at = (i - 1) * length, length = length, key = key, level = 90 } end
  return out
end
local treble, deep = line(24, 72, 74), line(24, 55, 74)
t.equal(Body.under(treble, { treble }, {})[2].key, 62, "an octave under")
t.equal(#Body.under(deep, { deep }, {}), 1, "not under the bass")
local pad = line(48, 60)
local under = Body.under(treble, { treble, line(48, 1), line(48, 2), pad }, { pad })
t.check(#under == 2 and #pad == 0, "what only holds a chord makes room")
t.equal(#Body.under(treble, { treble, line(48, 1), line(48, 2), line(48, 3), line(48, 4) }, {}), 0, "with five, nobody")

-- It never takes the last voice from a stroke.
local three = { line(24, 1), line(24, 2), line(24, 3) }
local later, sooner = { { at = 20, key = SNARE } }, { { at = 6, key = SNARE } }
t.equal(#Room.yield(line(24, 60), later, three), 1, "a voice is left for both")
three[4] = line(24, 4)
t.equal(Room.yield(line(24, 60), later, three)[1].length, 20, "it ends when the stroke comes")
t.equal(#Room.yield(line(24, 60), sooner, three), 0, "or is not there")
t.equal(#Room.covered(strokes(SNARE, 57), { { at = 6 } }, three), 1, "a kettledrum covers the snare")
t.equal(#Room.covered(strokes(SNARE), { { at = 7 } }, three), 1, "that falls with it")

-- How a held note lives.
local Breath = Kit.module("SongBreath")
t.equal(#Breath.of({ at = 0, length = 12 }), 0, "a short note is left alone")
local alone, joined = Breath.of({ at = 10, length = 48 }), Breath.of({ at = 10, length = 48 }, 58)
t.check(alone[1].at > 28 and alone[1].tremble, "it trembles after a while")
t.check(alone[#alone].volume < 1, "and dies when nothing follows")
t.equal(joined[#joined].volume, nil, "but stays full until the next one")
local long = Breath.of({ at = 0, length = 96 }, 96)
local lowest = 1
for _, change in ipairs(long) do lowest = math.min(lowest, change.volume or 1) end
t.check(lowest < 0.5 and long[#long].volume > 0.8, "a long one comes back for the next")
t.equal(#Breath.of({ at = 0, length = 48 }, 4), 0, "nothing after another begins")

-- Who only adorns, higher and quieter, does not sing.
local function voice(key, volume, length)
  local out = {}
  for at = 0, 191, length do out[#out + 1] = { at = at, length = length, key = key, volume = volume } end
  return out
end
local heard = Voices.roles({ finish = 192, channels = { voice(83, 5, 24), voice(74, 9, 48), voice(50, 1, 48) } }, 192)
t.equal(heard.lead[1].key, 74, "the louder square sings")

-- Who joins late is silent until then, and is heard.
local function rounds(from, loop, finish, key)
  local out = {}
  for at = from, finish - 1, 48 do
    out[#out + 1] = { at = at, length = 48, key = key + at / 48 % 4, volume = 9, number = 1 }
  end
  return { notes = out, loop = loop, finish = finish }
end
local whole = Voices.straight({ channels = { rounds(0, 384, 768, 74), rounds(384, 384, 576, 50) } }, 192)
local late = whole.channels[2]
t.check(late[1] and late[1].at == 384, "a voice that joins late does not begin before")
t.equal(whole.finish - late[#late].at, 48, "and goes on to the end")

-- A channel that is both the bass and the chords is two players.
local both = rounds(0, 0, 384, 40)
for i, note in ipairs(both.notes) do if i % 2 == 0 then note.key = 64 end end
local _, two = Arranger.arrange({ tempo = 256, tempos = {}, channels = { rounds(0, 0, 384, 74), both } },
  { lead = "flute", second = "marimba", bass = "slap", split = 60, roles = { lead = 1, bass = 2 } })
t.check(#two.bassslap == 4 and #two.thirdmarimba == 4, "each has its notes")
for _, note in ipairs(two.bassslap) do t.check(note.key < 52, "the bass is only a bass") end

-- A tune that ends on the channel that has the bass from then on is still the tune's.
local ends = rounds(192, 0, 768, 40)
table.insert(ends.notes, 1, { at = 0, length = 192, key = 79, volume = 9 })
local begins = rounds(192, 0, 768, 79)
table.insert(begins.notes, 1, { at = 0, length = 192, key = 43, volume = 9 })
local crossed = Voices.roles({ finish = 768, channels = { ends.notes, begins.notes } }, 768, nil, 96)
t.check(crossed.lead[1].key == 79 and crossed.lead[2].key == 79 + 192 / 48 % 4, "the tune goes from one to the other")
for _, note in ipairs(crossed.bass) do t.check(note.key < 50, "and none of it is for the bass") end

-- The drums of a jingle strike with its tune.
local short = { { at = 0, length = 48, key = 74 }, { at = 48, length = 16, key = 76 },
  { at = 96, length = 96, key = 79 } }
for _, note in ipairs(short) do note.volume, note.number = 9, 1 end
local _, feast = Arranger.arrange({ tempo = 256, tempos = {}, channels = { { notes = short, finish = 192 } } },
  { mix = "jingle", lead = "trumpet", bass = false, beaten = true, turn = 4, enters = 0 })
local struck = {}
for _, note in ipairs(feast.drums) do struck[#struck + 1] = note.at .. ":" .. note.key end
t.equal(table.concat(struck, " "), "0:36 24:38 48:36 48:57", "a snare for the short one, a cymbal at the end")

-- Where each one is heard.
local Johto = Kit.module("Johto")
for _, place in ipairs(Johto.places) do
  local name = JohtoMusic.ofPlace(place.id)
  t.check(name and Songs.byName[name] or place.id:sub(1, 3) ~= "JO_", place.id .. " has a song")
end
for _, list in ipairs({ JohtoMusic.INSTEAD, JohtoMusic.JINGLES }) do
  for name, song_ in pairs(list) do
    t.check(Songs.byName[song_], song_)
    t.check(emerald.songs.byName["MUS_" .. name] or emerald.songs.byName["MUS_RG_" .. name], name .. " is a song")
  end
end
t.equal(JohtoMusic.ofBattle(16, nil, false), "JohtoWildBattle", "something wild")
t.equal(JohtoMusic.ofBattle(16, nil, true), "JohtoWildBattleNight", "at night")
t.equal(JohtoMusic.ofBattle(245, nil, true), "SuicuneBattle", "SUICUNE")
t.equal(JohtoMusic.ofBattle(nil, "LEADER"), "JohtoGymBattle", "a leader")
t.equal(JohtoMusic.ofBattle(nil, "MYSTIC"), "SuicuneBattle", "EUSINE")
t.equal(JohtoMusic.ofBattle(nil, "HIKER"), "JohtoTrainerBattle", "anybody")
t.equal(JohtoMusic.ofMeeting("BURGLAR"), "LookPokemaniac", "a thief is not of TEAM ROCKET")
for _, fight in ipairs(Johto.story.fights) do
  local kind = fight.title or fight.like or "TRAINER"
  t.check(Songs.byName[JohtoMusic.ofBattle(nil, kind)] and Songs.byName[JohtoMusic.ofMeeting(kind)], kind)
end

-- In the engine.
local calls, isHere = {}, true
local ids = emerald.songs.byName
local engine = {
  M4aPlayer = { bakeSong = function() coroutine.yield() return io.stdout end },
  Audio = { songs = function() return ids end, resolveSong = function(id) return ids[id] or id end,
    install = function() end, pumpBgm = function() end, update = function() end, pauseBgm = function() end,
    _bgmEpoch = 0, _fanfareSd = {},
    _pack = { voicegroups = setmetatable({}, { __index = function() return {} end }), songCache = {},
      index = { songs = {}, fanfares = {} } },
    playSong = function(id) calls.song = id end, playFanfare = function(id) calls.jingle = id end,
    playSe = function(id) calls.sound = id end, waitSe = function(id, _, opts) calls.wait, calls.opts = id, opts end },
  BattleBridge = { start = function(_, _, _, opts) calls.battle = opts.song end },
  TrainerSight = { encounterMusic = function() return "theirs" end },
  Trainers = { get = function() return { className = "HIKER" } end },
}
t.equal(GscMusic.new(Johto, engine, nil), nil, "without Crystal there is nothing")
local music = GscMusic.new(Johto, engine, own, function() return isHere end, function() return 12 end)
local new, wild, item = music.numbers.NewBarkTown, music.numbers.JohtoWildBattle, music.numbers.Sfx_Item
t.check(new < 0x4000 and wild < 0x4000 and item < 0x4000, "a script takes them for songs")
music:install()
engine.Audio.playSong(new)
t.equal(calls.song, new, "one of ours is played")
t.check(engine.Audio._pack.songCache[new] and not engine.Audio._pack.songCache[wild], "and read only then")
engine.BattleBridge.start(nil, nil, { species = 16 }, { wild = true })
t.equal(calls.battle, wild, "a battle has its song")
engine.BattleBridge.start(nil, nil, { species = 16 }, { wild = true, song = 5 })
t.equal(calls.battle, 5, "unless it has another")
t.equal(engine.TrainerSight.encounterMusic(1), "theirs", "who is not of Johto keeps theirs")
engine.Audio.playFanfare("MUS_OBTAIN_ITEM")
t.equal(calls.jingle, "MUS_OBTAIN_ITEM", "a jingle that is not ready is the game's")
engine.Audio.playSe("MUS_RG_CAUGHT_INTRO")
t.equal(calls.sound, "MUS_RG_CAUGHT_INTRO", "nor the one of a catch, that is a sound")
local Jingles = Kit.module("SongJingles")
local mine = setmetatable({ audio = engine.Audio, here = function() return true end, ready = { [7] = { frames = 90 } },
  of = function(_, id) return id == "MUS_RG_CAUGHT_INTRO" and 7 or nil end }, { __index = Jingles })
mine:wrapSounds()
engine.Audio.playSe("MUS_RG_CAUGHT_INTRO")
t.equal(calls.jingle, 7, "ready, it is ours")
engine.Audio.waitSe("MUS_RG_CAUGHT_INTRO")
t.check(calls.wait == 7 and calls.opts.frames == 90, "and what comes after waits for it")
engine.Audio.playSe(5)
engine.Audio.waitSe(6)
t.check(calls.sound == 5 and calls.wait == 6, "any other sound is the game's")
isHere = false
engine.BattleBridge.start(nil, nil, { species = 16 }, { wild = true })
t.equal(calls.battle, nil, "and out of Johto nothing changes")
local maps = {}
for _, place in ipairs(Johto.places) do maps[place.id] = { music = 1 } end
music:placeSongs(maps)
t.equal(maps.JO_NEW_BARK_TOWN.music, new, "a place has its song")
t.equal(maps.JO_ROUTE_29.music, 1, "or the one it had, when ours is missing")
t.finish()
