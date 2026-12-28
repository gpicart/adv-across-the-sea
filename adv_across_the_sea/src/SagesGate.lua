-- The wall at the back of the sages' hall (src/SagesHall.lua): plaster and
-- windows of paper between red posts, and in its middle the gate, open, with
-- the maples of the way to the TIN TOWER behind it.
local folder = (...):gsub("[^.]+$", "")
local GymRoom = require(folder .. "GymRoom")

local SagesGate = {}

local WALL = 48
local INK, GOLD = { 66, 41, 57 }, GymRoom.GOLD
local RED = { { 239, 123, 90 }, { 206, 74, 66 }, { 156, 49, 57 }, { 115, 33, 49 } }
local PLASTER = { { 255, 239, 206 }, { 239, 214, 173 }, { 214, 181, 140 } }
local PAPER = { { 255, 255, 239 }, { 247, 239, 206 } }
local MAPLE = { { 255, 181, 107 }, { 247, 132, 74 }, { 222, 90, 57 }, { 173, 49, 49 } }
local AMBER = { { 255, 239, 132 }, { 255, 206, 82 }, { 231, 156, 57 }, { 189, 107, 41 } }
local GRASS = { { 123, 206, 140 }, { 82, 173, 123 } }
local SAND = { { 247, 231, 148 }, { 231, 206, 115 } }
SagesGate.INK, SagesGate.RED, SagesGate.MAPLE, SagesGate.AMBER = INK, RED, MAPLE, AMBER
SagesGate.LEFT = 99 -- where the way out begins; it ends as far from the other side

local SMALL = { { ".a.a", "aaaa", ".aab", "b..." }, { "aa..", "aaab", ".ab.", "...b" } }

-- A leaf that has come in, lying in one of two ways.
function SagesGate.leaf(c, x, y, way)
  local tones = way == 1 and MAPLE or AMBER
  c:stamp(SMALL[way], { a = tones[2], b = tones[4] }, x, y)
end

-- A maple: its crown in clumps, each with its light and its edge.
local function maple(c, x, y, tones)
  c:box(INK, x - 2, y + 7, 4, 8)
  c:box({ 148, 90, 74 }, x - 1, y + 7, 2, 8)
  local crown = { { x, y - 5, 6 }, { x - 5, y + 1, 6 }, { x + 5, y + 1, 6 }, { x, y + 3, 6 } }
  c:balls({ tones[3], tones[2], tones[1] }, crown, { edge = tones[4], leaves = 0.35, soft = 0 })
end

-- What is seen out of the gate: the way, that goes off between the trees.
local function outside(c)
  local left, right = SagesGate.LEFT, c.width - 1 - SagesGate.LEFT
  c:box(MAPLE[4], left, 8, right - left + 1, 24)
  c:box(GRASS[1], left, 30, right - left + 1, WALL - 30)
  for x = left + 1, right, 7 do c:box(GRASS[2], x, 42 + x % 3, 2, 1) end
  for y = 30, WALL - 1 do
    local half = 7 + math.floor((y - 30) * 0.5)
    c:box(SAND[1], 120 - half, y, half * 2, 1)
    c:dot(SAND[2], 120 - half, y)
    c:dot(SAND[2], 119 + half, y)
    if y % 4 == 0 then c:box(SAND[2], 114 + y % 3 * 5, y, 2, 1) end
  end
  maple(c, 112, 19, AMBER)
  maple(c, 128, 19, AMBER)
  maple(c, 102, 26, MAPLE)
  maple(c, 138, 26, MAPLE)
end

local function post(c, x, wide)
  c:boxes({ { INK, 0, 6, wide, WALL - 6 }, { RED[2], 1, 6, wide - 2, WALL - 7 }, { RED[1], 1, 6, 2, WALL - 7 },
    { RED[3], wide - 3, 6, 2, WALL - 7 } }, x)
  for _, y in ipairs({ 10, WALL - 7 }) do
    c:boxes({ { INK, -1, 0, wide + 2, 7 }, { GOLD[2], 0, 1, wide, 5 }, { GOLD[1], 1, 1, 2, 4 },
      { GOLD[3], 0, 5, wide, 1 } }, x, y)
  end
end

-- Plaster, and boards below it down to the floor.
local function plaster(c)
  c:boxes({ { PLASTER[1], 0, 8, c.width, 26 }, { PLASTER[3], 0, 8, c.width, 2 }, { PLASTER[2], 0, 10, c.width, 1 },
    { INK, 0, 34, c.width, 14 }, { RED[1], 0, 35, c.width, 1 }, { RED[2], 0, 36, c.width, 2 } })
  for x = 0, c.width - 1 do
    local at = x % 8
    c:box(RED[at == 7 and 4 or at == 0 and 2 or 3], x, 39, 1, 8)
  end
end

local function beam(c)
  c:boxes({ { INK, 0, 0, c.width, 9 }, { RED[1], 0, 1, c.width, 2 }, { RED[2], 0, 3, c.width, 3 },
    { RED[3], 0, 6, c.width, 2 } })
end

local function window(c, x)
  c:boxes({ { INK, 0, 12, 35, 20 }, { RED[3], 1, 13, 33, 18 }, { PAPER[1], 2, 14, 31, 16 },
    { PAPER[2], 2, 14, 31, 2 } }, x)
  for bar = 7, 27, 5 do c:box(PLASTER[3], x + bar, 14, 1, 16) end
  c:boxes({ { PLASTER[3], 2, 19, 31, 1 }, { PLASTER[3], 2, 24, 31, 1 }, { RED[3], 17, 13, 1, 18 },
    { INK, -1, 31, 37, 3 }, { RED[1], 0, 32, 35, 1 } }, x)
end

local FLAME = { ".....r.....", "....rr.....", "....rrr..r.", ".r.rror.rr.", ".rrroorrrr.", ".rroooorrr.", "rrooyoooor.",
  "rroyyyooor.", "rroyyyyoor.", ".rroyyoor..", "..rrrrrr..." }
local BELL = { "....kkk....", "....k.k....", "...ggggg...", "..gyggggd..", "..gyggggd..", "..gyggggd..",
  "..ddddddd..", "..gyggggd..", ".gyggggggd.", ".ddddddddd.", "....kkk...." }
local INKS = { r = RED[2], o = AMBER[3], y = AMBER[1], g = GOLD[2], d = GOLD[3], k = INK }

-- A scroll that hangs from its rod, with a picture and a line of writing.
local function scroll(c, x, picture, cloth)
  c:shade(x + 19, 13, 2, 21, { 0.86, 0.84, 0.8 })
  c:boxes({ { INK, 0, 11, 19, 23 }, { cloth[2], 1, 12, 17, 21 }, { cloth[1], 1, 12, 17, 1 },
    { PAPER[1], 3, 14, 13, 17 }, { INK, -1, 10, 21, 2 },
    { GOLD[2], -1, 10, 2, 2 }, { GOLD[2], 18, 10, 2, 2 }, { INK, -1, 32, 21, 3 },
    { GOLD[2], 0, 33, 19, 1 } }, x)
  c:stamp(picture, INKS, x + 4, 15)
  for i = 0, 4 do c:box(INK, x + 5 + i * 2, 28, i % 2 + 1, 1) end
end

local STREAMER = { "kwwk.", "kwwk.", ".kwwk", ".kwwk", "kwwk.", "kwwk.", ".kk.." }

-- The rope of straw that marks the way as sacred, thicker in its middle.
local function rope(c)
  local left, right = SagesGate.LEFT, c.width - 1 - SagesGate.LEFT
  for x = left, right do
    local far = math.abs(x - 119.5) / (right - 119.5)
    local top, thick = 9 + math.floor(4 * (1 - far * far) + 0.5), far > 0.6 and 3 or 4
    c:box(INK, x, top - 1, 1, thick + 2)
    for line = 0, thick - 1 do c:dot(GOLD[(x + line) % 4 == 0 and 3 or line == 0 and 1 or 2], x, top + line) end
  end
  for _, x in ipairs({ 108, 127 }) do
    c:stamp(STREAMER, { w = PAPER[1], k = INK }, x, 16)
  end
end

local INDIGO = { { 123, 148, 214 }, { 82, 99, 173 } }

function SagesGate.draw(c)
  local wide, left = c.width, SagesGate.LEFT
  plaster(c)
  outside(c)
  window(c, 12)
  window(c, wide - 47)
  scroll(c, 63, FLAME, INDIGO)
  scroll(c, wide - 82, BELL, INDIGO)
  beam(c)
  rope(c)
  for _, x in ipairs({ 0, 51 }) do
    post(c, x, 8)
    post(c, wide - 8 - x, 8)
  end
  post(c, left - 11, 11)
  post(c, wide - left, 11)
  -- The sill.
  c:boxes({ { INK, 0, 0, wide - left * 2, 4 }, { PLASTER[2], 0, 1, wide - left * 2, 2 } }, left, WALL - 3)
end

return SagesGate
