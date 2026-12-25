-- Kanto in the morning: its white mountain, a forest, and a meadow with a
-- house like those of Pallet Town.
local Pixels = require((...):gsub("[^.]+$", "") .. "Pixels")

local SKY = { { 56, 128, 224 }, { 80, 152, 240 }, { 112, 184, 248 }, { 152, 208, 248 },
  { 200, 232, 248 }, { 240, 240, 224 } }
local CLOUD = { { 144, 176, 224 }, { 184, 208, 240 }, { 224, 240, 255 }, { 255, 255, 255 }, { 255, 255, 255 } }
local LEAF = { { 24, 72, 56 }, { 32, 96, 56 }, { 48, 128, 64 }, { 80, 160, 72 }, { 128, 200, 88 } }
local GRASS = { { 136, 208, 88 }, { 112, 192, 80 }, { 88, 168, 72 }, { 64, 144, 64 }, { 48, 120, 64 } }
local INK, BARK = { 16, 40, 48 }, { 88, 56, 48 }

local HOUSE = {
  ".........kkkkkkkkkkkkkkkkkkkk.........", "........kRRRRRRRRRRRRRRRRRRrrk........",
  ".......kRRRRRRRRRRRRRRRRRRRRrrk.......", "......kddddddddddddddddddddddddk......",
  ".....kRRRRRRRRRRRRRRRRRRRRRRRRrrk.....", "....kRRRRRRRRRRRRRRRRRRRRRRRRRRrrk....",
  "...kddddddddddddddddddddddddddddddk...", "..kRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRrrk..",
  ".kRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRrrk.", "kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk",
  "..ksssssssssssssssssssssssssssssssk...", "..kwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwsk...",
  "..kwwkkkkkkkwwwwwkkkkkkkwwkkkkkkwsk...", "..kwwkbbkbbkwwwwwkbbkbbkwwkoooOkwsk...",
  "..kwwkbBkBbkwwwwwkbBkBbkwwkoooOkwsk...", "..kwwkkkkkkkwwwwwkkkkkkkwwkoooOkwsk...",
  "..kssssssssssssssssssssssskoyoOkssk...", "..kwwwwwwwwwwwwwwwwwwwwwwwkoooOkwsk...",
  "..kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk...",
}
local HOUSE_COLORS = {
  k = { 48, 40, 64 }, R = { 224, 88, 72 }, r = { 168, 56, 64 }, d = { 184, 64, 64 }, w = { 248, 240, 216 },
  s = { 200, 184, 176 }, b = { 88, 160, 224 }, B = { 200, 232, 248 }, o = { 176, 112, 64 }, O = { 128, 80, 56 },
  y = { 248, 216, 88 },
}
local FLOWER = { ".r.", "ryr", ".r.", ".g." }
local TUFT = { "l...l", ".l.l.", ".dld." }

local function clouds(p)
  local opts = { soft = 0.7 }
  opts.floor = 33
  p:balls(CLOUD, { { 52, 30, 7 }, { 63, 25, 10 }, { 76, 27, 8 }, { 87, 31, 6 }, { 43, 33, 5 } }, opts)
  opts.floor = 21
  p:balls(CLOUD, { { 164, 19, 6 }, { 174, 14, 9 }, { 186, 16, 7 }, { 196, 20, 5 } }, opts)
  opts.floor = 42
  p:balls(CLOUD, { { 4, 41, 9 }, { 18, 40, 6 }, { 210, 41, 6 }, { 221, 36, 9 }, { 236, 38, 8 } }, opts)
end

local function mountains(p)
  local far = { edge = { 104, 144, 200 }, light = { { 136, 176, 224 }, { 152, 192, 232 } },
    shade = { { 112, 152, 208 }, { 120, 160, 216 } }, foot = 82, flat = 1 }
  for _, top in ipairs({ { 22, 46, 1.2, 3 }, { 196, 42, 1.3, 9 }, { 234, 47, 1.1, 5 } }) do
    far.x, far.y, far.slope, far.seed = unpack(top)
    p:mountain(far)
  end
  p:mountain({ x = 120, y = 11, flat = 5, slope = 0.95, foot = 78, seed = 21, edge = { 56, 72, 128 },
    light = { { 88, 112, 176 }, { 104, 136, 200 }, { 128, 160, 216 } },
    shade = { { 56, 72, 136 }, { 72, 88, 152 }, { 80, 104, 168 } },
    cap = { height = 22, light = { { 216, 232, 255 }, { 255, 255, 255 }, { 255, 255, 255 } },
      shade = { { 136, 160, 216 }, { 168, 192, 232 }, { 184, 208, 240 } } } })
end

-- A forest from one side to the other, in two rows.
local function forest(p)
  local dark = { LEAF[1], LEAF[1], LEAF[2], LEAF[3] }
  for i = 0, 26 do
    local r = 6 + Pixels.chance(i, 1) * 3
    p:balls(dark, { { i * 9.5, 66 - r * 0.4, r } }, { edge = INK, leaves = 0.3 })
  end
  for i = 0, 18 do
    local r = 7 + Pixels.chance(i, 2) * 3
    p:balls(LEAF, { { i * 13.5 + 3, 72 - r * 0.4, r } }, { edge = INK, leaves = 0.35 })
  end
end

local function meadow(p)
  p:ground(GRASS, 74, { height = 2, length = 60, seed = 4, depth = 50, edge = { 176, 232, 112 } })
  local green = { l = GRASS[1], d = GRASS[5] }
  for i = 1, 46 do
    p:stamp(TUFT, green, math.floor(Pixels.chance(i, 7) * 240), 80 + math.floor(Pixels.chance(i, 8) * 38))
  end
  for i = 1, 22 do
    local kind = i % 3
    p:stamp(FLOWER, { g = GRASS[5], y = { 255, 232, 96 },
      r = kind == 0 and { 240, 88, 88 } or kind == 1 and { 255, 255, 255 } or { 248, 200, 72 } },
      math.floor(Pixels.chance(i, 11) * 236), 79 + math.floor(Pixels.chance(i, 12) * 37))
  end
end

local function tree(p, x, foot)
  p:box(INK, x - 3, foot - 12, 7, 12)
  p:box(BARK, x - 2, foot - 12, 5, 11)
  p:box({ 136, 88, 64 }, x - 2, foot - 12, 2, 11)
  p:balls(LEAF, { { x - 8, foot - 17, 8 }, { x + 8, foot - 17, 8 }, { x, foot - 26, 10 }, { x, foot - 16, 8 } },
    { edge = INK, leaves = 0.4 })
end

return function(p)
  p:sky(SKY, 0, 74)
  clouds(p)
  mountains(p)
  forest(p)
  meadow(p)
  p:stamp(HOUSE, HOUSE_COLORS, 176, 63)
  tree(p, 222, 84)
  tree(p, 46, 83)
  tree(p, 20, 90)
end
