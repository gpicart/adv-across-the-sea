-- Hoenn by the sea: its volcano across the water, and a beach with palms.
local Pixels = require((...):gsub("[^.]+$", "") .. "Pixels")

local SKY = { { 16, 104, 208 }, { 32, 136, 232 }, { 72, 168, 248 }, { 120, 200, 248 },
  { 176, 232, 248 }, { 224, 248, 240 } }
local CLOUD = { { 136, 184, 232 }, { 184, 216, 248 }, { 232, 248, 255 }, { 255, 255, 255 }, { 255, 255, 255 } }
local SMOKE = { { 120, 112, 136 }, { 160, 152, 168 }, { 200, 192, 200 }, { 232, 224, 224 } }
local SEA = { { 24, 88, 184 }, { 24, 112, 208 }, { 32, 144, 224 }, { 48, 176, 224 },
  { 88, 208, 224 }, { 144, 232, 224 } }
local SAND = { { 255, 240, 184 }, { 248, 224, 160 }, { 240, 208, 136 }, { 224, 184, 112 }, { 200, 152, 96 } }
local LEAF = { { 16, 72, 64 }, { 24, 112, 72 }, { 56, 160, 72 }, { 136, 208, 80 } }
local JUNGLE = { { 16, 72, 72 }, { 24, 96, 80 }, { 40, 128, 80 }, { 80, 168, 88 } }
local INK, FOAM = { 16, 40, 64 }, { 240, 255, 255 }
local HORIZON, SHORE = 52, 74

local SHELL = { ".kkk.", "kpwpk", "kwpwk", ".kkk." }
local STAR = { "..o..", "ooOoo", ".ooo.", ".o.o." }
local COLORS = { k = { 168, 88, 88 }, p = { 248, 160, 160 }, w = { 255, 232, 224 },
  o = { 240, 112, 64 }, O = { 255, 176, 112 } }

local function clouds(p)
  p:balls(CLOUD, { { 168, 24, 7 }, { 179, 18, 10 }, { 193, 21, 8 }, { 204, 25, 6 } }, { floor = 27, soft = 0.7 })
  p:balls(CLOUD, { { 22, 34, 6 }, { 32, 28, 9 }, { 45, 31, 7 }, { 55, 35, 5 } }, { floor = 36, soft = 0.7 })
  p:balls(CLOUD, { { 222, 43, 6 }, { 232, 39, 8 } }, { floor = 45, soft = 0.7 })
end

local function volcano(p)
  p:balls(SMOKE, { { 114, 13, 5 }, { 108, 7, 6 }, { 99, 2, 7 }, { 87, -2, 8 } }, { soft = 0.8 })
  p:mountain({ x = 116, y = 19, flat = 7, slope = 1.15, foot = HORIZON + 2, seed = 33, edge = { 56, 48, 80 },
    light = { { 120, 88, 104 }, { 152, 112, 112 }, { 184, 144, 128 } },
    shade = { { 72, 56, 88 }, { 88, 64, 96 }, { 104, 80, 104 } },
    cap = { height = 5, light = { { 232, 72, 40 }, { 255, 144, 48 }, { 255, 224, 104 } },
      shade = { { 176, 40, 48 }, { 224, 72, 40 }, { 248, 128, 48 } } } })
  for i = 0, 15 do
    local r = 4 + Pixels.chance(i, 6) * 3
    p:balls(JUNGLE, { { 62 + i * 7.4, HORIZON + 1 - r * 0.3, r } }, { edge = INK, leaves = 0.35, floor = HORIZON + 1 })
  end
end

-- Short lines of light and shade, longer the nearer they are.
local function waves(p)
  for i = 1, 95 do
    local near = Pixels.chance(i, 9) ^ 1.3
    local y, length = HORIZON + 1 + math.floor(near * (SHORE - HORIZON - 5)), 3 + math.floor(near * 8)
    local x = math.floor(Pixels.chance(i, 10) * 240)
    p:box(i % 3 == 0 and SEA[2] or i % 3 == 1 and FOAM or { 160, 232, 240 }, x, y, length, 1)
    if i % 3 == 1 and near > 0.4 then p:box(SEA[3], x + 1, y + 1, length, 1) end
  end
end

local function sea(p)
  for y = HORIZON, SHORE + 6 do
    for x = 0, p.width - 1 do p:dot(Pixels.tone(SEA, (y - HORIZON) / (SHORE + 6 - HORIZON), x, y, 0.4), x, y) end
  end
  p:box({ 200, 248, 248 }, 0, HORIZON, 62, 1)
  p:box({ 200, 248, 248 }, 178, HORIZON, 62, 1)
  waves(p)
end

local function rock(p, x, y, size)
  local grey = { { 72, 72, 104 }, { 104, 104, 128 }, { 144, 144, 160 }, { 192, 192, 192 } }
  p:balls(grey, { { x, y, size }, { x + size, y + 1, size * 0.7 }, { x - size * 0.8, y + 2, size * 0.6 } },
    { edge = INK, floor = y + 2, leaves = 0.3 })
  p:box(FOAM, x - size - 3, y + 3, size * 3 + 2, 1)
end

local function beach(p)
  p:ground({ FOAM }, SHORE - 2, { height = 5, length = 46, seed = 12, depth = 9 })
  p:ground({ { 208, 168, 112 } }, SHORE, { height = 5, length = 46, seed = 12, depth = 9 })
  p:ground(SAND, SHORE + 3, { height = 5, length = 46, seed = 12, depth = 48 })
  for i = 1, 150 do
    p:dot(i % 3 == 0 and SAND[1] or SAND[5], Pixels.chance(i, 13) * 240, 82 + Pixels.chance(i, 14) * 38)
  end
  for i, x in ipairs({ 30, 92, 150, 212, 178 }) do
    p:stamp(i % 2 == 0 and STAR or SHELL, COLORS, x, 87 + i * 5)
  end
end

-- One leaf of a palm from its heart: `reach` to a side, `rise` up first.
local function frond(p, x, y, reach, rise, droop)
  local steps = math.abs(reach)
  for i = 0, steps do
    local share = i / steps
    local cx = x + (reach > 0 and i or -i)
    local cy = y - rise * math.sin(share * math.pi * 0.8) + droop * share * share
    local long = math.floor(6 * math.sin((0.15 + share * 0.85) * math.pi) + 1.5)
    for down = 0, long do
      local tone = down == long and 1 or down == 0 and 4 or i % 3 == 0 and 2 or 3
      p:dot(LEAF[tone], cx, cy + down)
    end
    p:dot(INK, cx, cy - 1)
  end
end

local FRONDS = { { -22, 4, 14 }, { 22, 4, 14 }, { -17, 12, 6 }, { 18, 12, 6 }, { -9, 14, -4 }, { 10, 14, -4 },
  { 5, 9, 2 }, { -5, 9, 2 } }

local function palm(p, x, foot, height, bend)
  local heart = x
  for i = 0, height do
    local share = i / height
    heart = math.floor(x + bend * share * share + 0.5)
    local half = share < 0.15 and 3 or 2
    p:box(INK, heart - half, foot - i, half * 2 + 1, 1)
    p:box(i % 4 == 0 and { 112, 72, 56 } or { 176, 120, 72 }, heart - half + 1, foot - i, half * 2 - 1, 1)
    if i % 4 ~= 0 then p:dot({ 216, 168, 104 }, heart - half + 1, foot - i) end
  end
  local top = foot - height
  for _, leaf in ipairs(FRONDS) do frond(p, heart, top, unpack(leaf)) end
  p:balls({ { 96, 48, 40 }, { 144, 80, 48 }, { 192, 128, 72 } },
    { { heart - 2, top + 4, 2.5 }, { heart + 3, top + 4, 2.5 } },
    { edge = INK })
end

return function(p)
  p:sky(SKY, 0, HORIZON)
  clouds(p)
  volcano(p)
  sea(p)
  rock(p, 84, 64, 5)
  rock(p, 194, 59, 4)
  beach(p)
  palm(p, 162, 86, 36, 12)
  palm(p, 56, 88, 40, -12)
  palm(p, 226, 95, 48, -8)
end
