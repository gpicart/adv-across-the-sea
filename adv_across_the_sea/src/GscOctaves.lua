-- In which octave each one plays.  Every instrument has keys where it is at
-- home, but the tune has to stay over who goes along with it when Crystal
-- wrote it so: a harp over a horn leaves the song without a melody.
local folder = (...):gsub("[^.]+$", "")
local GscBand = require(folder .. "GscBand")

local GscOctaves = {}

local SLICE = 12 -- units
local COVERED = 60 -- what a tune that is always covered costs, in keys away from home
local AWAY = 9 -- the same, of an octave more for a chip, that is at home anywhere

-- The key of each slice of time.
local function line(notes)
  local out = {}
  for _, note in ipairs(notes) do
    for i = math.floor(note.at / SLICE), math.floor((note.at + note.length - 1) / SLICE) do out[i] = note.key end
  end
  return out
end

-- How much of the time that both sound `under` is over `tune`, moved by `by`.
local function covered(tune, under, by)
  local over, both = 0, 0
  for i, key in pairs(under) do
    if tune[i] then
      both = both + 1
      if key + by > tune[i] then over = over + 1 end
    end
  end
  return both > 0 and over / both or 0
end

local function cost(instrument, notes, shift, own)
  return instrument.home and GscBand.cost(instrument, notes, shift) or shift ~= own and AWAY or 0
end

-- The octaves for one that goes along, and what they cost, with the tune
-- moved by `moved`.  `up` is what all of the song goes up.
local function below(instrument, notes, tune, moved, up)
  local own = GscBand.shift(instrument, notes)
  local lines, best, least = { line(tune), line(notes) }, own, math.huge
  local written = covered(lines[1], lines[2], 0)
  for _, more in ipairs({ 0, -12, -24 }) do
    local shift = own + more
    local over = math.max(0, covered(lines[1], lines[2], shift + up - moved) - written)
    local all = cost(instrument, notes, shift + up, own + up) + COVERED * over
    if all < least then best, least = shift, all end
  end
  return best, least
end

-- What the tune goes up or down by, for `instrument` to sing it at home and
-- `other`, who plays `notes`, to have a place under it.
function GscOctaves.lead(instrument, tune, other, notes, up)
  local own = GscBand.shift(instrument, tune)
  if not other or #notes == 0 or #tune == 0 then return own end
  local best, least = own, math.huge
  for _, more in ipairs({ 0, 12 }) do
    local _, under = below(other, notes, tune, own + more + up, up)
    local all = cost(instrument, tune, own + more + up, own + up) + under
    if all < least then best, least = own + more, all end
  end
  return best
end

function GscOctaves.second(instrument, notes, tune, moved, up)
  if #notes == 0 or #tune == 0 then return GscBand.shift(instrument, notes) end
  return (below(instrument, notes, tune, moved, up))
end

return GscOctaves
