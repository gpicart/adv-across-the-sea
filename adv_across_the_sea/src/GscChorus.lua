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

-- The key under one of the tune, or nil when nothing goes with it.
function GscChorus.under(note, voices, up)
  local keys = around(note, voices)
  for key = note.key - NEAREST, note.key - FARTHEST, -1 do
    if keys[(key - up) % 12] then return key end
  end
end

return GscChorus
