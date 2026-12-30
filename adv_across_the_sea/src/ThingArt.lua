-- The poster of the LEAGUEs that were won, and the JUKEBOX: still while it is
-- off, and with its lights going round and its notes going up while it plays.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")

local ThingArt = { FRAMES = 9 } -- the JUKEBOX off, and then its turn

local CELL, HIGH, TOP = 16, 34, 7 -- of the JUKEBOX: with room for its notes

local POSTER_INK = { k = { 66, 41, 33 }, F = { 255, 222, 115 }, f = { 206, 148, 57 }, b = { 57, 74, 148 },
  B = { 82, 107, 189 }, y = { 255, 247, 181 }, Y = { 247, 198, 66 }, d = { 181, 115, 41 }, r = { 222, 57, 57 },
  w = { 247, 247, 247 }, R = { 189, 49, 66 }, D = { 140, 33, 57 } }
-- A cup with a POKé BALL on it, in a brass frame.
local POSTER = {
  "kkkkkkkkkkkkkkkk",
  "kFFFFFFFFFFFFFFk",
  "kFBBBBBBBBBBBBfk",
  "kFByyYYYYYYYdBfk",
  "kFyByYrrrrYdBdfk",
  "kFyByYrkkrYdBdfk",
  "kFByyYwkkwYddBfk",
  "kFbbByYwwYdBbbfk",
  "kFbbbbyYYdbbbbfk",
  "kFbbbbbYdbbbbbfk",
  "kFbbbbyYYdbbbbfk",
  "kFRRRkkkkkkRRRfk",
  "kFRwwRwwRwwRwRfk",
  "kFDDDDDDDDDDDDfk",
  "kfffffffffffffFk",
  "kkkkkkkkkkkkkkkk",
}

function ThingArt.poster()
  return Picture.draw(CELL, CELL, function(c) c:stamp(POSTER, POSTER_INK, 0, 0) end)
end

local BOX_INK = { k = { 49, 24, 33 }, w = { 206, 123, 66 }, W = { 239, 173, 99 }, d = { 140, 66, 49 },
  v = { 41, 41, 57 }, V = { 99, 99, 132 }, r = { 222, 57, 74 }, c = { 255, 239, 181 }, g = { 231, 239, 247 },
  G = { 140, 156, 181 }, o = { 239, 189, 82 }, O = { 115, 57, 41 }, s = { 66, 99, 165 }, S = { 132, 189, 239 } }
-- 1 to 4: the tubes of light.
local BOX = {
  "....kkkkkkkk....",
  "..kkWWWWWWWwkk..",
  ".kWw11222233wdk.",
  ".kw1122223333dk.",
  "kWw11kkkkkk33wdk",
  "kW11kSSssssk33dk",
  "kW1kSSvvvvssk3dk",
  "kW1kSvVvvvvsk3dk",
  "kW1ksvvrrvvsk4dk",
  "kW4ksvvrcvVsk4dk",
  "kW4kssvvvvssk4dk",
  "kW4kkkkkkkkkk4dk",
  "kW4kgggggggGk1dk",
  "kW4kgrgogSgGk1dk",
  "kW3kGGGGGGGGk1dk",
  "kW3kkkkkkkkkk1dk",
  "kW3koOoOoOoOk2dk",
  "kW3koOoOoOoOk2dk",
  "kW2koOoOoOoOk2dk",
  "kW2koOoOoOoOk2dk",
  "kW2koOoOoOoOk3dk",
  "kW2kkkkkkkkkk3dk",
  "kWwwwwwwwwwwwwdk",
  "kwdkkkkkkkkkkddk",
  "kdddddddddddddkk",
  "kkkkkkkkkkkkkkkk",
  ".kkk........kkk.",
}
local LIT = { { 255, 107, 132 }, { 255, 222, 99 }, { 115, 231, 140 }, { 107, 198, 255 } }
local DARK = { 123, 90, 107 }
local NOTE, NOTE_INK = { "..kk.", "..kwk", "..k.k", "kkk..", "kwk..", "kkk.." },
  { k = { 49, 24, 33 }, w = { 255, 239, 181 } }
local RISE = 4 -- frames it takes to go up

-- The lights of a frame: each colour goes on to the next tube.
local function inkOf(frame)
  local ink = {}
  for letter, color in pairs(BOX_INK) do ink[letter] = color end
  for tube = 1, #LIT do
    ink[tostring(tube)] = frame == 0 and DARK or LIT[(tube - math.floor((frame - 1) / 2) - 1) % #LIT + 1]
  end
  return ink
end

-- `frame`: 0 when it is off.
function ThingArt.jukebox(frame)
  return Picture.draw(CELL, HIGH, function(c)
    c:stamp(BOX, inkOf(frame), 0, TOP)
    if frame == 0 then return end
    local step = (frame - 1) % RISE
    c:stamp(NOTE, NOTE_INK, frame > RISE and 10 or 1, 5 - step * 2 + (step == 3 and 1 or 0))
  end)
end

return ThingArt
