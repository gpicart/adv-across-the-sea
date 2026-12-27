-- The game plays five recordings at once and no more: a stroke that finds no
-- place is lost, or takes the place of the one before it.  The game's own songs
-- never ask for more, so of the strokes of one moment only those that fit stay,
-- the ones that matter first.
local folder = (...):gsub("[^.]+$", "")
local GscDrums = require(folder .. "GscDrums")

local GscRoom = {}

local VOICES = 5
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

return GscRoom
