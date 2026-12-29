-- The game plays five recordings at once and no more: a stroke that finds no
-- place is lost, or takes the place of the one before it.  The game's own songs
-- never ask for more, so of the strokes of one moment only those that fit stay,
-- the ones that matter first.
local folder = (...):gsub("[^.]+$", "")
local GscDrums = require(folder .. "GscDrums")

local GscRoom = {}

local VOICES = 5
local ENOUGH = 0.5 -- of a note, to be worth it
local CRASH, HARD, TOM, LIGHT, SHAKEN = 6, 5, 4, 3, 1
local WORTH = { [GscDrums.CRASH] = CRASH, [36] = HARD, [38] = HARD, [43] = TOM, [47] = TOM, [50] = TOM,
  [39] = LIGHT, [40] = LIGHT }
local SNARE, RIM = 38, 40

local function worth(stroke) return (WORTH[stroke.key] or SHAKEN) * 1000 + stroke.level end

-- How many recordings sound at each tick.
local function busy(others)
  local out = {}
  for _, notes in ipairs(others) do
    for _, note in ipairs(notes) do
      for tick = note.at, note.at + note.length - 1 do out[tick] = (out[tick] or 0) + 1 end
    end
  end
  return out
end

-- The strokes by moment, without the rim that a snare covers.
local function moments(strokes)
  local out, hasSnare = {}, {}
  for _, stroke in ipairs(strokes) do hasSnare[stroke.at] = hasSnare[stroke.at] or stroke.key == SNARE end
  for _, stroke in ipairs(strokes) do
    if stroke.key ~= RIM or not hasSnare[stroke.at] then
      out[stroke.at] = out[stroke.at] or {}
      table.insert(out[stroke.at], stroke)
    end
  end
  return out
end

-- The strokes that fit beside `others`, lists of notes in ticks.
function GscRoom.fit(strokes, others)
  local taken, out = busy(others), {}
  for at, together in pairs(moments(strokes)) do
    table.sort(together, function(a, b) return worth(a) > worth(b) end)
    for i = 1, math.min(#together, math.max(1, VOICES - (taken[at] or 0))) do out[#out + 1] = together[i] end
  end
  return out
end

-- The strokes without those, but a cymbal, that one of `kettledrums` covers where
-- there would be no voice left for who gives body.
function GscRoom.covered(strokes, kettledrums, others)
  local taken, struck, out = busy(others), {}, {}
  for _, note in ipairs(kettledrums) do struck[note.at] = true end
  for _, stroke in ipairs(strokes) do
    local isFull = struck[stroke.at] and (taken[stroke.at] or 0) >= VOICES - 1
    if not isFull or stroke.key == GscDrums.CRASH then out[#out + 1] = stroke end
  end
  return out
end

-- `notes`, who only gives body, without what would silence the last stroke
-- beside `others`: a note ends there, and is left out when little remains.
function GscRoom.yield(notes, strokes, others)
  local taken, out = busy(others), {}
  for _, note in ipairs(notes) do
    local finish = note.at + note.length
    for _, stroke in ipairs(strokes) do
      local isFull = (taken[stroke.at] or 0) >= VOICES - 1
      if isFull and stroke.at >= note.at then finish = math.min(finish, stroke.at) end
    end
    if finish - note.at >= note.length * ENOUGH then
      note.length = finish - note.at
      out[#out + 1] = note
    end
  end
  return out
end

return GscRoom
