-- Reads one channel of a Crystal song as notes.  Time is in units, 48 to a
-- quarter note in nearly every song, and does not depend on the tempo.
--
--   GscScore.read(audio, song) gives
--     { tempo = <units: 256 / tempo a frame>, channels = { [number] = {
--         notes = { { at, length, key, volume, fade, wave, duty } ... },
--         loop, finish } } }
--
-- `key` is as in MIDI; the noise has `kit` and `drum` instead.  What sounds
-- from `loop` to `finish` goes round and round; without `loop` the channel
-- ends at `finish`.
local GscScore = {}

local LOWEST = 24 -- the key of a C of octave 0
local OCTAVES = 8
local STEPS = 200000 -- of a channel that never ends
local LONGEST = 48 * 4 * 400

local Reader = {}
Reader.__index = Reader

function Reader:byte()
  local value = self.audio:byte(self.bank, self.address)
  self.address = self.address + 1
  return value
end

function Reader:word()
  local low = self:byte()
  return low + self:byte() * 256
end

-- What a note depends on, to know whether a place is reached the same way.
function Reader:state()
  return table.concat({ self.octave, self.length, self.volume, self.fade, self.wave, self.duty, self.shift,
    self.kit or -1 }, " ")
end

local function signed(value, size) return value >= size / 2 and value - size or value end

local COMMANDS = {}

COMMANDS[0xD8] = function(self) -- how long a step is, and how it sounds
  self.length = self:byte()
  if self.number ~= 4 then COMMANDS[0xDC](self) end
end
COMMANDS[0xD9] = function(self)
  local value = self:byte()
  self.shift = value % 16 - 12 * math.floor(value / 16)
end
COMMANDS[0xDA] = function(self)
  local high = self:byte()
  self:onTempo(high * 256 + self:byte())
end
COMMANDS[0xDB] = function(self) self.duty = self:byte() % 4 end
COMMANDS[0xDC] = function(self)
  local value = self:byte()
  self.volume, self.fade = math.floor(value / 16), value % 16
  if self.number == 3 then self.volume, self.wave = math.floor(value / 16) % 4, value % 16 end
end
COMMANDS[0xDE] = function(self) self.duty = self:byte() % 4 end
COMMANDS[0xE3] = function(self)
  if self.kit then self.kit = nil else self.kit = self:byte() end
end
COMMANDS[0xF0] = COMMANDS[0xE3]
COMMANDS[0xE9] = function(self) self:onTempo(self.score.tempo + signed(self:byte(), 256)) end
COMMANDS[0xFA] = function(self) self.condition = self:byte() end
COMMANDS[0xFB] = function(self)
  local wanted, target = self:byte(), self:word()
  if self.condition == wanted then self.address = target end
end
COMMANDS[0xFC] = function(self) self:goBack(self:word()) end
COMMANDS[0xFD] = function(self)
  local from = self.address
  local count, target = self:byte(), self:word()
  if count == 0 then return self:goBack(target) end
  self.rounds[from] = (self.rounds[from] or count) - 1
  if self.rounds[from] > 0 then self.address = target else self.rounds[from] = nil end
end
COMMANDS[0xFE] = function(self)
  local target = self:word()
  self.calls[#self.calls + 1] = self.address
  self.address = target
end
COMMANDS[0xFF] = function(self)
  self.address = table.remove(self.calls)
  self.done = not self.address
end

-- What the others take with them, which means nothing here.
local ARGUMENTS = { [0xDD] = 1, [0xDF] = 0, [0xE0] = 2, [0xE1] = 2, [0xE2] = 1, [0xE4] = 1, [0xE5] = 1, [0xE6] = 2,
  [0xE7] = 1, [0xE8] = 1, [0xEB] = 2, [0xEE] = 2, [0xEF] = 1 }

function Reader:onTempo(value)
  self.tempos[#self.tempos + 1] = { at = self.now, tempo = value }
  self.score.tempo = value
end

-- For ever from here to `target`: the end, when it was there in the same way.
-- It may have come with another octave, and then it goes round once more.
function Reader:goBack(target)
  local key = target .. " " .. self:state()
  local before = self.seen[key]
  if before then
    self.loop, self.done = before, before < self.now
    self.done = true
    if before == self.now then self.loop = nil end
    return
  end
  self.seen[key], self.address = self.now, target
end

function Reader:note(byte)
  local step, units = math.floor(byte / 16), (byte % 16 + 1) * self.length
  local out = { at = self.now, length = units, volume = self.volume, fade = self.fade, wave = self.wave,
    duty = self.duty }
  if self.number == 3 then out.fade = nil end -- the wave does not fade: what comes there is its shape
  self.now = self.now + units
  if step == 0 then return end
  if self.number == 4 then
    if not self.kit then return end
    out.kit, out.drum = self.kit, step
  else
    out.key = LOWEST + 12 * (OCTAVES - self.octave) + step - 1 + self.shift - (self.number == 3 and 12 or 0)
  end
  self.notes[#self.notes + 1] = out
end

function Reader:step()
  -- Where it may come back to, with what it has at that moment; not in the
  -- middle of what is said a number of times.
  local key = self.address .. " " .. self:state()
  if #self.calls == 0 and not next(self.rounds) and not self.seen[key] then self.seen[key] = self.now end
  local byte = self:byte()
  if byte < 0xD0 then
    self:note(byte)
  elseif byte < 0xD8 then
    self.octave = byte % 8
  elseif COMMANDS[byte] then
    COMMANDS[byte](self)
  else
    self.address = self.address + (ARGUMENTS[byte] or 0)
  end
end

local function channel(audio, score, row)
  local self = setmetatable({
    audio = audio, score = score, bank = row.bank, address = row.address, number = row.number,
    octave = 0, length = 1, volume = 15, fade = 0, wave = 0, duty = 0, shift = 0,
    now = 0, notes = {}, tempos = score.tempos, seen = {}, rounds = {}, calls = {},
  }, Reader)
  for _ = 1, STEPS do
    if self.done or self.now > LONGEST then break end
    self:step()
  end
  return { notes = self.notes, loop = self.loop, finish = self.now }
end

function GscScore.read(audio, song)
  local score = { tempo = 256, tempos = {}, channels = {} }
  for _, row in ipairs(audio:channels(song)) do score.channels[row.number] = channel(audio, score, row) end
  score.tempo = score.tempos[1] and score.tempos[1].tempo or 256
  return score
end

return GscScore
