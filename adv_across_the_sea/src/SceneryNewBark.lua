-- The shore of New Bark Town in the morning, behind Professor Elm: the sea
-- that ends in Kanto's mountains, the woods to the west, and the grass where he stands.
-- It is wider than the screen, since the view moves to the left for the player.
local Pixels = require((...):gsub("[^.]+$", "") .. "Pixels")

local SKY = { { 88, 152, 232 }, { 112, 176, 240 }, { 144, 200, 248 }, { 184, 224, 248 }, { 224, 240, 240 },
  { 255, 240, 208 } }
local CLOUD = { { 168, 192, 232 }, { 208, 224, 248 }, { 240, 248, 255 }, { 255, 255, 255 } }
local SEA = { { 168, 224, 240 }, { 112, 192, 232 }, { 80, 160, 224 }, { 64, 136, 208 } }
local GRASS = { { 176, 232, 128 }, { 144, 216, 112 }, { 120, 200, 104 }, { 96, 176, 96 } }
local WOOD = { { 24, 88, 72 }, { 40, 120, 80 }, { 72, 152, 88 }, { 112, 184, 96 }, { 168, 216, 112 } }
local FAR = { { 88, 160, 168 }, { 104, 176, 176 }, { 128, 192, 184 }, { 152, 208, 192 } }
local INK, BARK, SAND = { 24, 56, 72 }, { 120, 80, 64 }, { 248, 224, 160 }
local GLINT, FOAM = { 232, 248, 255 }, { 255, 255, 255 }
local TUFT = { "a.a", ".a." }
local FLOWER = { ".r.", "ryr", ".r.", ".g." }
local HORIZON, SHORE = 62, 82

local CLOUDS = {
  { { 40, 22, 7 }, { 50, 17, 9 }, { 62, 20, 8 }, { 72, 24, 5 } },
  { { 158, 13, 5 }, { 167, 9, 7 }, { 177, 12, 6 } },
  { { 232, 32, 6 }, { 243, 26, 9 }, { 256, 28, 8 }, { 267, 33, 5 } },
}

local function sea(p)
  for y = HORIZON, SHORE + 4 do
    for x = 0, p.width - 1 do p:dot(Pixels.tone(SEA, (y - HORIZON) / 26, x, y, 0.5), x, y) end
  end
  for i = 1, 70 do
    local y = HORIZON + 1 + math.floor(Pixels.chance(i, 2) * 19)
    p:box(GLINT, math.floor(Pixels.chance(i, 1) * p.width), y, 2 + math.floor((y - HORIZON) / 4), 1)
  end
end

local function mountains(p)
  local row = { edge = { 120, 152, 208 }, light = { { 176, 200, 232 }, { 192, 216, 240 } },
    shade = { { 144, 176, 224 }, { 152, 184, 224 } }, foot = HORIZON - 1, flat = 2 }
  for _, top in ipairs({ { 176, 46, 1.9, 3 }, { 214, 40, 1.8, 7 }, { 252, 47, 1.9, 5 }, { 290, 43, 1.7, 2 } }) do
    row.x, row.y, row.slope, row.seed = unpack(top)
    p:mountain(row)
  end
end

-- The woods to the west come down to the water.
local function woods(p)
  local far = {}
  for i = 0, 24 do far[#far + 1] = { i * 7, HORIZON + 4, 11 - i * 0.36 + Pixels.chance(i, 9) * 2 } end
  p:balls(FAR, far, { edge = { 64, 128, 152 }, floor = HORIZON + 2, leaves = 0.3 })
  for i = 0, 8 do
    local x, r = i * 13 - 4, 13 - i * 0.7 + Pixels.chance(i, 5) * 2
    p:box(INK, x - 2, 76, 5, 12)
    p:box(BARK, x - 1, 76, 3, 11)
    p:balls(WOOD, { { x, 58 + i * 2, r * 0.7 }, { x - 3, 68 + i * 1.3, r * 0.8 }, { x + 4, 69 + i * 1.3, r * 0.8 } },
      { edge = INK, leaves = 0.4 })
  end
end

local function shore(p)
  p:ground({ SAND, { 240, 208, 144 } }, SHORE, { height = 2, length = 60, seed = 3, depth = 12, edge = FOAM })
  p:ground(GRASS, SHORE + 5, { height = 2, length = 46, seed = 8, depth = 44, edge = { 208, 240, 144 } })
  for i = 1, 90 do
    p:stamp(TUFT, { a = GRASS[i % 2 == 0 and 4 or 1] }, math.floor(Pixels.chance(i, 3) * p.width),
      92 + math.floor(Pixels.chance(i, 4) * 24))
  end
  for i = 1, 20 do
    p:stamp(FLOWER, { r = i % 3 == 0 and { 255, 255, 255 } or { 240, 104, 96 }, y = { 255, 224, 96 }, g = GRASS[4] },
      math.floor(Pixels.chance(i, 6) * p.width), 91 + math.floor(Pixels.chance(i, 7) * 18))
  end
end

return function(p)
  p:sky(SKY, 0, HORIZON)
  for _, cloud in ipairs(CLOUDS) do p:balls(CLOUD, cloud, { floor = cloud[1][2] + 4 }) end
  mountains(p)
  sea(p)
  woods(p)
  shore(p)
end
