-- Johto at dusk: a tower of many roofs among maples, before the sun.
local Pixels = require((...):gsub("[^.]+$", "") .. "Pixels")

local SKY = { { 72, 48, 120 }, { 112, 64, 144 }, { 160, 80, 144 }, { 208, 104, 128 }, { 240, 144, 104 },
  { 255, 184, 104 }, { 255, 216, 136 } }
local MAPLE = { { 104, 24, 48 }, { 152, 40, 48 }, { 200, 64, 48 }, { 232, 104, 48 }, { 255, 160, 72 } }
local GOLDEN = { { 128, 56, 40 }, { 176, 88, 40 }, { 216, 128, 40 }, { 240, 168, 56 }, { 255, 216, 104 } }
local EARTH = { { 232, 160, 80 }, { 208, 128, 72 }, { 176, 96, 64 }, { 144, 72, 56 }, { 112, 56, 56 } }
local INK, GOLD, BARK = { 56, 24, 56 }, { 255, 216, 96 }, { 88, 40, 56 }
local ROOF = { { 72, 40, 88 }, { 104, 56, 112 }, { 144, 80, 128 } }
local WALL = { { 168, 56, 56 }, { 208, 80, 64 }, { 240, 200, 152 } }

local LANTERN = {
  "...kkk...", "..klllk..", ".kllmmmk.", "kkkkkkkkk", ".kkyyykk.", "..kyYyk..", "..kyyyk..", ".kkkkkkk.", "..klmmk..",
  "...lmk...", "...lmk...", "...lmk...", "..klmmk..", ".klllmmk.", ".kkkkkkk.",
}
local STONE = { k = INK, l = { 184, 160, 168 }, m = { 128, 104, 128 }, y = { 255, 200, 88 }, Y = { 255, 248, 200 } }
local FALLEN = { "a.b", ".a.", "b.a" }

local function sun(p, x, y, r)
  for line = y - r - 5, y + r + 5 do
    for column = x - r - 5, x + r + 5 do
      local far = math.sqrt((column - x) ^ 2 + (line - y) ^ 2)
      if far <= r then p:dot(far > r - 2 and { 255, 232, 152 } or { 255, 248, 208 }, column, line)
      elseif far <= r + 5 and (column + line) % 2 == 0 then p:dot({ 255, 216, 136 }, column, line) end
    end
  end
end

-- Long clouds, lit from below: where each one starts, and how long it is.
local CLOUDS = { { 20, 18, 60 }, { 150, 10, 74 }, { 176, 28, 60 }, { 40, 32, 44 }, { 118, 40, 60 }, { -10, 42, 40 } }

local function clouds(p)
  for _, cloud in ipairs(CLOUDS) do
    local x, y, length = unpack(cloud)
    for i = 0, length do
      local thick = 3.2 * math.sin(i / length * math.pi) + 1.6 * Pixels.rough(i, x + y, 9)
      for line = math.floor(y - thick), y do
        p:dot(line == y and { 255, 192, 136 } or line == y - 1 and { 232, 128, 136 } or { 176, 88, 144 }, x + i, line)
      end
    end
  end
end

local function mountains(p)
  local row = { edge = { 136, 64, 120 }, light = { { 176, 88, 128 }, { 192, 104, 128 } },
    shade = { { 144, 72, 128 }, { 152, 80, 128 } }, foot = 78, flat = 2 }
  for _, top in ipairs({ { 14, 41, 1.4, 2 }, { 64, 49, 1.5, 7 }, { 170, 48, 1.4, 4 }, { 222, 39, 1.3, 8 } }) do
    row.x, row.y, row.slope, row.seed = unpack(top)
    p:mountain(row)
  end
end

-- One floor of the tower: its wall with windows, and the roof over it with
-- the corners up.  `y` is the foot of the wall, `half` half its width.
local function storey(p, x, y, half)
  p:box(INK, x - half, y - 9, half * 2 + 1, 10)
  p:box(WALL[2], x - half + 1, y - 8, half * 2 - 1, 8)
  p:box(WALL[1], x + math.floor(half / 2), y - 8, math.ceil(half / 2), 8)
  for column = x - half + 3, x + half - 4, 5 do
    p:box(INK, column, y - 6, 4, 5)
    p:box(WALL[3], column + 1, y - 5, 2, 3)
  end
  local wide = half + 8
  for i = -wide, wide do
    local out = math.abs(i) / wide
    local eave = math.floor(y - 9 - 4 * out ^ 4 + 0.5)
    local top = math.floor(y - 9 - 7 * (1 - out) ^ 0.6 - 4 * out ^ 4 + 0.5)
    for line = top, eave do
      local rib = i % 3 == 0 and 1 or 2
      p:dot(line == eave and INK or line == eave - 1 and GOLD or line == top and ROOF[3]
        or ROOF[i > wide / 3 and 1 or rib], x + i, line)
    end
  end
end

local function tower(p, x, foot)
  for floor = 0, 4 do storey(p, x, foot - floor * 13, 21 - floor * 3) end
  local top = foot - 5 * 13 - 2
  p:box(INK, x - 1, top - 13, 3, 14)
  p:box(GOLD, x, top - 13, 1, 13)
  for ring = 0, 3 do p:box(GOLD, x - 2, top - 3 - ring * 3, 5, 1) end
  p:box(INK, x - 5, foot - 7, 11, 8)
  p:box({ 112, 48, 56 }, x - 4, foot - 6, 9, 7)
  p:box(GOLD, x, foot - 6, 1, 7)
end

local function maple(p, tones, x, foot, size)
  p:box(INK, x - 2, foot - 14, 5, 14)
  p:box(BARK, x - 1, foot - 14, 3, 14)
  p:balls(tones, { { x - size, foot - 15, size }, { x + size, foot - 16, size }, { x, foot - 15 - size, size + 2 },
    { x, foot - 14, size } }, { edge = INK, leaves = 0.45 })
end

local function wood(p)
  for i = 0, 17 do
    local r = 7 + Pixels.chance(i, 5) * 3
    p:balls(i % 3 == 1 and GOLDEN or MAPLE, { { i * 14 + 2, 74 - r * 0.4, r } }, { edge = INK, leaves = 0.4 })
  end
end

local function path(p)
  p:ground(EARTH, 76, { height = 2, length = 70, seed = 6, depth = 48, edge = { 255, 200, 112 } })
  for i = 1, 70 do
    local tones = i % 2 == 0 and MAPLE or GOLDEN
    p:stamp(FALLEN, { a = tones[4], b = tones[2] }, math.floor(Pixels.chance(i, 3) * 240),
      80 + math.floor(Pixels.chance(i, 4) * 38))
  end
end

return function(p)
  p:sky(SKY, 0, 72)
  sun(p, 152, 38, 17)
  clouds(p)
  mountains(p)
  wood(p)
  path(p)
  tower(p, 104, 81)
  maple(p, MAPLE, 66, 83, 7)
  maple(p, GOLDEN, 196, 82, 7)
  maple(p, MAPLE, 218, 88, 9)
  maple(p, GOLDEN, 22, 88, 9)
  p:stamp(LANTERN, STONE, 134, 69)
  p:stamp(LANTERN, STONE, 172, 71)
end
