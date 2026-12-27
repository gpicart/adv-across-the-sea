-- Which chord there is under a song at each moment, found from its notes: the
-- songs of Crystal have three voices and never say it.
--
-- GscHarmony.find(notes, length, finish) goes by stretches of `length` and
-- gives a list of { root, third, fifth }, from 0 (C) to 11; `third` is 3 or 4
-- and `fifth` 6, 7 or 8 over the root.
local GscHarmony = {}

local KINDS = {
  { third = 4, fifth = 7, cost = 0 }, { third = 3, fifth = 7, cost = 0 },
  { third = 3, fifth = 6, cost = 0.12 }, { third = 4, fifth = 8, cost = 0.25 },
}
local OUTSIDE, SEVENTH = -0.55, 0.1 -- what a note is worth that is not of the chord
local ROOT, THIRD, FIFTH = 1.15, 1, 0.85
local CHANGE = 0.22 -- how much better the next chord has to be than going on
local LOW = 0.5 -- the lowest note tells more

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

local function worth(row, root, kind)
  if row.total == 0 then return 0 end
  local score = -kind.cost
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
local function path(rows)
  local best, from = {}, {}
  for i, row in ipairs(rows) do
    local previous, top = best, 1
    for c = 2, i > 1 and #CHORDS or 1 do if previous[c] > previous[top] then top = c end end
    best, from[i] = {}, {}
    for c, chord in ipairs(CHORDS) do
      local stays = i == 1 or previous[c] >= previous[top] - CHANGE
      from[i][c] = stays and c or top
      best[c] = (i == 1 and 0 or stays and previous[c] or previous[top] - CHANGE) + worth(row, chord.root, chord.kind)
    end
  end
  return best, from
end

function GscHarmony.find(notes, length, finish)
  local rows = weigh(notes, length, math.ceil(finish / length))
  local best, from = path(rows)
  local at, out = 1, {}
  for c = 2, #CHORDS do if best[c] > best[at] then at = c end end
  for i = #rows, 1, -1 do
    local chord = CHORDS[at]
    out[i] = { root = chord.root, third = chord.kind.third, fifth = chord.kind.fifth }
    at = from[i][at]
  end
  return out
end

-- Its notes from `floor` up, `count` of them.
function GscHarmony.keys(chord, floor, count)
  local inside, out, key = {}, {}, floor
  for _, step in ipairs({ 0, chord.third, chord.fifth }) do inside[(chord.root + step) % 12] = true end
  while #out < count do
    if inside[key % 12] then out[#out + 1] = key end
    key = key + 1
  end
  return out
end

-- Its lowest root from `floor` up.
function GscHarmony.root(chord, floor) return floor + (chord.root - floor) % 12 end

return GscHarmony
