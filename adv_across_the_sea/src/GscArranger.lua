-- A song of Crystal for the band of GscBand.lua.  Its notes come from the
-- player's import; what is added here is who plays them, the chords under
-- them, the bass where there was none, and the drums.
--
-- `row`, a row of src/GscSongs.lua:
--
--   beats    of a bar (4), and `half`, how long a chord lasts, in beats (2)
--   intro    who plays each role before the song gets going, by its name
--   turn     bars until the song turns: the next one sings, and the drums say
--            so (8)
--   lead     who sings; a list takes turns.  `also` sings along: { who,
--            octave, how loud, when }: true is in every other turn, and a name
--            while that one has the tune
--   second, bass, tenor   who goes along, who has the bass, and who plays the
--            bass where it was written, over it
--   thirds   the song counts each beat in three: a pattern is a bar in thirds
--            then, for sixteenths would trip over the tune
--   roles    which channel is each, when it is not found right by itself
--   window   bars after which they may change places (4)
--   split    where the channel of the bass also strikes the chords: from this
--            key up, it is a third voice, where Crystal has it
--   floor    the lowest key of a recording that sings: what is under it is only
--            for the square that sings along
--   chorus   who sings under the tune, in its chord
--   parts    what is added: { who, pattern, floor =, notes =, level = }.  A
--            pattern is a bar in sixteenths: a number is that note of the
--            chord, x is `notes` of them at once, one for each `who` when
--            it is a list, r is its root, and = holds what sounds.  A single
--            note is the one that the song says the least.  `from` is the turn
--            where it joins, from 0, and `on` is for every other turn: 0 or 1
--   drums    a rhythm of src/GscDrums.lua, or a list: one for each turn, and
--            the last one for the rest
--   beaten   the drums strike with the tune: for a jingle, that is too short for
--            a rhythm
--   crash    a cymbal when the song turns; a number is the turn it begins with,
--            and "opening" is only for before the song gets going
--   mix      how loud the recordings are and where: a name of MIXES
--   enters   the bar where what is added begins, if not with the round
--   covers   a kettledrum stands for the stroke that falls with it, where that
--            leaves a voice for the horn under the trumpet
--   level    of all of it; `up`, in keys
local folder = (...):gsub("[^.]+$", "")
local GscBand = require(folder .. "GscBand")
local GscBody = require(folder .. "GscBody")
local GscChorus = require(folder .. "GscChorus")
local GscDrums = require(folder .. "GscDrums")
local GscHarmony = require(folder .. "GscHarmony")
local GscOctaves = require(folder .. "GscOctaves")
local GscRoom = require(folder .. "GscRoom")
local GscVoices = require(folder .. "GscVoices")

local GscArranger = {}

local BEAT, STEP = 48, 12 -- units, of a quarter and of a sixteenth
local THIRD = 16 -- of a quarter in three, which is how a jig counts
local FRAMES = 59.7275 -- a second
local LOUDEST = 127
local VOLUME = { lead = 92, chorus = 60, also = 48, second = 60, third = 60, bass = 82, tenor = 34, part = 40,
  drums = 74, hiss = 46 }
local PAN = { lead = 66, also = 84, second = 34, third = 94, bass = 64, tenor = 90, drums = 62 }
-- The recordings as the game's own songs mix them: not one much louder than the
-- rest, whatever it is, and near the middle.  `lowest` is how hard the bass is
-- played: Crystal's may be at half of what it has; `chip` is for the chip's, and
-- with `isDry` nothing hisses.
local MIXES = {
  battle = { lead = 80, second = 80, third = 80, bass = 80, tenor = 80, part = 89, drums = 80,
    pans = { lead = 70, second = 56, part = 50 } },
  place = { lead = 80, chorus = 56, second = 62, third = 62, bass = 86, tenor = 40, part = 46, drums = 70,
    lowest = 92, chip = 1.3, pans = { lead = 64, chorus = 84, second = 44, third = 82, part = 84 } },
  -- After a victory the tune is over all the rest, and it is bright.
  feast = { lead = 92, chorus = 60, second = 60, third = 60, bass = 82, part = 40, drums = 74,
    pans = { part = 50 } },
  jingle = { lead = 90, chorus = 76, second = 70, third = 70, bass = 80, part = 80, drums = 70, isDry = true,
    pans = { lead = 64, chorus = 34, second = 94, third = 94, also = 24 } },
}
local SIDES = { 98, 28, 108, 20 } -- of what is added
local HISS = { [GscDrums.HAT] = { "hat", 80 }, [GscDrums.OPEN] = { "open", 76 } } -- and the key
local ACCENT, FIRST, BETWEEN = 1, 1.1, 0.9 -- on a beat, the first of a bar, and off them
local RISE = 0.008 -- louder for each key over the middle of what is sung
local FALL, SOFTEST = 0.04, 0.55 -- softer for each key over what is `sweet`, and how much at the most
local DRAWN, CLIPPED = 0.97, 0.9 -- how much of its length a note lasts
local SHORTEST = 9 -- units
local OVER = 1.15 -- how much harder than Crystal says the tune is played, as the game does
local AGAIN = 0.6 -- of its length, before the same key again
local STRUCK = 96 -- how hard what is added is played

local Work = {}
Work.__index = Work

-- How loud a role is played by an instrument.
function Work:loudness(role, instrument)
  local mix = MIXES[self.row.mix] or {}
  local own = instrument.isChip and VOLUME[role] * instrument.level * (mix.chip or 1)
  local mixed = mix[role] and mix[role] * (instrument.share or 1)
  return (own or mixed or VOLUME[role] * instrument.level) * (self.row.level or 1)
end

-- `share`: how much of what its role has.
function Work:track(role, name, who, share, pan)
  local found = self.tracks[name]
  if found then return found end
  local instrument = assert(GscBand.INSTRUMENTS[who], who)
  local loud = self:loudness(role, instrument) * share
  local track = { name = name, instrument = instrument, notes = {}, group = instrument.group, voice = instrument.voice,
    chip = instrument.chip, tune = instrument.tune, pan = pan or 64,
    breathes = not instrument.short and not name:find("^bass"),
    isSteady = not (instrument.isChip or instrument.short) and (role == "lead" or role == "second" or role == "third"),
    volume = math.min(LOUDEST, math.floor(loud + 0.5)), force = math.max(1, loud / LOUDEST) }
  self.tracks[name], self.order[#self.order + 1] = track, track
  return track
end

function Work:put(track, at, length, key, level)
  if at >= self.finish then return end
  length = math.min(length, self.finish - at)
  local on = at % self.bar == 0 and FIRST or at % BEAT == 0 and ACCENT or BETWEEN
  if track.isSteady then on = ACCENT end
  track.notes[#track.notes + 1] = { at = at, length = length, key = GscBand.key(track.instrument, key),
    level = math.max(1, math.min(LOUDEST, math.floor(level * on * track.force + 0.5))) }
end

-- Which turn of the song a moment is in, from 0; it begins with the round
-- and what comes before is of the first.
function Work:turnAt(at)
  return math.max(0, math.floor((at - self.start) / (self.bar * self.turn)))
end

-- How long a note of Crystal is heard: the fast ones die before their end.
function Work:heard(note)
  local length = note.length
  if note.fade and note.fade > 0 and note.fade < 8 and note.volume then
    length = math.min(length, note.volume * note.fade / 64 * FRAMES * 256 / self.tempo)
  end
  length = math.max(length, math.min(note.length, SHORTEST))
  return length * (length < note.length and CLIPPED or DRAWN)
end

-- How hard it is played: the wave has four levels, the squares sixteen.
local WAVE_LEVELS = { [0] = 0, 100, 74, 58 }
local function force(note, number)
  if number == 3 then return WAVE_LEVELS[note.volume] or 100 end
  return 58 + 3.2 * math.min(15, note.volume)
end

-- Who plays each note of a role, taking turns.
-- `only`: see `also` in a row.
local function shared(self, role, names, only, opener)
  local out = {}
  for _, note in ipairs(self.voices[role]) do
    local turn = self:turnAt(note.at)
    local name = opener and note.at < self.enters and opener or names[turn % #names + 1]
    if not only or only == true and turn % 2 == 1 or only == self:player("lead", self.row.lead or "flute", note.at) then
      out[name] = out[name] or {}
      table.insert(out[name], note)
    end
  end
  return out
end

local function middle(notes)
  local keys = 0
  for _, note in ipairs(notes) do keys = keys + note.key end
  return keys / math.max(1, #notes)
end

-- Each of them once, also who comes back in a later turn: twice would be the
-- same note two times over.
local function withOpener(names, opener)
  local out, isIn = {}, {}
  local function add(name)
    if name and not isIn[name] then out[#out + 1], isIn[name] = name, true end
  end
  add(opener)
  for _, name in ipairs(names) do add(name) end
  return out
end

function Work:side(role)
  local mix = MIXES[self.row.mix]
  return mix and mix.pans[self.layer or role] or PAN[self.layer or role] or PAN[role]
end

-- Who plays a role at a moment, when the row names a list or only one.
function Work:player(role, names, at)
  local intro = self.row.intro
  if intro and intro[role] and at < self.enters then return intro[role] end
  return type(names) == "table" and names[self:turnAt(at) % #names + 1] or names
end

-- The notes by who has the tune while they sound.
function Work:byLeader(notes)
  local out = {}
  for _, note in ipairs(notes) do
    local name = self:player("lead", self.row.lead or "flute", note.at)
    out[name] = out[name] or {}
    table.insert(out[name], note)
  end
  return out
end

-- Notes with the keys they are moved by: a list of { notes, shift }.  The tune
-- looks for its octave first, and who goes along finds one under it.  `only`
-- is who a square is for: it plays the very same keys, because an octave under
-- it the square is what is heard, and not the recording.
function Work:octaves(role, name, instrument, notes, up, only)
  if role == "lead" and not self.layer then
    local along = self.row.second ~= false and self:byLeader(self.voices.second)[name] or {}
    local other = along[1] and self:player("second", self.row.second or "guitar", along[1].at)
    local moved = GscOctaves.lead(instrument, notes, GscBand.INSTRUMENTS[other or ""], along, up)
    self.tunes[name] = { notes = notes, moved = moved + up }
    return { { notes, moved } }
  elseif self.layer == "also" and self.tunes[only] then
    return { { notes, self.tunes[only].moved - up } }
  elseif role ~= "second" then
    return { { notes, GscBand.shift(instrument, notes) } }
  end
  local out = {}
  for leader, group in pairs(self:byLeader(notes)) do
    local tune = self.tunes[leader] or { notes = {}, moved = 0 }
    out[#out + 1] = { group, GscOctaves.second(instrument, group, tune.notes, tune.moved, up) }
  end
  return out
end

-- How much louder the bass is played than it is written.
function Work:lift(role, notes)
  local lowest = role == "bass" and not self.layer and (MIXES[self.row.mix] or {}).lowest
  if not lowest or #notes == 0 then return 1 end
  local all = 0
  for _, note in ipairs(notes) do all = all + force(note, note.number) end
  return math.max(1, lowest * #notes / all)
end

-- What is left of a key for who is shrill high up.
local function sweetened(instrument, key)
  return math.max(SOFTEST, 1 - FALL * math.max(0, key - (instrument.sweet or key)))
end

-- How long each of `notes` lasts, by who plays them.  As in the game, a voice
-- that is held goes on until the next note, and only takes a breath before the
-- same key again.  A jingle is one chord after another, and those stay whole.
function Work:lengths(instrument, notes)
  local out, isHeld = {}, not (instrument.isChip or instrument.short or self.row.mix == "jingle")
  for i, note in ipairs(notes) do
    local next = notes[i + 1]
    local touches = next and next.at <= note.at + note.length
    out[note] = self:heard(note)
    if isHeld and touches and next.key == note.key then
      out[note] = math.min(out[note], note.length * AGAIN)
    elseif isHeld and touches and out[note] >= note.length * DRAWN then
      out[note] = note.length
    end
  end
  return out
end

-- `stays`: it is not moved to where the instrument is at home.
function Work:sing(role, who, share, shift, only, stays)
  local names = type(who) == "table" and who or { who }
  local opener = self.row.intro and not self.layer and self.row.intro[role]
  local parts = shared(self, role, names, only, opener)
  for _, name in ipairs(withOpener(names, opener)) do
    local notes = parts[name] or {}
    local track = self:track(self.layer or role, role .. (self.layer or "") .. name, name, share, self:side(role))
    local singer = GscBand.INSTRUMENTS[only] or track.instrument
    local center, lift = middle(notes), self:lift(role, notes)
    local moved = stays and { { notes, 0 } } or self:octaves(role, name, track.instrument, notes, shift, only)
    local rise = track.isSteady and 0 or RISE
    if track.isSteady and role == "lead" and not self.layer then lift = lift * OVER end
    for _, part in ipairs(moved) do
      local lengths = self:lengths(track.instrument, part[1])
      GscBand.sing(singer, part[1], shift + part[2], function(note, key)
        if role == "lead" and not self.layer and key < (self.row.floor or 0) then return end
        self:put(track, note.at, lengths[note], key,
          force(note, note.number) * lift * (1 + rise * (note.key - center)) * sweetened(singer, key))
      end)
    end
  end
end

local BASS_LOW, BASS_HIGH = 38, 50 -- where the bass is a bass

-- The bass of Crystal is high, for a small speaker: it goes down as a whole,
-- so it keeps its jumps.
function Work:bassShift()
  local keys, time = 0, 0
  for _, note in ipairs(self.voices.bass) do keys, time = keys + note.key * note.length, time + note.length end
  if time == 0 then return 0 end
  local height, shift = keys / time, 0
  while height + shift > BASS_HIGH do shift = shift - 12 end
  while height + shift < BASS_LOW do shift = shift + 12 end
  return shift
end

-- Does the bass play anything from a moment to another?
function Work:isBassed(from, to)
  for _, note in ipairs(self.voices.bass) do
    if note.at < to and note.at + note.length > from then return true end
  end
  return false
end

-- The roots of the chords, where nobody has the bass.
function Work:roots(who)
  local track
  for i, chord in ipairs(self.chords) do
    local at = (i - 1) * self.half
    if at >= self.enters and not self:isBassed(at, at + self.half) and self:sounds(at) then
      track = track or self:track("bass", "bass" .. who, who, 1, PAN.bass)
      local root = GscHarmony.root(chord, BASS_LOW)
      self:put(track, at, self.half * 0.7, root, 92)
      local again = self.row.thirds and 5 / 6 or 3 / 4 -- of the chord: its last step
      if self.row.drums then self:put(track, at + self.half * again, self.half * (0.97 - again), root, 80) end
    end
  end
end

-- Is anything of the song itself heard around a moment?
function Work:sounds(at)
  return self.busy[math.floor(at / self.half)] == true
end

-- The note of a chord that the song itself says the least, from `floor` up,
-- and that is not beside one that it does say.
local BESIDE = 4 -- how much worse that is
function Work:missing(at, chord, floor)
  local first = math.floor(at / self.half) * 12
  local function said(key) return self.said[first + key % 12] or 0 end
  local best, least
  for _, key in ipairs(GscHarmony.keys(chord, floor, 3)) do
    local time = said(key) + BESIDE * (said(key - 1) + said(key + 1))
    if not best or time < least then best, least = key, time end
  end
  return best
end

-- The keys that a mark of a pattern strikes.
function Work:struck(mark, at, chord, part)
  local floor = part.floor or 60
  if mark == "r" then return { GscHarmony.root(chord, floor) } end
  if mark ~= "x" then
    local keys = GscHarmony.keys(chord, floor, tonumber(mark))
    return { keys[#keys] }
  end
  if part.notes == 1 then return { self:missing(at, chord, floor) } end
  return GscHarmony.keys(chord, floor, part.notes or 2)
end

-- Where a part added is: the recordings of a mix have their own place.
function Work:sideOf(index, who)
  local mix = MIXES[self.row.mix]
  return mix and not GscBand.INSTRUMENTS[who].isChip and mix.pans.part or SIDES[index]
end

local function isIn(part, turn)
  return turn >= (part.from or 0) and (not part.on or turn % 2 == part.on)
end

-- Where what is added ends: in a jingle, with the last thing that is sung.
function Work:lastStrike()
  local tune = self.voices.lead
  return self.row.mix == "jingle" and #tune > 0 and tune[#tune].at or self.finish - 1
end

local HOLD = "="
function Work:figure(index, part)
  local pattern, names = part[2], type(part[1]) == "table" and part[1] or { part[1] }
  for at = self.enters, self:lastStrike(), self.step do
    local step = math.floor(at / self.step) % #pattern + 1
    local mark = pattern:sub(step, step)
    local chord = self.chords[math.floor(at / self.half) + 1]
    if mark ~= "." and mark ~= HOLD and chord and self:sounds(at) and isIn(part, self:turnAt(at)) then
      local length = (1 + #pattern:match("^=*", step + 1)) * self.step * (part.gate or DRAWN)
      for i, key in ipairs(self:struck(mark, at, chord, part)) do
        local who = names[i] or names[#names]
        local track = self:track("part", "part" .. index .. who, who, part.level, self:sideOf(index, who))
        self:put(track, at, length, key, STRUCK)
      end
    end
  end
end

local FAMILY = { [40] = 38, [39] = 38, [46] = 42, [53] = 42, [54] = 42 }

-- The rhythm of a turn of the song.
function Work:rhythmOf(turn)
  local names = self.row.drums
  if type(names) == "table" then names = names[math.max(1, math.min(#names, turn + 1))] end
  return names and GscDrums.RHYTHMS[names]
end

-- A snare under each short note of the tune, a kick under the long ones, and a
-- cymbal with the last.
function Work:beaten(put)
  local tune = self.voices.lead
  for i, note in ipairs(tune) do
    local isLong = note.length >= BEAT
    put(note.at, isLong and GscDrums.KICK or GscDrums.SNARE, isLong and 104 or 92)
    if i == #tune then put(note.at, GscDrums.CRASH, 92) end
  end
end

function Work:drums()
  local drums = self:track("drums", "drums", "drums", self.row.beat or 1, PAN.drums)
  local there, taken = {}, {}
  local isAlone = self.row.drums and self:rhythmOf(0).isAlone
  local function put(at, key, level)
    local track = drums
    if at < 0 or at >= self.finish or taken[at .. " " .. key] then return end
    taken[at .. " " .. key] = true
    local hiss = HISS[key]
    if hiss and (MIXES[self.row.mix] or {}).isDry then return end
    if hiss then track, key = self:track("hiss", hiss[1], hiss[1], 1), hiss[2] end
    self:put(track, at, isAlone and 2 * STEP or STEP, key, level)
  end
  for _, note in ipairs(isAlone and {} or self.played) do
    local family = FAMILY[note.key] or note.key
    if note.at >= self.start then there[family] = (there[family] or 0) + 1 end
    put(note.at, note.key, note.level)
  end
  if self.row.beaten then self:beaten(put) end
  if self.row.drums then self:rhythm(put, function(key) return (there[FAMILY[key] or key] or 0) > 8 end) end
end

-- A rhythm without what Crystal's drums play already, and its last bar.
local function ownPart(rhythm, isThere)
  local own = {}
  for key, pattern in pairs(rhythm) do
    if type(key) == "number" and (rhythm.isWhole or not isThere(key)) then own[key] = pattern end
  end
  return own, next(rhythm.fill) and (rhythm.isWhole or not isThere(38)) and rhythm.fill or own
end

function Work:rhythm(put, isThere)
  local isOpening = self.row.crash == "opening"
  local crash = tonumber(self.row.crash) or self.row.crash and not isOpening and 0 or math.huge
  for at = self.enters, self.finish - 1, self.bar do
    local bar = math.floor((at - self.start) / self.bar)
    local isLast = (bar + 1) % self.turn == 0 or at + self.bar >= self.finish
    local turn = self:turnAt(at)
    local own, fill = ownPart(self:rhythmOf(turn), isThere)
    if self:sounds(at) or self:sounds(at + self.bar / 2) then
      GscDrums.bar(isLast and fill or own, bar, at, self.step, put)
      if turn >= crash and (bar % self.turn == 0 or at == self.enters) then put(at, GscDrums.CRASH, 88) end
    end
  end
  if self.enters > 0 and (crash <= 0 or isOpening) then self:opening(put) end
end

-- Until the song gets going, a cymbal and the snares that come closer: more
-- would cover what runs.
function Work:opening(put)
  put(0, GscDrums.CRASH, 92)
  for at = 0, self.enters - 1, self.bar do put(at, 36, 92) end
  local opening = self.row.thirds and GscDrums.OPENING_IN_THIRDS or GscDrums.OPENING
  GscDrums.bar(opening, 0, self.enters - self.bar, self.step, put)
end

-- What the harmony is found from: all that is sung, and less what runs.
function Work:listen()
  local all, busy, said = {}, {}, {}
  for number = 1, 3 do
    for _, note in ipairs(self.song.channels[number] or {}) do
      note.number = number
      all[#all + 1] = { at = note.at, length = note.length, key = note.key, weight = number == 3 and 1.2 or 1 }
      for i = math.floor(note.at / self.half), math.floor((note.at + note.length - 1) / self.half) do
        busy[i] = true
        said[i * 12 + note.key % 12] = (said[i * 12 + note.key % 12] or 0) + note.length
      end
    end
  end
  self.busy, self.said = busy, said
  self.chords = GscHarmony.find(all, self.half, self.finish)
end

-- Everything later by `by` units, so that bars begin where they are counted.
local function delay(song, by)
  for _, notes in pairs(song.channels) do
    for _, note in ipairs(notes) do note.at = note.at + by end
  end
  song.loop, song.finish = song.loop and song.loop + by, song.finish + by
end

-- In a jingle nobody strikes alone after the chord: Crystal's wave says its
-- last key again to let it die, and here it holds the one that it has.
local function held(notes, tune)
  local out, strikes = {}, {}
  for _, note in ipairs(tune) do strikes[note.at] = true end
  for _, note in ipairs(notes) do
    local last = out[#out]
    if last and last.key == note.key and last.at + last.length == note.at and not strikes[note.at] then
      last.length = last.length + note.length
    else
      out[#out + 1] = note
    end
  end
  return out
end

local function inTime(a, b) return a.at < b.at end

-- What the channel of the bass says from the key `split` up goes to `third`.
local function splitBass(voices, split)
  local bass = {}
  for _, note in ipairs(voices.bass) do
    table.insert(note.key < split and bass or voices.third, note)
  end
  voices.bass = bass
  table.sort(voices.third, inTime)
end

local function prepare(score, row)
  local beats = row.beats or 4
  local bar = beats * BEAT
  local song = GscVoices.straight(score, bar)
  local origin = row.origin and row.origin * BEAT or (song.loop or 0) % bar
  local by = (bar - origin) % bar
  delay(song, by)
  local self = setmetatable({ row = row, song = song, bar = bar, half = (row.half or beats / 2) * BEAT,
    turn = row.turn or 8, tempo = score.tempo, start = song.loop or by, finish = song.finish, by = by,
    tracks = {}, order = {}, tunes = {} }, Work)
  self.start = math.floor(self.start / bar + 0.5) * bar
  self.step = row.thirds and THIRD or STEP
  self.enters = row.enters and row.enters * bar or math.min(self.start, 2 * bar)
  self:listen()
  self.voices = GscVoices.roles(song, bar * (row.window or 4), row.roles, self.half)
  if row.split then splitBass(self.voices, row.split) end
  if row.mix == "jingle" then
    for _, role in ipairs({ "third", "bass" }) do self.voices[role] = held(self.voices[role], self.voices.lead) end
  end
  self.played = GscDrums.played(song.channels[4] or {})
  return self
end

-- Who plays again what another has: the tune, and the bass where it was written.
function Work:layers(up)
  local also, tenor = self.row.also, self.row.tenor
  self.layer = "also"
  if also then self:sing("lead", also[1], also[3] or 1, up + 12 * (also[2] or 0), also[4]) end
  self.layer = "tenor"
  if tenor then self:sing("bass", tenor, 1, up) end
  self.layer = nil
end

-- One more under the tune, note by note, with what is missing of its chord.
function Work:chorus(who, up)
  local voices = { self.voices.second, self.voices.third, self.voices.bass }
  local others = { unpack(self.order) }
  local track = self:track("chorus", "chorus" .. who, who, 1, self:side("chorus"))
  for _, tune in ipairs(others) do
    for _, note in ipairs(tune.name:find("^lead") and not tune.instrument.isChip and tune.notes or {}) do
      local key = GscChorus.under(note, voices, up, GscChorus.struck(note, others))
      if key then
        track.notes[#track.notes + 1] = { at = note.at, length = note.length, key = key, level = note.level }
      end
    end
  end
end

-- Who gives body to a tune that is thin alone.  It goes before the drums: where
-- both want the last voice, the end of a stroke is missed less than the horn.
function Work:body()
  local lists, tunes, pads = {}, {}, {}
  for _, track in ipairs(self.order) do
    if track.name:find("^part") and track.breathes then pads[#pads + 1] = track.notes end
    if not track.instrument.isChip and track.name ~= "drums" then lists[#lists + 1] = track.notes end
    if track.name:find("^lead") and not track.name:find("^leadalso") and track.instrument.under then
      tunes[#tunes + 1] = track
    end
  end
  for _, tune in ipairs(tunes) do
    local who, share = tune.instrument.under[1], tune.instrument.under[2]
    self:track("lead", "body" .. who, who, share, self:side("lead")).notes = GscBody.under(tune.notes, lists, pads)
  end
end

function Work:arrange()
  local row = self.row
  local up = row.up or 0
  self:sing("lead", row.lead or "flute", row.leads or 1, up)
  local shift = self:bassShift()
  if row.bass ~= false then
    self:sing("bass", row.bass or "fretless", row.low or 1, shift + up, nil, true)
    self:roots(row.bass or "fretless")
  end
  if row.second ~= false then
    self:sing("second", row.second or "guitar", row.seconds or 1, up)
    self:sing("third", row.third or row.second or "guitar", row.seconds or 1, up, nil, row.split ~= nil)
  end
  self:layers(up)
  if row.chorus then self:chorus(row.chorus, up) end
  for index, part in ipairs(row.parts or {}) do self:figure(index, part) end
  if row.mix ~= "jingle" then self:body() end
  -- The last, so that they never take the voice of another.
  if row.drums or row.beaten or #self.played > 0 then self:drums() end
end

local function inOrder(a, b)
  if a.at ~= b.at then return a.at < b.at end
  return a.key < b.key
end

-- Units to the ticks of the game's own songs: two to one.
local function ticks(units) return math.floor(units / 2 + 0.5) end

-- One recording that plays the same key in two tracks sounds hollow and takes
-- two voices: the first keeps it.  And a key that comes again ends the one
-- before.
local function tidy(tracks, notes)
  local taken = {}
  for _, track in ipairs(tracks) do
    local list, last = {}, {}
    local who = track.instrument
    taken[who] = taken[who] or {}
    for _, note in ipairs(notes[track.name]) do
      local mark = note.at * 128 + note.key
      if not taken[who][mark] then
        list[#list + 1], taken[who][mark] = note, true
        local before = last[note.key]
        if before then before.length = math.min(before.length, note.at - before.at) end
        last[note.key] = note
      end
    end
    notes[track.name] = list
  end
end

-- The drums, only where there is a voice left for them, and who gives body only
-- where one stroke still fits beside it.  With `covers` a kettledrum stands for
-- the stroke that falls with it.
local function makeRoom(tracks, notes, covers)
  if not notes.drums then return end
  local others, bodies, kettledrums = {}, {}, {}
  for _, track in ipairs(tracks) do
    local list = notes[track.name]
    if track.name:find("^body") then
      bodies[#bodies + 1] = track.name
    elseif track.name ~= "drums" and not track.instrument.isChip then
      others[#others + 1] = list
      if track.instrument == GscBand.INSTRUMENTS.timpani then kettledrums = list end
    end
  end
  if covers then notes.drums = GscRoom.covered(notes.drums, kettledrums, others) end
  for _, name in ipairs(bodies) do
    notes[name] = GscRoom.yield(notes[name], notes.drums, others)
    others[#others + 1] = notes[name]
  end
  notes.drums = GscRoom.fit(notes.drums, others)
  table.sort(notes.drums, inOrder)
end

local function finished(self, score)
  local notes, tracks = {}, {}
  for _, track in ipairs(self.order) do
    local list = {}
    for _, note in ipairs(track.notes) do
      local at = ticks(note.at - self.by)
      if at >= 0 then
        list[#list + 1] = { at = at, length = math.max(1, ticks(note.length)), key = note.key, level = note.level }
      end
    end
    table.sort(list, inOrder)
    if #list > 0 then tracks[#tracks + 1], notes[track.name] = track, list end
  end
  tidy(tracks, notes)
  makeRoom(tracks, notes, self.row.covers)
  local tempos = {}
  for i = 2, #score.tempos do
    tempos[#tempos + 1] = { at = ticks(score.tempos[i].at), tempo = math.floor(9600 / score.tempos[i].tempo + 0.5) }
  end
  return { tempo = math.floor(9600 / score.tempo + 0.5), tempos = tempos, steps = 1, ticks = 1, tracks = tracks,
    loop = self.song.loop and ticks(self.song.loop - self.by), bars = ticks(self.finish - self.by) }, notes
end

-- The song as src/SongBytes.lua takes it, and its notes by track.  `score` is
-- of src/GscScore.lua.
function GscArranger.arrange(score, row)
  local self = prepare(score, row)
  self:arrange()
  return finished(self, score)
end

return GscArranger
