-- The voice under a tune that makes a fanfare of it: the game's own jingles
-- never have a single harp or trumpet, but two or three in a chord.  It takes
-- its notes from what the others play at that moment, so it is never out of
-- the harmony.
local GscChorus = {}

local NEAREST, FARTHEST = 3, 9 -- keys under the tune

-- The keys of the scale that `voices`, lists of notes, play while a note lasts.
local function around(note, voices)
  local out, finish = {}, note.at + note.length
  for _, notes in ipairs(voices) do
    for _, other in ipairs(notes) do
      if other.at < finish and other.at + other.length > note.at then out[other.key % 12] = true end
    end
  end
  return out
end

-- Keys that others strike with a note, by key.
function GscChorus.struck(note, tracks)
  local out = {}
  for _, track in ipairs(tracks) do
    for _, other in ipairs(track.notes) do
      if other.at == note.at then out[other.key] = true end
    end
  end
  return out
end

local function nearest(note, keys, up, taken)
  for key = note.key - NEAREST, note.key - FARTHEST, -1 do
    if keys[(key - up) % 12] and not taken[key] then return key end
  end
end

local TRIADS = { { 0, 4, 7 }, { 0, 3, 7 } } -- the major ones first

-- What is said of the triad on `root`, how much, and what it lacks.
local function compare(keys, root, triad)
  local said, lacking = 0, {}
  for _, step in ipairs(triad) do
    local key = (root + step) % 12
    if keys[key] then said = said + 1 else lacking[key] = true end
  end
  return said, lacking
end

-- The note that makes a triad of the two that are heard, if one does.
local function lackingOf(keys)
  local count = 0
  for _ in pairs(keys) do count = count + 1 end
  for _, triad in ipairs(count == 2 and TRIADS or {}) do
    for root = 0, 11 do
      local said, lacking = compare(keys, root, triad)
      if said == 2 then return lacking end
    end
  end
  return {}
end

-- The key under one of the tune, or nil when nothing goes with it.  Not one of
-- `taken`, that is heard already: then it is what their triad still lacks.
function GscChorus.under(note, voices, up, taken)
  taken = taken or {}
  local keys = around(note, voices)
  local key = nearest(note, keys, up, taken)
  if key then return key end
  keys[(note.key - up) % 12] = true
  return nearest(note, lackingOf(keys), up, taken)
end

return GscChorus
