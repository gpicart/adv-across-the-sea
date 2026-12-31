-- The garden of the National Park: a bed and urns of flowers that the wind
-- moves, an arch of roses, lamps and bins.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local ParkGarden = { FRAMES = 8 } -- as many pictures as the fountain has

local INK, WHITE = Parts.INK, Parts.WHITE
local STONE = { { 239, 247, 255 }, { 206, 214, 231 }, { 173, 181, 206 }, { 132, 140, 173 } }
local LEAF = { { 140, 214, 115 }, { 82, 173, 90 }, { 49, 123, 74 }, { 33, 82, 66 } }
local IRON = { { 123, 165, 156 }, { 66, 107, 107 }, { 41, 74, 82 } }
local GLOW = { { 255, 247, 206 }, { 255, 222, 140 } }
-- A flower: its light and its shade.
local RED, YELLOW = { { 255, 123, 115 }, { 206, 57, 74 } }, { { 255, 231, 115 }, { 231, 165, 57 } }
local PINK, PALE = { { 255, 189, 214 }, { 231, 115, 165 } }, { { 247, 247, 255 }, { 189, 198, 231 } }

-- How far to a side the wind takes what is at a column, 0 or 1.
local function wind(x, frame) return math.sin((frame / ParkGarden.FRAMES - x / 64) * 2 * math.pi) > 0.3 and 1 or 0 end

-- A tulip, `x` and `y` the middle of its foot.
local function tulip(c, tones, x, y, frame)
  local lean = wind(x, frame)
  c:box(LEAF[3], x, y - 4, 1, 5)
  c:dot(LEAF[1], x - 1, y - 2)
  c:dot(LEAF[2], x + 1, y - 1)
  c:box(tones[2], x - 1 + lean, y - 8, 3, 4)
  c:box(tones[1], x - 1 + lean, y - 8, 2, 2)
  c:dot(tones[1], x + 1 + lean, y - 8)
end

-- A round flower seen from above, `x` and `y` its middle.
local function bloom(c, tones, x, y, frame)
  x = x + wind(x, frame)
  c:box(LEAF[4], x - 2, y + 2, 6, 2)
  c:box(tones[2], x - 1, y - 2, 4, 5)
  c:box(tones[2], x - 2, y - 1, 6, 3)
  c:box(tones[1], x - 1, y - 2, 3, 2)
  c:box(tones[1], x - 2, y - 1, 3, 1)
  c:dot(tones[2], x, y - 1)
  c:dot(LEAF[1], x - 3, y + 2)
end

-- A mass of leaves in a box, darker below.
local function leaves(c, x, y, w, h, seed)
  for line = 0, h - 1 do
    for column = 0, w - 1 do
      local light = Pixels.chance(math.floor((column + line % 2) / 2), line, seed) - line / h * 0.5
      c:dot(light > 0.55 and LEAF[1] or light > 0.1 and LEAF[2] or LEAF[3], x + column, y + line)
    end
  end
end

local BED = { w = 128, h = 40, rim = 4, face = 7 }
-- Its lines of flowers: where each is, and its colours, that change along it.
local ROWS = { { 11, 0, RED, YELLOW }, { 16, 4, RED, YELLOW }, { 21, 0, PINK, PALE }, { 26, 4, PINK, PALE } }
local GROUP = 32 -- pixels of a colour

-- The front and the rim of the stone the flowers are in.
local function border(c)
  local w, h, rim, face = BED.w, BED.h, BED.rim, BED.face
  c:box(INK, 0, 4, w, h - 4)
  c:box(STONE[1], 1, 5, w - 2, h - face - 5)
  c:box(STONE[2], w - rim, 6, rim - 1, h - face - 6)
  c:box(STONE[3], 1, h - face, w - 2, face - 1)
  c:box(STONE[1], 1, h - face - 1, w - 2, 1)
  for x = 0, w - 1, 16 do
    c:box(STONE[4], x + 15, h - face, 1, face - 1)
    c:box(STONE[2], x + 7, 5, 1, rim - 1)
  end
  c:box(STONE[4], 1, h - 2, w - 2, 1)
  c:box(LEAF[4], rim, 4 + rim, w - rim * 2, h - face - rim * 2 - 1)
end

-- `frame`: which of its pictures, from 0.
function ParkGarden.bed(_, frame)
  frame = frame or 0
  return Picture.draw(BED.w, BED.h, function(c)
    border(c)
    leaves(c, BED.rim + 1, 5 + BED.rim, BED.w - BED.rim * 2 - 2, BED.h - BED.face - BED.rim * 2 - 3, 3)
    for _, row in ipairs(ROWS) do
      for x = 9 + row[2], BED.w - 9, 8 do
        bloom(c, math.floor((x - 5) / GROUP) % 2 == 0 and row[3] or row[4], x, row[1], frame)
      end
    end
  end)
end

-- What an urn holds: colour, column and line.
local BUNCH = { { PINK, 4, 11 }, { PALE, 11, 11 }, { RED, 8, 9 }, { YELLOW, 6, 14 }, { PINK, 11, 15 } }

function ParkGarden.urn(_, frame)
  frame = frame or 0
  return Picture.draw(16, 28, function(c)
    c:box(INK, 3, 24, 10, 4)
    c:box(STONE[3], 4, 25, 8, 2)
    c:box(INK, 5, 21, 6, 4)
    c:box(STONE[2], 6, 21, 3, 4)
    c:box(INK, 1, 13, 14, 5)
    c:box(INK, 2, 17, 12, 5)
    c:box(STONE[1], 2, 14, 12, 2)
    c:box(STONE[2], 3, 17, 7, 4)
    c:box(STONE[1], 3, 17, 3, 3)
    c:box(STONE[3], 10, 17, 3, 4)
    leaves(c, 2, 7, 12, 7, 6)
    for _, row in ipairs(BUNCH) do tulip(c, row[1], row[2], row[3], frame) end
  end)
end

-- An iron lamp with a round glass.
function ParkGarden.lamp()
  return Picture.draw(16, 40, function(c)
    c:box(INK, 4, 35, 8, 4)
    c:box(IRON[2], 5, 36, 6, 2)
    c:box(INK, 6, 14, 4, 22)
    c:box(IRON[2], 7, 14, 2, 22)
    c:box(IRON[1], 7, 14, 1, 22)
    c:box(INK, 5, 30, 6, 1)
    c:box(INK, 4, 12, 8, 3)
    c:box(IRON[1], 5, 13, 6, 1)
    c:balls({ GLOW[2], GLOW[1], WHITE }, { { 7.5, 7, 5.5 } }, { edge = INK })
    c:box(IRON[3], 5, 1, 6, 1)
    c:box(IRON[3], 7, 0, 2, 1)
    c:light("lamps", 4, 3, 8, 8)
  end)
end

function ParkGarden.bin()
  return Picture.draw(16, 18, function(c)
    c:box(INK, 3, 1, 10, 16)
    c:box(INK, 2, 2, 12, 5)
    c:box(IRON[1], 3, 3, 10, 1)
    c:box(IRON[3], 4, 4, 8, 2)
    for x = 4, 11 do c:box(x % 3 == 1 and IRON[1] or IRON[2], x, 7, 1, 9) end
    c:box(IRON[3], 4, 11, 8, 1)
  end)
end

local ARCH = { w = 112, h = 62, post = 12, deep = 13, rise = 20 }

-- The line where the arch's back begins at a column.
local function archTop(x)
  local across = (x - (ARCH.w - 1) / 2) / (ARCH.w / 2)
  return math.floor(3 + ARCH.rise * (1 - math.sqrt(math.max(0, 1 - across * across * 0.92))) + 0.5)
end

local function rose(c, tones, x, y)
  c:box(tones[2], x - 1, y - 2, 4, 5)
  c:box(tones[2], x - 2, y - 1, 6, 3)
  c:box(tones[1], x - 1, y - 1, 3, 2)
  c:dot(tones[2], x, y)
  c:dot(WHITE, x - 1, y - 1)
end

-- A leaf of the arch, with an edge where it ends.
local function leafAt(c, x, y, isEdge, light)
  if isEdge then return c:dot(LEAF[4], x, y) end
  local value = Pixels.chance(math.floor((x + y % 2) / 2), math.floor(y / 2), 11) * 0.6 + light
  c:dot(value > 0.75 and LEAF[1] or value > 0.4 and LEAF[2] or LEAF[3], x, y)
end

local function post(c, left)
  for y = ARCH.rise + 6, ARCH.h - 1 do
    for x = left, left + ARCH.post - 1 do
      local rough = math.floor(Pixels.chance(0, math.floor(y / 3), left) * 2)
      local isIn = x >= left + rough and x <= left + ARCH.post - 1 - rough
      local isEdge = x == left + rough or x == left + ARCH.post - 1 - rough or y == ARCH.h - 1
      if isIn then leafAt(c, x, y, isEdge, 0.5 - (x - left) / ARCH.post * 0.5) end
    end
  end
end

local ROSES = { { 5, 34 }, { 9, 46 }, { 4, 55 }, { 105, 36 }, { 108, 48 }, { 103, 56 } } -- on the posts

-- An arch of roses over a way five cells wide.
function ParkGarden.arch()
  return Picture.draw(ARCH.w, ARCH.h, function(c)
    post(c, 1)
    post(c, ARCH.w - ARCH.post - 1)
    for x = 0, ARCH.w - 1 do
      local top = archTop(x) + math.floor(Pixels.chance(math.floor(x / 3), 2, 4) * 2)
      local last = top + ARCH.deep + math.floor(Pixels.chance(math.floor(x / 4), 7, 4) * 3)
      for y = top, last do
        leafAt(c, x, y, y == top or y == last or x == 0 or x == ARCH.w - 1, 0.5 - (y - top) / ARCH.deep * 0.5)
      end
    end
    for i, x in ipairs({ 5, 15, 25, 35, 45, 55, 65, 75, 85, 95, 105 }) do
      rose(c, i % 3 == 0 and PALE or i % 3 == 1 and PINK or RED, x, archTop(x) + 5 + i % 2 * 5)
    end
    for i, at in ipairs(ROSES) do rose(c, i % 2 == 0 and PINK or RED, at[1], at[2]) end
  end)
end

return ParkGarden
