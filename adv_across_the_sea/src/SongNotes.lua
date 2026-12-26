-- A song written as text, turned into notes.  A part of a song names its
-- track and the bar it starts at (from 0), and is one of these:
--
--   notes = "c5:4 g4:2> -:2|..."   a melody: note, octave and length in steps;
--                      - is silence, > stronger, < softer, ' short, _ held to
--                      the next one.  Bars are parted by |, here and below
--   chords = "Cm|Ab G" what the parts below play on: chords of the same length
--                      in each bar
--     bass = "R.r."    the chord's root on each step that is not a dot, louder
--                      with R; o its octave, f its fifth
--     run = { 1, 3 }   one of the chord's notes a step, over and over, from the
--                      lowest at or over `floor`; 0 is silence
--     hold = 2         its lowest notes for as long as it lasts
--   hits = { [36] = "X..." }       drums by key, for `bars` bars; a list of
--                      patterns goes one bar each
--
-- `level` is how hard they are played (127 at most), `floor` the lowest key.
local SongNotes = {}

local PITCH = { c = 0, d = 2, e = 4, f = 5, g = 7, a = 9, b = 11 }
local SHIFT = { ["#"] = 1, b = -1, [""] = 0 }
local CHORDS = { [""] = { 0, 4, 7 }, m = { 0, 3, 7 } }
local HITS = { x = 92, X = 118, o = 66, ["-"] = 46 }
local ROOT, ACCENT, OTHER = 98, 112, 98
local STRONGER, SOFTER, FIRST_OF_RUN = 1.18, 0.78, 1.12
local LEVEL, GATE, SHORT, HELD = 100, 0.92, 0.45, 0.97

function SongNotes.key(name)
  local letter, shift, octave = name:match("^([a-g])([#b]?)(%d)$")
  assert(letter, "not a note: " .. name)
  return 12 * (tonumber(octave) + 1) + PITCH[letter] + SHIFT[shift]
end

local function bars(text) return (text .. "|"):gmatch("([^|]*)|") end

-- The keys of a chord from `floor` up, `count` of them, and its lowest root.
function SongNotes.chord(name, floor, count)
  local letter, shift, kind = name:match("^([A-G])([#b]?)(.*)$")
  local root = PITCH[letter:lower()] + SHIFT[shift]
  local inside, out, key = {}, {}, floor
  for _, step in ipairs(assert(CHORDS[kind], "not a chord: " .. name)) do inside[(root + step) % 12] = true end
  while #out < count do
    if inside[key % 12] then out[#out + 1] = key end
    key = key + 1
  end
  return out, floor + (root - floor) % 12
end

-- `put(step, length, key, level, gate)` for each of these.
local function melody(song, part, put)
  local start = part.bar * song.steps
  for bar in bars(part.notes) do
    local at = 0
    for name, length, marks in bar:gmatch("([^%s:]+):(%d+)(%S*)") do
      local level = marks:find(">") and STRONGER or marks:find("<") and SOFTER or 1
      local gate = marks:find("'") and SHORT or marks:find("_") and 1 or nil
      if name ~= "-" then
        put(start + at, tonumber(length), SongNotes.key(name), (part.level or LEVEL) * level, gate)
      end
      at = at + tonumber(length)
    end
    assert(at == song.steps, ("a bar of %d steps: %s"):format(at, bar))
    start = start + song.steps
  end
end

local function bass(part, start, length, name, put)
  local _, root = SongNotes.chord(name, part.floor, 1)
  local keys = { R = root, r = root, o = root + 12, f = root + 7 }
  for step = 0, length - 1 do
    local mark = part.bass:sub(step + 1, step + 1)
    if keys[mark] then put(start + step, 1, keys[mark], mark == "R" and ACCENT or mark == "r" and ROOT or OTHER) end
  end
end

local function run(part, start, length, name, put)
  local keys = SongNotes.chord(name, part.floor, 6)
  for step = 0, length - 1 do
    local at = step % #part.run
    local key = keys[part.run[at + 1]]
    if key then put(start + step, 1, key, part.level * (at == 0 and FIRST_OF_RUN or 1)) end
  end
end

local function hold(part, start, length, name, put)
  for _, key in ipairs((SongNotes.chord(name, part.floor, part.hold))) do
    put(start, length, key, part.level, HELD)
  end
end

local function accompany(song, part, put)
  local play = part.bass and bass or part.run and run or hold
  local start = part.bar * song.steps
  for bar in bars(part.chords) do
    local names = {}
    for name in bar:gmatch("%S+") do names[#names + 1] = name end
    local length = song.steps / #names
    for i, name in ipairs(names) do play(part, start + (i - 1) * length, length, name, put) end
    start = start + song.steps
  end
end

local function drums(song, part, put)
  for bar = 0, part.bars - 1 do
    for key, patterns in pairs(part.hits) do
      local pattern = type(patterns) == "table" and patterns[bar % #patterns + 1] or patterns
      for step = 0, song.steps - 1 do
        local level = HITS[pattern:sub(step + 1, step + 1)]
        if level then put((part.bar + bar) * song.steps + step, 1, key, level) end
      end
    end
  end
end

local function inOrder(a, b)
  if a.at ~= b.at then return a.at < b.at end
  if a.key ~= b.key then return a.key < b.key end
  return a.level < b.level
end

-- A closed hat that falls on another drum is not heard, and takes a voice.
local HAT = 42
local function withoutHiddenHats(notes)
  local others, out = {}, {}
  for _, note in ipairs(notes) do others[note.at] = others[note.at] or note.key ~= HAT end
  for _, note in ipairs(notes) do
    if note.key ~= HAT or not others[note.at] then out[#out + 1] = note end
  end
  return out
end

-- The notes of each track, by name and in order: { at, length, key, level },
-- in ticks.
function SongNotes.read(song)
  local out = {}
  for _, track in ipairs(song.tracks) do out[track.name] = {} end
  for _, part in ipairs(song.parts) do
    local notes, gate = assert(out[part[1]], part[1]), song.gates[part[1]] or GATE
    local function put(step, length, key, level, own)
      notes[#notes + 1] = {
        at = step * song.ticks, length = math.max(1, math.floor(length * song.ticks * (own or gate) + 0.5)),
        key = key, level = math.min(127, math.floor(level)),
      }
    end
    local read = part.notes and melody or part.hits and drums or accompany
    read(song, part, put)
  end
  out.drums = out.drums and withoutHiddenHats(out.drums)
  for _, notes in pairs(out) do table.sort(notes, inOrder) end
  return out
end

return SongNotes
