-- A song's notes as the bytes the game's own songs are made of, a string for
-- each track: what the engine's src/core/game3/m4a_seq.lua reads.
local SongNotes = require((...):gsub("[^.]+$", "") .. "SongNotes")
local SongBreath = require((...):gsub("[^.]+$", "") .. "SongBreath")

local SongBytes = {}

local WAIT, NOTE = 0x80, 0xCF -- and the number of a length
local FINISH, GOTO, TEMPO, SHIFT, VOICE, VOLUME, PAN = 0xB1, 0xB2, 0xBB, 0xBC, 0xBD, 0xBE, 0xBF
local WAVE_SPEED, WAVE_DELAY, WAVE, TUNE = 0xC2, 0xC3, 0xC4, 0xC8
local VIBRATO = { speed = 44, delay = 14 }
local TREMBLE_SPEED = 24
local CENTER = 64
local LONGEST, LONGEST_NOTE = 96, 200

-- The lengths there are, and the number of each one.
local LENGTHS = { 28, 30, 32, 36, 40, 42, 44, 48, 52, 54, 56, 60, 64, 66, 68, 72, 76, 78, 80, 84, 88, 90, 92, 96 }
local NUMBER = {}
for ticks = 1, 24 do NUMBER[ticks] = ticks end
for i, ticks in ipairs(LENGTHS) do NUMBER[ticks] = 24 + i end

-- The longest one that is not over `ticks`.
local function fitting(ticks)
  ticks = math.min(ticks, LONGEST)
  while not NUMBER[ticks] do ticks = ticks - 1 end
  return ticks
end

local function newTrack() return { bytes = {}, now = 0 } end

local function write(track, ...)
  for _, byte in ipairs({ ... }) do track.bytes[#track.bytes + 1] = string.char(byte) end
end

local function waitUntil(track, tick)
  while track.now < tick do
    local ticks = fitting(tick - track.now)
    write(track, WAIT + NUMBER[ticks])
    track.now = track.now + ticks
  end
end

local function opening(track, song, index, row)
  if index == 1 then write(track, TEMPO, song.tempo) end
  write(track, SHIFT, 0, VOICE, index - 1, VOLUME, row.volume, PAN, row.pan or CENTER)
  if row.breathes then
    write(track, WAVE_SPEED, TREMBLE_SPEED)
  elseif row.vibrato then
    write(track, WAVE_SPEED, VIBRATO.speed, WAVE_DELAY, VIBRATO.delay, WAVE, row.vibrato)
  end
  if row.tune then write(track, TUNE, CENTER + row.tune) end
end

local function play(track, note)
  local whole = math.min(note.length, LONGEST_NOTE)
  local ticks = fitting(whole)
  write(track, NOTE + NUMBER[ticks], note.key, note.level)
  if whole > ticks then write(track, whole - ticks) end
end

-- When something else begins after `notes[i]`.
local function following(notes, i)
  for j = i + 1, #notes do
    if notes[j].at > notes[i].at then return notes[j].at end
  end
end

-- As it was before a note breathed.
local function rest(track, row)
  if not track.isMoved then return end
  write(track, VOLUME, row.volume, WAVE, 0)
  track.isMoved = false
end

-- The notes of a track with what they do while they sound, in order.
local function timeline(row, notes)
  if not row.breathes then return notes end
  local out = {}
  for i, note in ipairs(notes) do
    out[#out + 1] = note
    local isLast = not notes[i + 1] or notes[i + 1].at > note.at
    for _, change in ipairs(isLast and SongBreath.of(note, following(notes, i)) or {}) do out[#out + 1] = change end
  end
  return out
end

local function change(track, row, what)
  if what.tremble then write(track, WAVE, what.tremble) end
  if what.volume then write(track, VOLUME, math.max(1, math.floor(row.volume * what.volume + 0.5))) end
  track.isMoved = true
end

-- What is left to do up to a moment: the changes of tempo are the first
-- track's.
local function reach(track, song, index, tick)
  local next = index == 1 and song.tempos and song.tempos[track.tempos or 1]
  while next and next.at <= tick do
    waitUntil(track, next.at)
    write(track, TEMPO, next.tempo)
    track.tempos = (track.tempos or 1) + 1
    next = song.tempos[track.tempos]
  end
  waitUntil(track, tick)
end

local function one(song, index, row, notes)
  local track, loopsTo = newTrack(), nil
  local bar = song.steps * song.ticks
  local function loopHere()
    reach(track, song, index, song.loop * bar)
    loopsTo, track.isMoved = #track.bytes, row.breathes -- it comes from the end as that was
  end
  opening(track, song, index, row)
  for _, event in ipairs(timeline(row, notes)) do
    if song.loop and not loopsTo and event.at >= song.loop * bar then loopHere() end
    reach(track, song, index, event.at)
    if event.key then
      rest(track, row)
      play(track, event)
    else
      change(track, row, event)
    end
  end
  if song.loop and not loopsTo then loopHere() end
  assert(track.now <= song.bars * bar, row.name .. " goes on after the song")
  reach(track, song, index, song.bars * bar)
  if loopsTo then
    write(track, GOTO, loopsTo % 256, math.floor(loopsTo / 256), 0, 0)
  else
    write(track, FINISH)
  end
  return table.concat(track.bytes)
end

-- `notes`, by track, are of a song that is not written as text.  Without a
-- `loop` it is played once.
function SongBytes.tracks(song, notes)
  local out = {}
  notes = notes or SongNotes.read(song)
  for index, row in ipairs(song.tracks) do out[index] = one(song, index, row, notes[row.name]) end
  return out
end

return SongBytes
