-- Johto at dusk: Ecruteak's tower of many roofs over the old town, with a
-- red gate, a pond that holds the last of the sun, and somebody with a long
-- tail crossing it.
local Pixels = require((...):gsub("[^.]+$", "") .. "Pixels")

local SKY = { { 56, 40, 104 }, { 88, 48, 128 }, { 128, 64, 144 }, { 176, 80, 144 }, { 216, 104, 128 },
  { 240, 144, 104 }, { 255, 184, 104 }, { 255, 216, 136 } }
local MAPLE = { { 104, 24, 48 }, { 152, 40, 48 }, { 200, 64, 48 }, { 232, 104, 48 }, { 255, 160, 72 } }
local GOLDEN = { { 128, 56, 40 }, { 176, 88, 40 }, { 216, 128, 40 }, { 240, 168, 56 }, { 255, 216, 104 } }
local FAR = { { 104, 40, 88 }, { 136, 48, 80 }, { 168, 64, 72 }, { 200, 88, 72 } }
local EARTH = { { 216, 144, 72 }, { 192, 112, 64 }, { 160, 88, 56 }, { 128, 64, 56 }, { 96, 48, 56 } }
local SLAB = { { 240, 208, 176 }, { 208, 168, 152 }, { 168, 120, 128 }, { 120, 72, 96 } }
local WATER = { { 248, 168, 112 }, { 216, 112, 120 }, { 152, 72, 136 }, { 96, 56, 128 }, { 64, 40, 104 } }
local INK, GOLD, BARK = { 48, 24, 56 }, { 255, 216, 96 }, { 96, 48, 56 }
local ROOF = { { 64, 40, 88 }, { 96, 56, 112 }, { 136, 80, 136 }, { 184, 120, 152 } }
local WALL = { { 152, 48, 56 }, { 208, 80, 64 }, { 232, 112, 80 } }
local LIT, GLOW = { 255, 232, 160 }, { 255, 176, 80 }
local RED = { { 144, 32, 48 }, { 208, 56, 48 }, { 248, 112, 72 } }

local LANTERN = {
  "....k....", "...kLk...", "..kLlmk..", ".kLllmmk.", "kkkkkkkkk", ".kGyyGk..", ".kyYYyk..", ".kyYYyk..", ".kGyyGk..",
  ".kkkkkkk.", "..kLlmk..", "...klmk..", "...klmk..", "...klmk..", "..kLlmk..", ".kLllmmk.", ".kkkkkkk.",
}
local STONE = { k = INK, L = { 216, 192, 192 }, l = { 176, 152, 168 }, m = { 120, 96, 128 }, G = GLOW,
  y = { 255, 216, 112 }, Y = { 255, 248, 208 } }
-- HO-OH far away, against the sun.
local BIRD = {
  "k...............k", "kk.............kk", ".kkk..........kk.", ".okkk...k...kkko.",
  "..okkk.kkk.kkko..", "...ookkkykkkoo...",
  ".....okkkkko.....", ".......kkk.......", ".......kgk.......",
  "......kg.gk......", ".....kg...gk.....", ".....g.....g.....",
}
local FEATHERS = { k = { 144, 40, 56 }, o = { 232, 88, 56 }, y = GOLD, g = { 200, 120, 40 } }
local LEAVES = { { "a.b", ".a.", "b.a" }, { ".a", "ab" }, { "ba" } }

local function stars(p)
  for i = 1, 26 do
    local x, y = math.floor(Pixels.chance(i, 21) * 240), math.floor(Pixels.chance(i, 22) ^ 1.6 * 26)
    p:dot(i % 4 == 0 and { 255, 240, 208 } or { 184, 136, 192 }, x, y)
  end
end

local function sun(p, x, y, r)
  for line = y - r - 9, y + r + 9 do
    for column = x - r - 9, x + r + 9 do
      local far = math.sqrt((column - x) ^ 2 + (line - y) ^ 2)
      local dots = (column + line) % 2 == 0
      if far <= r then p:dot(far > r - 2 and { 255, 232, 152 } or { 255, 248, 208 }, column, line)
      elseif far <= r + 4 then p:dot(dots and { 255, 224, 144 } or { 255, 192, 112 }, column, line)
      elseif far <= r + 9 and dots and line % 2 == 0 then p:dot({ 255, 208, 128 }, column, line) end
    end
  end
end

-- Long clouds, lit from below: where each one starts, and how long it is.
local CLOUDS = { { -14, 20, 58 }, { 30, 12, 46 }, { 158, 9, 78 }, { 196, 22, 60 }, { 116, 46, 74 }, { 10, 36, 50 },
  { 206, 40, 40 } }

local function clouds(p)
  for _, cloud in ipairs(CLOUDS) do
    local x, y, length = unpack(cloud)
    for i = 0, length do
      local thick = 4 * math.sin(i / length * math.pi) + 2 * Pixels.rough(i, x + y, 9)
      local top = math.floor(y - thick)
      for line = top, y do
        p:dot(line == y and { 255, 200, 144 } or line >= y - 1 and { 240, 136, 136 }
          or line == top and { 208, 112, 152 } or { 160, 80, 144 }, x + i, line)
      end
    end
  end
end

local function mountains(p)
  local far = { edge = { 168, 80, 136 }, light = { { 216, 112, 136 }, { 232, 128, 136 } },
    shade = { { 176, 88, 136 }, { 192, 96, 136 } }, foot = 78, flat = 2 }
  local near = { edge = { 112, 56, 112 }, light = { { 160, 80, 128 }, { 176, 96, 128 } },
    shade = { { 120, 64, 120 }, { 136, 72, 128 } }, foot = 78, flat = 2 }
  for _, top in ipairs({ { far, 36, 40, 1.7, 2 }, { far, 128, 54, 2, 7 }, { far, 206, 36, 1.5, 5 },
    { near, 4, 46, 1.3, 4 }, { near, 236, 47, 1.4, 8 }, { near, 172, 57, 1.8, 3 } }) do
    local row = top[1]
    row.x, row.y, row.slope, row.seed = top[2], top[3], top[4], top[5]
    p:mountain(row)
  end
end

local function wood(p)
  for i = 0, 26 do
    local r = 5 + Pixels.chance(i, 5) * 3
    p:balls(FAR, { { i * 9.4, 73 - r * 0.4, r } }, { edge = INK, leaves = 0.4 })
  end
end

-- A house of the old town: its long roof, and the light behind the paper.
local function house(p, x, y, wide)
  p:box(INK, x, y - 8, wide, 9)
  p:box({ 120, 64, 72 }, x + 1, y - 7, wide - 2, 7)
  for column = x + 3, x + wide - 5, 5 do
    p:box(GLOW, column, y - 6, 3, 5)
    p:box(LIT, column, y - 6, 3, 3)
    p:box(INK, column + 1, y - 6, 1, 5)
  end
  for line = 0, 7 do
    local out = 3 - math.floor(line * 0.8)
    for column = x - out, x + wide - 1 + out do
      local rim = line == 0 or line == 7 or column == x - out or column == x + wide - 1 + out
      p:dot(rim and INK or line == 6 and ROOF[4] or (column + line) % 3 == 0 and ROOF[1] or ROOF[2], column,
        y - 8 - line)
    end
  end
end

local function town(p)
  for _, row in ipairs({ { 2, 78, 24 }, { 30, 77, 19 }, { 130, 77, 19 }, { 153, 78, 24 }, { 214, 78, 24 } }) do
    house(p, unpack(row))
  end
end

-- The roof of a floor: tiles in ribs, the corners up, a gold edge and a bell
-- on each side.
local function roof(p, x, y, wide)
  for i = -wide, wide do
    local out = math.abs(i) / wide
    local lift = 5 * out ^ 4
    local eave, top = math.floor(y - lift + 0.5), math.floor(y - 8 * (1 - out) ^ 0.6 - lift + 0.5)
    for line = top, eave do
      local tone = i % 3 == 0 and 1 or i > wide * 0.3 and 2 or 3
      p:dot((line == eave or line == top and out > 0.35) and INK or line == eave - 1 and GOLD
        or line == top + 1 and ROOF[4] or ROOF[tone], x + i, line)
    end
  end
  for side = -1, 1, 2 do p:box(GOLD, x + side * (wide - 1), y - 4, 1, 3) end
end

-- One floor of the tower.  `y` is the foot of its wall, `half` half its width.
local function storey(p, x, y, half)
  p:box(INK, x - half, y - 10, half * 2 + 1, 11)
  p:box(WALL[2], x - half + 1, y - 9, half * 2 - 1, 9)
  p:box(WALL[3], x - half + 1, y - 9, 2, 9)
  p:box(WALL[1], x + math.floor(half / 2), y - 9, math.ceil(half / 2), 9)
  p:box(WALL[1], x - half + 1, y - 9, half * 2 - 1, 2)
  for step = -math.floor((half - 3) / 6), math.floor((half - 3) / 6) do
    local column = x + step * 6
    p:box(INK, column - 2, y - 7, 5, 6)
    p:box(GLOW, column - 1, y - 6, 3, 4)
    p:box(LIT, column - 1, y - 6, 3, 2)
    p:box(INK, column, y - 6, 1, 4)
  end
  p:box(GOLD, x - half - 1, y - 1, half * 2 + 3, 1)
  p:box(INK, x - half - 1, y, half * 2 + 3, 1)
  roof(p, x, y - 10, half + 8)
end

local function spire(p, x, foot)
  p:box(INK, x - 1, foot - 12, 3, 13)
  p:box(GOLD, x, foot - 12, 1, 12)
  for ring = 0, 2 do
    p:box(INK, x - 3, foot - 2 - ring * 3, 7, 1)
    p:box(GOLD, x - 2, foot - 3 - ring * 3, 5, 1)
  end
  p:box({ 255, 248, 208 }, x, foot - 14, 1, 2)
end

local function tower(p, x, foot)
  p:box(INK, x - 26, foot - 1, 53, 6)
  p:box(SLAB[2], x - 25, foot, 51, 4)
  p:box(SLAB[1], x - 25, foot, 51, 1)
  for column = x - 22, x + 22, 7 do p:box(SLAB[3], column, foot + 1, 1, 3) end
  for floor = 0, 4 do storey(p, x, foot - 1 - floor * 13, 21 - floor * 3) end
  spire(p, x, foot - 5 * 13 - 5)
  p:box(INK, x - 5, foot - 9, 11, 9)
  p:box({ 88, 32, 48 }, x - 4, foot - 8, 9, 8)
  p:box(GLOW, x - 1, foot - 8, 3, 8)
  p:box(LIT, x, foot - 8, 1, 8)
end

-- Slabs from the tower's door to whoever looks, wider the nearer.
local function way(p, x, y)
  for line = y, p.height - 1 do
    local down = line - y
    local half, middle = 6 + down * 0.62, x + down * 0.75
    local size = 4 + math.floor(down / 9)
    local row = math.floor(down / size)
    for column = math.floor(middle - half), math.floor(middle + half) do
      local across = math.floor((column - middle) / (size * 2) + row % 2 / 2)
      local joint = down % size == size - 1 or math.floor((column + 1 - middle) / (size * 2) + row % 2 / 2) ~= across
      local worn = Pixels.chance(across, row, 7) > 0.6 and 1 or 0
      local rim = math.abs(column - middle) > half - 1
      p:dot(rim and SLAB[4] or joint and SLAB[3] or SLAB[worn + 1], column, line)
    end
  end
end

local function pond(p, x, y, wide, high)
  for line = y - high, y + high do
    local half = wide * math.sqrt(1 - ((line - y) / (high + 0.5)) ^ 2) + 2 * Pixels.rough(line, 12, 4)
    for column = math.floor(x - half), math.floor(x + half) do
      local rim = column < x - half + 2 or column > x + half - 2 or line == y - high or line == y + high
      p:dot(rim and SLAB[4] or Pixels.tone(WATER, (line - y + high) / (high * 2), column, line, 0.5), column, line)
    end
  end
  for i = 0, high * 2 - 3 do -- the sun in it
    local long = 7 - i * 0.35 + 3 * Pixels.rough(i, 31, 2)
    if i % 2 == 0 then
      p:box(i < 5 and LIT or { 255, 200, 128 }, math.floor(x - 14 - long), y - high + 2 + i, math.floor(long * 2), 1)
    end
  end
end

-- A gate of red wood with a black beam, and its shadow on the ground.
local function gate(p, x, foot)
  for _, side in ipairs({ -13, 11 }) do
    p:box(INK, x + side - 1, foot - 32, 5, 33)
    p:box(RED[2], x + side, foot - 32, 3, 30)
    p:box(RED[3], x + side, foot - 32, 1, 30)
    p:box(RED[1], x + side + 2, foot - 32, 1, 30)
  end
  p:box(INK, x - 16, foot - 27, 34, 5)
  p:box(RED[2], x - 15, foot - 26, 32, 3)
  p:box(RED[3], x - 15, foot - 26, 32, 1)
  p:box(INK, x - 1, foot - 32, 5, 7)
  p:box(GOLD, x, foot - 31, 3, 5)
  for i = -20, 21 do
    local lift = math.floor(3 * (math.abs(i - 0.5) / 20) ^ 3 + 0.5)
    for line, tone in ipairs({ INK, ROOF[4], ROOF[2], INK, RED[3], RED[2], INK }) do
      p:dot(tone, x + i, foot - 40 + line - lift)
    end
  end
end

local function maple(p, tones, x, foot, size)
  p:box(INK, x - 2, foot - 16, 5, 16)
  p:box(BARK, x - 1, foot - 16, 3, 16)
  p:box({ 144, 80, 72 }, x - 1, foot - 14, 1, 13)
  p:box(INK, x - 4, foot - 1, 9, 1)
  p:balls(tones, { { x - size - 2, foot - 15, size }, { x + size + 2, foot - 16, size },
    { x - size * 0.6, foot - 16 - size, size }, { x + size * 0.7, foot - 17 - size, size },
    { x, foot - 18 - size * 1.7, size }, { x, foot - 14, size } }, { edge = INK, leaves = 0.55 })
end

-- Those on the ground, bigger the nearer, and some still in the air.
local function leaves(p)
  for i = 1, 90 do
    local tones, near = i % 2 == 0 and MAPLE or GOLDEN, Pixels.chance(i, 4)
    p:stamp(LEAVES[near > 0.6 and 1 or near > 0.3 and 2 or 3], { a = tones[4], b = tones[2] },
      math.floor(Pixels.chance(i, 3) * 240), 82 + math.floor(near * 36))
  end
  for i = 1, 16 do
    p:stamp(LEAVES[i % 2 + 1], { a = MAPLE[i % 2 + 4], b = MAPLE[3] }, math.floor(Pixels.chance(i, 8) * 240),
      24 + math.floor(Pixels.chance(i, 9) * 54))
  end
end

return function(p)
  p:sky(SKY, 0, 72)
  stars(p)
  sun(p, 152, 36, 17)
  clouds(p)
  p:stamp(BIRD, FEATHERS, 144, 27)
  mountains(p)
  wood(p)
  town(p)
  p:ground(EARTH, 77, { height = 2, length = 70, seed = 6, depth = 46, edge = { 248, 184, 104 } })
  pond(p, 182, 99, 34, 8)
  way(p, 86, 86)
  tower(p, 86, 82)
  gate(p, 178, 88)
  maple(p, MAPLE, 40, 86, 7)
  maple(p, GOLDEN, 228, 92, 9)
  maple(p, GOLDEN, 12, 94, 10)
  p:stamp(LANTERN, STONE, 52, 74)
  p:stamp(LANTERN, STONE, 114, 74)
  leaves(p)
end
