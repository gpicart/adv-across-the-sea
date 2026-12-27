-- The three voices of a song of Crystal, put in order before it is arranged:
-- all of them going round together, and who sings, who goes along and who has
-- the bass at each moment, since they change places.
local GscVoices = {}

local BEAT = 48 -- units
local LONGEST = 640 * BEAT -- of what goes round
local OCTAVE = 12

local function nameOf(note, at)
  return at .. " " .. (note.key or note.kit * 16 + note.drum) .. " " .. note.length
end

-- The channel's round begun as early as it can be: a whole round, then bars.
-- What comes before it has to be what the round ends with, no more and no
-- less: a voice that joins late is silent until then.
local function earliest(channel, bar)
  local period, last = channel.finish - channel.loop, channel.loop
  local isThere, first = {}, 0
  for _, note in ipairs(channel.notes) do isThere[nameOf(note, note.at)] = true end
  for _, note in ipairs(channel.notes) do
    local before = note.at - period
    if note.at < last and not isThere[nameOf(note, note.at + period)] then
      first = math.max(first, note.at + note.length)
    elseif before >= 0 and before < last and not isThere[nameOf(note, before)] then
      first = math.max(first, before + 1)
    end
  end
  while last - period >= first do last = last - period end
  while last - bar >= first do last = last - bar end
  return last, period
end

local function divisor(a, b) return b == 0 and a or divisor(b, a % b) end

local NOISE = 4

-- Where the whole song goes back to and from; no `loop` when it ends.  The
-- drums go round when the voices do.
local function together(score, bar)
  local loop, period, finish = nil, 1, 0
  for number, channel in pairs(score.channels) do
    if channel.loop then
      channel.loop, channel.period = earliest(channel, bar)
    end
    if channel.loop and number ~= NOISE then
      loop = math.max(loop or 0, channel.loop)
      local both = period * channel.period / divisor(period, channel.period)
      period = both <= LONGEST and both or math.max(period, channel.period)
    end
    finish = math.max(finish, channel.finish)
  end
  return loop, loop and loop + period or finish
end

local function copy(note, at, finish)
  local out = {}
  for key, value in pairs(note) do out[key] = value end
  out.at, out.length = at, math.min(note.length, finish - at)
  return out
end

local function unrolled(channel, finish)
  local out = {}
  for _, note in ipairs(channel.notes) do
    if note.at < finish and (not channel.loop or note.at < channel.loop + channel.period) then
      out[#out + 1] = copy(note, note.at, finish)
    end
  end
  if not channel.loop then return out end
  local round, turn = #out, 1
  local first = 1
  while first <= round and out[first].at < channel.loop do first = first + 1 end
  while first <= round and out[first].at + turn * channel.period < finish do
    for i = first, round do
      local at = out[i].at + turn * channel.period
      if at < finish then out[#out + 1] = copy(out[i], at, finish) end
    end
    turn = turn + 1
  end
  return out
end

-- The song with every channel written from 0 to `finish`.
function GscVoices.straight(score, bar)
  local loop, finish = together(score, bar)
  local out = { loop = loop, finish = finish, channels = {} }
  for number, channel in pairs(score.channels) do out.channels[number] = unrolled(channel, finish) end
  return out
end

-- How high a channel is, how loud, and how much it sings, from one moment to another.
local function look(notes, from, to)
  local keys, time, count, volume = 0, 0, 0, 0
  for _, note in ipairs(notes or {}) do
    if note.at >= from and note.at < to then
      keys, time, count = keys + note.key * note.length, time + note.length, count + 1
      volume = volume + (note.volume or 0)
    end
  end
  if count == 0 then return nil end
  return { height = keys / time, sings = math.min(1, time / (to - from)), pace = count * BEAT / (to - from),
    volume = volume / count }
end

local LOW_VOICE, HOLDS, HURRY = 66, 5, 3.2
local WAVE, WAVES = 3, 4 -- the wave has the bass more often than the squares
local function lowest(seen, before)
  local best
  for number, voice in pairs(seen) do
    local height = voice.height - (before == number and HOLDS or 0) - (number == WAVE and WAVES or 0)
    if height < LOW_VOICE and (not best or height < best.height) then best = { number = number, height = height } end
  end
  return best and best.number
end

local QUIETER = 4 -- what each step of volume is worth, in keys
-- How much quieter a square is than the other one: who only ornaments is.
local function behind(seen, number)
  if number == WAVE then return 0 end
  local other = seen[3 - number]
  return other and math.max(0, other.volume - seen[number].volume) or 0
end

-- The higher of the others, if it does not run all the time and is not there
-- just to adorn.
local function singer(seen, bass, before)
  local best
  for number, voice in pairs(seen) do
    if number ~= bass then
      local score = voice.height + 6 * voice.sings - OCTAVE * math.max(0, voice.pace - HURRY)
        + (before == number and HOLDS or 0) + (number == 2 and 1 or 0)
        - QUIETER * behind(seen, number)
      if not best or score > best.score then best = { number = number, score = score } end
    end
  end
  return best and best.number
end

-- Who is who among those that are heard, `before` being who was until now.
local function cast(seen, before)
  local now = { bass = lowest(seen, before.bass) }
  now.lead = singer(seen, now.bass, before.lead)
  for number = 1, 3 do
    if seen[number] and number ~= now.bass and number ~= now.lead then
      now[now.second and "third" or "second"] = number
    end
  end
  return now
end

-- What sounds from one moment to another, also what was struck before.
local function heardAt(notes, from, to)
  local out = {}
  for _, note in ipairs(notes or {}) do
    if note.at < to and note.at + note.length > from then
      local start, stop = math.max(from, note.at), math.min(to, note.at + note.length)
      out[#out + 1] = { at = start, length = stop - start, key = note.key, volume = note.volume }
    end
  end
  return out
end

-- They may change places in the middle of a window: a tune that ends in its
-- first bar, on the channel that has the bass from then on.  It shows in that
-- the bass is an octave over somebody else.
local function swapped(song, now, from, to)
  if not now.bass then return now end
  local seen, under = {}, math.huge
  for number = 1, 3 do
    seen[number] = look(heardAt(song.channels[number], from, to), from, to)
    if seen[number] and number ~= now.bass then under = math.min(under, seen[number].height) end
  end
  local bass = seen[now.bass]
  return bass and bass.height >= under + OCTAVE and cast(seen, {}) or now
end

local function deal(song, out, now, from, to)
  for role, number in pairs(now) do
    for _, note in ipairs(song.channels[number] or {}) do
      if note.at >= from and note.at < to then out[role][#out[role] + 1] = note end
    end
  end
end

-- { lead = notes, second = notes, bass = notes }, and `third` when nobody has
-- the bass.  `length` is how often they can change places, and `step`, shorter,
-- how often it is looked whether they did; `roles`, when given, says who is who
-- all the time, as { lead = 2, second = 1, bass = 3 }.
function GscVoices.roles(song, length, roles, step)
  local out, before = { lead = {}, second = {}, third = {}, bass = {} }, {}
  for from = 0, song.finish - 1, length do
    local seen, now = {}, roles
    if not now then
      for number = 1, 3 do seen[number] = look(song.channels[number], from, from + length) end
      now = cast(seen, before)
      before = now
    end
    for at = from, from + length - 1, step or length do
      local to = math.min(from + length, at + (step or length))
      deal(song, out, not roles and step and swapped(song, now, at, to) or now, at, to)
    end
  end
  return out
end

return GscVoices
