-- The two great dragons of the DRAGON'S DEN's shrine, one at each side of the
-- hall (src/ShrineHall.lua): a head that looks at who is there, and a body that
-- goes round and round a red pole down to the tail, held by a ring of gold.
local Tones = require((...):gsub("[^.]+$", "") .. "ShrineTones")

local ShrineDragon = {}

local INK, GOLD, POLE = Tones.INK, Tones.GOLD, Tones.RED
local FRONT = Tones.SCALE

local AXIS, TOP = 16, 40 -- where the pole is, and the middle of the first turn
local TURNS, PITCH = 4, 24
local WIDE, SAG, THICK = 7, 4.5, 5.5 -- of a turn, and of the body

-- A point of the body: `turn` 1 is once around the pole, its first half the
-- one in front of it.
local function at(turn)
  local angle = turn * 2 * math.pi
  return AXIS + WIDE * math.cos(angle), TOP + PITCH * turn + SAG * math.sin(angle)
end

local function disc(c, tone, x, y, r)
  for line = math.floor(y - r), math.ceil(y + r) do
    for column = math.floor(x - r), math.ceil(x + r) do
      if (column - x) ^ 2 + (line - y) ^ 2 <= r * r then c:dot(tone, column, line) end
    end
  end
end

-- Half a turn of it: `toneAt(across, along)` says its tones, `across` from -1
-- above to 1 below, `along` in pixels.
local function half(c, from, toneAt)
  local along, step = 0, 1 / 180
  for i = 0, 89 do
    local x, y = at(from + i * step)
    local nextX, nextY = at(from + (i + 1) * step)
    local size = math.sqrt((nextX - x) ^ 2 + (nextY - y) ^ 2)
    local sideX, sideY = -(nextY - y) / size, (nextX - x) / size
    if sideY < 0 then sideX, sideY = -sideX, -sideY end
    for much = -THICK - 1, THICK + 1, 0.5 do
      local tone = math.abs(much) > THICK and INK or toneAt(much / THICK, along)
      c:dot(tone, x + sideX * much + 0.5, y + sideY * much + 0.5)
    end
    along = along + size
  end
end

local function behind(across) return FRONT[across < -0.35 and 3 or 4] end

-- Scales on the back, and the paler plates of the belly below.
local function before(across, along)
  if across > 0.5 then return FRONT[along % 4 < 1 and 3 or 1] end
  if across > 0.3 then return FRONT[4] end
  local isScale = (along + math.abs(across + 0.3) * 5) % 5 < 1
  if isScale then return FRONT[3] end
  return FRONT[across < -0.55 and 1 or 2]
end

local FIN = { ".#...", "#Y#..", "#YY##", ".#YYy", "##Yyy", "#YYyy", ".##yo", "..#o#", "..##." }

local HEAD = {
  "..##......................",
  ".#YY#.....##..............",
  "..#YY#...#YY#.............",
  "...#YY#...#YY#............",
  "..###Yy#..#Yy#............",
  ".#WW##yo###yo##...........",
  "#WWw#AA#AAAAAAA##.........",
  ".##w#AAAAAAAAAAAA##.###...",
  "..#w#BAA####AAAAAAA#AAA#..",
  ".#Ww#BA#RRk#AAAAAAAAABA#..",
  "#WWw#BBA#Rk#ABBAAAAAA#BB#.",
  ".##w#BBBAAAABBBBBBBBBBBB#W",
  "..#ww#CBBBB##############W",
  "..#Ww#CCBB#rW#rW#rrW#W#.W.",
  ".#WWw#CCBB#rrrrrrrr##..W..",
  "..##w#CCCBB#W#rW#W#BB#W...",
  "....##CCCCBBBBBBBBBB#.....",
  "......##CCCCCCCCCC##......",
  "........##########........",
}
local HEAD_COLORS = { ["#"] = INK, A = FRONT[1], B = FRONT[2], C = FRONT[3], Y = GOLD[1], y = GOLD[2], o = GOLD[3],
  W = Tones.WHITE, w = Tones.SILVER[3], R = GOLD[2], k = Tones.RED[3], r = Tones.RED[2] }

-- Where the tail goes: from the last turn, in a bend, down to its tip.
local TAIL = { { 23, 136 }, { 23, 150 }, { 9, 143 }, { 25, 163 } }
local RING = 0.52 -- how far along it the ring is

local function tailAt(share)
  local rest, out = 1 - share, {}
  for i = 1, 2 do
    out[i] = rest ^ 3 * TAIL[1][i] + 3 * rest ^ 2 * share * TAIL[2][i] + 3 * rest * share ^ 2 * TAIL[3][i]
      + share ^ 3 * TAIL[4][i]
  end
  return out[1], out[2], THICK * rest ^ 0.8 + 0.3
end

-- Thinner and thinner, through a ring of gold.
local function tail(c)
  for i = 0, 60 do
    local x, y, r = tailAt(i / 60)
    disc(c, INK, x, y, r + 1)
  end
  for i = 0, 60 do
    local x, y, r = tailAt(i / 60)
    disc(c, i < 12 and FRONT[4] or i % 6 == 0 and FRONT[3] or FRONT[2], x, y, r)
    if i >= 12 then disc(c, FRONT[1], x - r * 0.4, y + r * 0.1, r * 0.4) end
  end
  local x, y = tailAt(RING)
  x, y = math.floor(x), math.floor(y)
  c:box(INK, x - 6, y - 4, 12, 8)
  c:box(GOLD[2], x - 5, y - 3, 10, 6)
  c:box(GOLD[1], x - 4, y - 3, 3, 5)
  c:box(GOLD[3], x - 5, y - 1, 10, 1)
  c:box(GOLD[3], x - 5, y + 2, 10, 1)
end

local function pole(c, bottom)
  c:box(INK, AXIS - 3, 24, 6, bottom - 24)
  c:box(POLE[2], AXIS - 2, 24, 4, bottom - 24)
  c:box(POLE[1], AXIS - 2, 24, 1, bottom - 24)
  c:box(POLE[3], AXIS + 1, 24, 1, bottom - 24)
end

-- The one on the left; the other is the same on a canvas that is seen from
-- the other side.
function ShrineDragon.draw(c, bottom)
  for turn = 0, TURNS do half(c, turn - 0.5, behind) end
  pole(c, bottom)
  tail(c)
  for turn = 0, TURNS - 1 do
    half(c, turn, before)
    c:stamp(FIN, { ["#"] = INK, Y = GOLD[1], y = GOLD[2], o = GOLD[3] }, 1, TOP + PITCH * turn + 5)
  end
  c:stamp(HEAD, HEAD_COLORS, 3, 20)
end

return ShrineDragon
