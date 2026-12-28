-- The garden at both sides of Goldenrod City's GYM (src/GreenhouseFloor.lua):
-- grass with round trees, some of them in blossom, two ponds, and the white
-- posts of the glass between it and the maze.
local GreenhouseGarden = {}

local CELL = 16
local INK, WHITE = { 57, 57, 82 }, { 255, 255, 255 }
local GRASS = { { 115, 206, 165 }, { 82, 173, 132 }, { 82, 156, 123 }, { 66, 156, 107 } }
local BLADES = { ["3,4"] = true, ["4,5"] = true, ["5,4"] = true, ["11,11"] = true, ["12,12"] = true, ["13,11"] = true }
local BARK = { { 181, 123, 99 }, { 140, 90, 82 }, { 90, 57, 66 } }

-- Light, middle, shade, foot and outline.
local BLOSSOM = { { 255, 222, 231 }, { 255, 181, 206 }, { 239, 140, 173 }, { 206, 99, 148 }, { 140, 66, 107 } }
local LEAVES = { { 173, 239, 115 }, { 123, 206, 90 }, { 82, 165, 82 }, { 57, 132, 74 }, { 33, 90, 66 } }

local function grass(x, y) return GRASS[BLADES[x % CELL .. "," .. y % CELL] and 2 or 1] end

-- The tufts of a crown, the lower ones first: the middle of each, and half
-- its width.
local TUFTS = { { 20, 29, 7.5 }, { 10, 27, 8 }, { 30, 27, 8 }, { 20, 22, 7 }, { 7, 18, 6.5 }, { 33, 18, 6.5 },
  { 13, 13, 8.5 }, { 27, 13, 8.5 }, { 20, 9, 8.5 } }

local function isCrown(x, y)
  for _, tuft in ipairs(TUFTS) do
    if (x + 0.5 - tuft[1]) ^ 2 + (y + 0.5 - tuft[2]) ^ 2 <= tuft[3] ^ 2 then return true end
  end
  return false
end

local function tuftTone(dx, dy, half, x)
  local far = math.sqrt(dx * dx + dy * dy)
  if far > half then return nil end
  if far > half - 1.2 and dy > half * 0.25 then return 4 end
  local low = dy + dx * 0.35 + (x % 4 < 2 and 1.1 or 0)
  return low > half * 0.52 and 3 or low > -half * 0.12 and 2 or 1
end

local function crown(c, left, top, tones)
  for _, tuft in ipairs(TUFTS) do
    local middle, height, half = unpack(tuft)
    for y = math.floor(height - half) - 1, math.floor(height + half) + 1 do
      for x = math.floor(middle - half) - 1, math.floor(middle + half) + 1 do
        c:dot(tones[tuftTone(x + 0.5 - middle, y + 0.5 - height, half, x - math.floor(middle))], left + x, top + y)
      end
    end
  end
  for y = 0, 39 do
    for x = 0, 41 do
      local isInside = isCrown(x - 1, y) and isCrown(x + 1, y) and isCrown(x, y - 1) and isCrown(x, y + 1)
      if isCrown(x, y) and not isInside then c:dot(tones[5], left + x, top + y) end
    end
  end
end

local FLOWERS = { { 17, 5 }, { 24, 8 }, { 9, 11 }, { 14, 16 }, { 28, 14 }, { 5, 18 }, { 33, 19 }, { 9, 26 },
  { 28, 26 }, { 20, 23 }, { 18, 31 } }
local FALLEN = { { 4, 44 }, { 9, 41 }, { 33, 43 }, { 37, 39 }, { 28, 46 } }

local function tree(c, left, top, isInBlossom)
  c:oval(GRASS[2], left + 21, top + 42, 17, 4)
  c:boxes({ { BARK[3], 16, 33, 8, 10 }, { BARK[2], 17, 33, 6, 9 }, { BARK[1], 17, 33, 2, 9 }, { BARK[3], 15, 42, 3, 1 },
    { BARK[3], 22, 42, 3, 1 } }, left, top)
  crown(c, left, top, isInBlossom and BLOSSOM or LEAVES)
  if not isInBlossom then return end
  for _, one in ipairs(FLOWERS) do
    c:box(WHITE, left + one[1], top + one[2], 2, 1)
    c:dot(WHITE, left + one[1], top + one[2] + 1)
  end
  for _, one in ipairs(FALLEN) do
    c:dot(BLOSSOM[2], left + one[1], top + one[2])
    c:dot(BLOSSOM[1], left + one[1] + 1, top + one[2])
  end
end

local LILY, BLOOM = { ".aaa..", "aaaab.", "aaa..b", "aaaabb", ".abbb." }, { ".p.", "pwp", ".p." }

local function pond(c, x, y, wide, high)
  c:oval(GRASS[3], x, y + 2, wide + 3, high + 3)
  c:oval({ 239, 222, 173 }, x, y, wide + 3, high + 3)
  c:oval({ 198, 173, 123 }, x, y + 1, wide + 1, high + 1)
  c:oval({ 57, 132, 198 }, x, y, wide, high)
  c:oval({ 99, 181, 239 }, x, y + 2, wide - 1, high - 2)
  for _, one in ipairs({ { -10, -4 }, { 4, 5 }, { -2, -8 }, { 9, -1 } }) do
    c:box({ 189, 231, 255 }, x + one[1], y + one[2], 5, 1)
  end
  for i, one in ipairs({ { -14, 2 }, { 2, -4 }, { -3, 8 } }) do
    c:stamp(LILY, { a = { 115, 206, 107 }, b = { 66, 156, 90 } }, x + one[1], y + one[2])
    if i ~= 2 then c:stamp(BLOOM, { p = { 255, 148, 189 }, w = { 255, 247, 214 } }, x + one[1] + 1, y + one[2]) end
  end
end

local CLUMP = { "..a....", "..g..b.", ".a...g.", ".g.a...", "...g..." }
local CLUMPS = { { 60, 104 }, { 12, 118 }, { 84, 186 }, { 8, 226 }, { 62, 236 }, { 30, 326 }, { 86, 282 },
  { 456, 110 }, { 520, 120 }, { 500, 170 }, { 452, 192 }, { 530, 216 }, { 462, 290 }, { 504, 322 }, { 530, 326 } }
local PAIRS = { { WHITE, { 255, 222, 99 } }, { { 255, 165, 198 }, WHITE }, { { 255, 222, 99 }, { 214, 165, 255 } } }

-- The low glass between the garden and the maze, on posts.
local function glass(c)
  for _, left in ipairs({ 6 * CELL, 27 * CELL }) do
    local high = c.height - 80
    c:boxes({ { WHITE, 4, 80, 8, high }, { { 206, 222, 239 }, 9, 80, 3, high }, { INK, 3, 80, 1, high },
      { INK, 12, 80, 1, high } }, left)
    for y = 110, c.height, 32 do c:box({ 165, 181, 214 }, left + 4, y, 8, 2) end
    c:shade(left + 13, 80, 3, high)
    for y = 104, c.height - 1, 64 do
      c:boxes({ { INK, 1, 0, 14, 10 }, { WHITE, 2, 1, 12, 8 }, { { 206, 222, 239 }, 2, 6, 12, 3 },
        { { 247, 148, 181 }, 6, 3, 4, 3 } }, left, y)
    end
  end
end

function GreenhouseGarden.draw(c)
  c:tiles("L", grass)
  for row = 5, 20, 3 do
    local isInBlossom = row % 2 == 0
    tree(c, isInBlossom and 48 or 4, row * CELL + 1, isInBlossom)
    tree(c, isInBlossom and 458 or 500, row * CELL + 1, isInBlossom)
  end
  pond(c, 26, 152, 23, 14)
  pond(c, 520, 250, 21, 14)
  for i, one in ipairs(CLUMPS) do
    local pair = PAIRS[(i - 1) % #PAIRS + 1]
    c:stamp(CLUMP, { a = pair[1], b = pair[2], g = GRASS[4] }, one[1], one[2])
  end
  c:butterflies({ { 70, 210, { 173, 206, 255 }, { 107, 140, 222 } }, { 480, 220, { 255, 198, 99 }, { 231, 132, 66 } } },
    { 74, 57, 82 })
  glass(c)
end

return GreenhouseGarden
