-- The poster of the LEAGUEs that were won, and the JUKEBOX: still while it is
-- off, and with its lights going round and its notes going up while it plays.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")

local ThingArt = { FRAMES = 9 } -- the JUKEBOX off, and then its turn

local CELL = 16
-- The JUKEBOX: a little wider than its cell, and with room for its notes.
local BOX = { wide = 20, high = 32, top = 6 }
ThingArt.LIFT = BOX.top / 2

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

local INK = { line = { 74, 57, 82 }, soft = { 123, 66, 74 }, top = { 255, 189, 140 },
  rim = { 255, 222, 181 }, lid = { 255, 156, 107 },
  body = { 231, 99, 74 }, side = { 189, 66, 66 }, cream = { 255, 247, 222 }, shade = { 222, 206, 173 },
  glass = { 156, 206, 239 }, shine = { 231, 247, 255 }, deep = { 107, 156, 206 }, disc = { 82, 82, 115 },
  groove = { 123, 123, 156 }, label = { 255, 214, 74 }, brass = { 255, 206, 90 }, slot = { 198, 123, 49 } }
-- The tube of light, by stretches: each colour and its edge.
local LIT = { { { 255, 239, 132 }, { 247, 198, 57 } }, { { 255, 181, 206 }, { 239, 115, 156 } },
  { { 173, 239, 181 }, { 90, 206, 140 } } }
local OFF = { { 222, 206, 214 }, { 181, 156, 173 } }
local NOTE = { "..kk.", "..kck", "..k.k", "kkk..", "kck..", "kkk.." }
local RISE, STRETCH = 4, 8 -- frames a note takes to go up; pixels of a colour of the tube

-- The front is an arch: its middle, how far each part goes from it, and the
-- lines, from the top of the box, where the glass, the keys and the cloth end.
local ARCH = { x = 9.5, y = 13, front = 9, tube = 8, inside = 5.6, glass = 4.6 }
local LINE = { corner = 5, glass = 16, keys = 20, cloth = 27, foot = 31 }

local function far(x, y)
  local across, up = x - ARCH.x, math.min(0, y - ARCH.y)
  return math.sqrt(across * across + up * up)
end

-- Whether the box, its corners cut round, has this pixel.
local function isBox(x, y)
  if x < 0 or x >= BOX.wide or y < 0 or y >= BOX.high then return false end
  local across, up = math.abs(x - ARCH.x) - (ARCH.x - LINE.corner), LINE.corner - y
  return across <= 0 or up <= 0 or across * across + up * up <= LINE.corner * LINE.corner + 3
end

local function isEdge(x, y)
  return not (isBox(x - 1, y) and isBox(x + 1, y) and isBox(x, y - 1) and isBox(x, y + 1))
end

-- How far along the tube, from its foot at the left.
local function along(x, y)
  if y >= ARCH.y then return x < ARCH.x and LINE.foot - y or 40 + y end
  return 17 + (math.atan2(y - ARCH.y, x - ARCH.x) + math.pi) * 7.3
end

local function tubeOf(x, y, distance, frame)
  local shade = distance > (ARCH.tube + ARCH.inside) / 2 and 2 or 1
  if frame == 0 then return OFF[shade] end
  return LIT[math.floor((along(x, y) + frame * #LIT * STRETCH / (ThingArt.FRAMES - 1)) / STRETCH) % #LIT + 1][shade]
end

-- Behind the glass: half a record, with its label.
local function windowOf(x, y)
  local across, down = x - ARCH.x, y - 14.5
  local distance = math.sqrt(across * across + down * down)
  if distance < 1.3 then return INK.label end
  if distance < 4.2 then return (across - down) * (across - down) < 1.5 and INK.groove or INK.disc end
  return x + y < 19 and INK.shine or x + y > 25 and INK.deep or INK.glass
end

-- The keys, and under them the cloth that the song comes out of.
local function panelOf(x, y)
  if y == LINE.glass + 1 or y == LINE.keys + 1 or y == LINE.cloth then return INK.soft end
  if y <= LINE.keys then
    if y == LINE.keys then return INK.shade end
    return y == LINE.glass + 3 and x % 2 == 0 and INK.side or INK.cream
  end
  return x % 3 == 1 and INK.slot or INK.brass
end

-- The top of the box, seen from above: lit at the back, in shade by the front.
local function lidOf(x, y, distance)
  if not isBox(x, y - 2) then return INK.rim end
  return (distance < ARCH.front + 1 or x > BOX.wide - 4) and INK.lid or INK.top
end

local function frontOf(x, y, frame)
  local distance = far(x, y)
  if y > LINE.cloth then return y == LINE.cloth + 1 and INK.lid or y == LINE.foot - 1 and INK.side or INK.body end
  if distance > ARCH.front then return lidOf(x, y, distance) end
  if distance > ARCH.tube then return x > ARCH.x and INK.side or INK.body end
  if distance > ARCH.inside then return tubeOf(x, y, distance, frame) end
  if distance > ARCH.glass then return INK.soft end
  return y <= LINE.glass and windowOf(x, y) or panelOf(x, y)
end

local function drawBox(c, frame)
  for y = 0, BOX.high - 1 do
    for x = 0, BOX.wide - 1 do
      if isBox(x, y) then c:dot(isEdge(x, y) and INK.line or frontOf(x, y, frame), x, y + BOX.top) end
    end
  end
end

-- `frame`: 0 when it is off.
function ThingArt.jukebox(frame)
  return Picture.draw(BOX.wide, BOX.top + BOX.high, function(c)
    drawBox(c, frame)
    if frame == 0 then return end
    local step = (frame - 1) % RISE
    c:stamp(NOTE, { k = INK.line, c = INK.cream }, frame > RISE and 13 or 2, math.max(0, 5 - step * 2))
  end)
end

return ThingArt
