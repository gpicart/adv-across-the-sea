-- The songs of our own: what is written is what the game is given, and they
-- reach its audio.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
Kit.constants()
local Notes, Bytes, Deck = Kit.module("SongNotes"), Kit.module("SongBytes"), Kit.module("SongDeck")
local Songs = Kit.module("MapmakerSongs")
local MEETING, BATTLE = Songs.MEETING, Songs.BATTLE

-- How it is written.
t.equal(Notes.key("c4"), 60, "middle C")
t.equal(Notes.key("bb3"), 58, "a flat")
t.equal(table.concat(Notes.chord("Cm", 60, 4), " "), "60 63 67 72", "a chord from its root")
t.equal(table.concat(Notes.chord("G", 60, 3), " "), "62 67 71", "and from another note")
local small = {
  tempo = 60, ticks = 6, steps = 4, loop = 1, bars = 2, gates = {},
  tracks = { { name = "horn" }, { name = "drums" } },
  parts = {
    { "horn", bar = 0, notes = "c4:2> -:2|d4:4" },
    { "horn", bar = 1, chords = "Cm G", bass = "R.f.", floor = 24 },
    { "drums", bar = 0, bars = 2, hits = { [36] = { "X...", "...." }, [42] = "o.o." } },
  },
}
local read = Notes.read(small)
local function told(notes)
  local out = {}
  for i, note in ipairs(notes) do out[i] = note.at .. ":" .. note.key end
  return table.concat(out, " ")
end
t.equal(told(read.horn), "0:60 24:24 24:62 36:31", "a melody and a bass, in order")
t.equal(read.horn[1].level, 118, "a stronger note")
t.equal(told(read.drums), "0:36 12:42 24:42 36:42", "a hat under a drum is left out")
small.parts[1].notes = "c4:2"
t.check(not pcall(Notes.read, small), "a bar that is short is refused")

-- What the engine is given can be played and goes round.

for number, song in pairs(Songs.byNumber) do
  local tracks = Bytes.tracks(song)
  t.equal(#tracks, #song.tracks, "a track for each instrument of " .. number)
  t.check(#tracks <= 16, "no more than the player has")
  for i, bytes in ipairs(tracks) do
    local name = song.tracks[i].name
    local a, b, c, e = bytes:byte(-4, -1)
    local to = a + b * 256
    t.check(bytes:byte(-5) == 0xB2 and c == 0 and e == 0 and to > 0 and to < #bytes, name .. " goes back")
    for _, note in ipairs(Notes.read(song)[name]) do
      t.check(note.key >= 24 and note.key <= 108 and note.level > 0, name .. " can be played")
    end
  end
end

-- In the engine's audio.
local pushed, sent, started, at = {}, {}, {}, nil
local function queue(list) return {
  push = function(_, value) list[#list + 1] = value end, getCount = function() return #list end } end
local audio = {
  _worker = true, _bgmEpoch = 1, _outCh = queue(pushed), _cmdCh = queue(sent), _bgmRate = 100,
  _pack = { index = { songs = {} }, songCache = {},
    voicegroups = { [14] = {}, [19] = {}, [128] = { [0] = "drums", [60] = "horn" } } },
  install = function() return true end, pumpBgm = function() return "pumped" end,
}
function audio.playSong(id)
  if audio._bgmGen ~= id then audio._bgmGen, audio._bgmEpoch = id, audio._bgmEpoch + 1 end
  return true
end
local player = {
  BUFFER_SAMPLES = 10, SAMPLE_RATE = 100,
  start = function(pack, _, slot, id)
    slot.songId, started[#started + 1] = id, id
    return pack.songCache[id] ~= nil
  end,
  snapshotSlot = function(_, abs) return { at = abs } end, renderBuffered = function() return "sound" end,
  stopAt = function(_, _, heard) at = heard; return heard end,
}
Deck.new(audio, player, Songs.byNumber):install()
local group = audio._pack.voicegroups[audio._pack.index.songs[MEETING].voicegroupId]
t.equal(group[0], "horn", "the player's own instruments")
t.equal(group[7].type, 1, "and the sound chip's")
audio.playSong(481)
audio.pumpBgm()
t.equal(#pushed + #started, 0, "the game's songs are the engine's")
audio.playSong(MEETING)
t.equal(sent[1] and sent[1].cmd, "stop", "its thread is told to stop")
for _ = 1, 9 do t.equal(audio.pumpBgm(), "pumped", "the engine goes on") end
t.equal(#pushed, 4, "a few pieces ahead")
t.equal(pushed[4].at, 30, "one after another")
t.equal(pushed[1].epoch, audio._bgmEpoch, "that the engine takes")
audio.playSong(MEETING)
t.equal(#started, 1, "asked again, it goes on")
audio._bgmPaused, audio._bgmBaseAt = true, 17
audio.pumpBgm()
audio._bgmPaused = false
audio.pumpBgm()
t.equal(at, 17, "after a pause, from what was heard")
audio._pack.songCache = {}
audio.install()
t.check(audio._pack.songCache[BATTLE] ~= nil, "back when the engine reads its songs again")

-- Whose battles.
local given
local bridge = { start = function(_, _, _, opts) given = opts and opts.song end }
Songs.install(bridge, function(trainer) return trainer == 15001 and BATTLE or nil end)
local function songOf(opts) bridge.start(nil, nil, nil, opts); return given end
t.equal(songOf({ trainerId = 15001 }), BATTLE, "his")
t.equal(songOf({ trainerId = 15001, song = 5 }), 5, "one that has another song keeps it")
t.equal(songOf({ trainerId = 7 }), nil, "not another trainer's")
t.equal(songOf(nil), nil, "nor a wild POKéMON's")

t.finish()
