-- The voice an octave under one that is thin by itself.  A trumpet alone, high
-- up, sounds poor in the game's own songs too: there it always has a horn,
-- strings or another trumpet close under it.
local GscBody = {}

local VOICES = 4 -- recordings that may sound with it: there are five
local BUSY = 3 -- with more than these the drums have no voice left
local OCTAVE = 12
local DRAWN = 0.8 -- of its length: its tail would take a voice from the next one
local LOWEST = 48 -- under this key it is mud over the bass

local function overlaps(note, other)
  return other.at < note.at + note.length and other.at + other.length > note.at
end

-- How many of `lists` of notes sound at some moment of `note`.
local function around(note, lists)
  local count = 0
  for _, notes in ipairs(lists) do
    for _, other in ipairs(notes) do
      if overlaps(note, other) then
        count = count + 1
        break
      end
    end
  end
  return count
end

-- What `pad` holds goes silent while `note` sounds: it is heard the least.
local function hush(pad, note)
  for i = #pad, 1, -1 do
    local held = pad[i]
    if overlaps(note, held) then
      if held.at < note.at then held.length = note.at - held.at else table.remove(pad, i) end
    end
  end
end

-- The notes under `notes`, where there is a voice left beside `lists`, that
-- are all the recordings that sound, `notes` too.  `pads` are the ones of
-- them that only hold a chord, and make room.
function GscBody.under(notes, lists, pads)
  local out = {}
  for _, note in ipairs(notes) do
    local key = note.key - OCTAVE
    if key >= LOWEST then
      if around(note, lists) > BUSY then
        for _, pad in ipairs(pads) do hush(pad, note) end
      end
      if around(note, lists) <= VOICES then
        out[#out + 1] = { at = note.at, length = note.length * DRAWN, key = key, level = note.level }
      end
    end
  end
  return out
end

return GscBody
