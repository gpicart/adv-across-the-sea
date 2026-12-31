-- Which chord there is under a song at each moment, found from its notes: the
-- songs of Crystal have three voices and never say it.
--
-- GscHarmony.find(notes, length, finish) goes by stretches of `length` and
-- gives a list of { root, third, fifth }, from 0 (C) to 11; `third` is 3 or 4
-- and `fifth` 6, 7 or 8 over the root.  `isOurs` has the ones of the twelve
-- that the song itself plays around then: what is added never plays another.
local GscHarmony = {}

local KINDS = {
  { third = 4, fifth = 7, cost = 0 }, { third = 3, fifth = 7, cost = 0 },
  { third = 3, fifth = 6, cost = 0.12 }, { third = 4, fifth = 8, cost = 0.25 },
}
local OUTSIDE, SEVENTH = -0.55, 0.1 -- what a note is worth that is not of the chord
local ROOT, THIRD, FIFTH = 1.15, 1, 0.85
local CHANGE = 0.22 -- how much better the next chord has to be than going on
local LOW = 0.5 -- the lowest note tells more
local FOREIGN = 0.3 -- what it costs to have a note that the song does not play
local NEAR = 4 -- stretches to each side where it is looked for

-- How long each of the twelve sounds in each stretch, and which one is lowest.
local function weigh(notes, length, count)
  local out = {}
  for i = 1, count do out[i] = { total = 0, lowest = math.huge } end
  for _, note in ipairs(notes) do
    local last = note.at + note.length
    for i = math.floor(note.at / length) + 1, math.min(count, math.ceil(last / length)) do
      local row, step = out[i], note.key % 12
      local time = math.min(last, i * length) - math.max(note.at, (i - 1) * length)
      time = time * (note.weight or 1)
      row[step], row.total = (row[step] or 0) + time, row.total + time
      if note.key < row.lowest and time > length / 12 then row.lowest = note.key end
    end
  end
  return out
end

-- Which of the twelve are played around each stretch.
local function around(rows)
  local out = {}
  for i = 1, #rows do
    local isOurs = {}
    for near = math.max(1, i - NEAR), math.min(#rows, i + NEAR) do
      for step = 0, 11 do isOurs[step] = isOurs[step] or rows[near][step] ~= nil end
    end
    out[i] = isOurs
  end
  return out
end

local function foreign(isOurs, root, kind)
  local count = 0
  for _, step in ipairs({ 0, kind.third, kind.fifth }) do
    if not isOurs[(root + step) % 12] then count = count + 1 end
  end
  return count * FOREIGN
end

local function worth(row, root, kind, isOurs)
  if row.total == 0 then return 0 end
  local score = -kind.cost - foreign(isOurs, root, kind)
  for step = 0, 11 do
    local time = (row[(root + step) % 12] or 0) / row.total
    local value = step == 0 and ROOT or step == kind.third and THIRD or step == kind.fifth and FIFTH
      or (step == 10 or step == 11) and SEVENTH or OUTSIDE
    score = score + time * value
  end
  return score + (row.lowest % 12 == root and LOW or 0)
end

local CHORDS = {}
for root = 0, 11 do
  for _, kind in ipairs(KINDS) do CHORDS[#CHORDS + 1] = { root = root, kind = kind } end
end

-- The best way from the first stretch to the last, where changing costs.
local function path(rows, ours)
  local best, from = {}, {}
  for i, row in ipairs(rows) do
    local previous, top = best, 1
    for c = 2, i > 1 and #CHORDS or 1 do if previous[c] > previous[top] then top = c end end
    best, from[i] = {}, {}
    for c, chord in ipairs(CHORDS) do
      local stays = i == 1 or previous[c] >= previous[top] - CHANGE
      from[i][c] = stays and c or top
      best[c] = (i == 1 and 0 or stays and previous[c] or previous[top] - CHANGE)
        + worth(row, chord.root, chord.kind, ours[i])
    end
  end
  return best, from
end

function GscHarmony.find(notes, length, finish)
  local rows = weigh(notes, length, math.ceil(finish / length))
  local ours = around(rows)
  local best, from = path(rows, ours)
  local at, out = 1, {}
  for c = 2, #CHORDS do if best[c] > best[at] then at = c end end
  for i = #rows, 1, -1 do
    local chord = CHORDS[at]
    out[i] = { root = chord.root, third = chord.kind.third, fifth = chord.kind.fifth, isOurs = ours[i] }
    at = from[i][at]
  end
  return out
end

-- Its notes from `floor` up, `count` of them, without the foreign ones.
function GscHarmony.keys(chord, floor, count)
  local inside, out, key = { [chord.root] = true }, {}, floor
  for _, step in ipairs({ chord.third, chord.fifth }) do
    local note = (chord.root + step) % 12
    inside[note] = not chord.isOurs or chord.isOurs[note]
  end
  while #out < count do
    if inside[key % 12] then out[#out + 1] = key end
    key = key + 1
  end
  return out
end

-- Its lowest root from `floor` up.
function GscHarmony.root(chord, floor) return floor + (chord.root - floor) % 12 end

return GscHarmony
