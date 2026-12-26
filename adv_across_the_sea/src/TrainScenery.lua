-- What is seen from the side while the MAGNET TRAIN goes by: Johto's hills and
-- Goldenrod City on the left, the sea in the middle, and Saffron City under
-- Kanto's white mountain on the right.  Each layer is a picture that moves at
-- a pace of its own (src/TrainPicture.lua).
local Pixels = require((...):gsub("[^.]+$", "") .. "Pixels")

local TrainScenery = { FAR = 400, LAND = 720, TILE = 48, HORIZON = 68, SHORE = 82, DECK = 124 }

local HEIGHT = 160
local HORIZON, SHORE, DECK, TILE = TrainScenery.HORIZON, TrainScenery.SHORE, TrainScenery.DECK, TrainScenery.TILE
local JOHTO, KANTO = 214, 506 -- where the land ends and where it begins again

local SKY = { { 64, 136, 224 }, { 88, 160, 240 }, { 120, 184, 248 }, { 160, 208, 248 }, { 208, 232, 248 },
  { 248, 240, 216 } }
local CLOUD = { { 152, 184, 232 }, { 192, 216, 248 }, { 232, 240, 255 }, { 255, 255, 255 }, { 255, 255, 255 } }
local SEA = { { 168, 224, 248 }, { 104, 184, 240 }, { 72, 152, 224 }, { 48, 120, 200 } }
local FOAM, INK = { 232, 248, 255 }, { 40, 48, 80 }
local GRASS = { { 144, 216, 96 }, { 112, 192, 80 }, { 80, 160, 72 }, { 56, 136, 64 } }
local LEAF = { { 24, 80, 56 }, { 40, 112, 64 }, { 64, 144, 72 }, { 104, 184, 88 }, { 152, 216, 104 } }
local MAPLE = { { 128, 40, 40 }, { 176, 64, 40 }, { 216, 96, 48 }, { 240, 144, 64 }, { 255, 192, 96 } }
local STONE = { { 240, 240, 248 }, { 208, 208, 224 }, { 160, 160, 192 }, { 112, 112, 152 } }
local GLASS = { { 200, 240, 255 }, { 120, 200, 248 }, { 72, 144, 216 } }
local GOLD, RED, VIOLET = { 248, 200, 72 }, { 216, 72, 64 }, { 200, 160, 232 }
local YELLOW, GREEN = { 248, 216, 88 }, { 88, 152, 112 }

-- Neither these nor the sky move.
function TrainScenery.clouds()
  return Pixels.image(240, HORIZON, function(p)
    p:balls(CLOUD, { { 40, 30, 8 }, { 52, 25, 11 }, { 67, 28, 9 }, { 79, 32, 6 } }, { floor = 34, soft = 0.7 })
    p:balls(CLOUD, { { 150, 17, 6 }, { 160, 13, 8 }, { 171, 16, 6 } }, { floor = 19, soft = 0.7 })
    p:balls(CLOUD, { { 204, 38, 6 }, { 214, 34, 8 }, { 226, 37, 7 } }, { floor = 40, soft = 0.7 })
  end)
end

function TrainScenery.sky()
  return Pixels.image(240, HEIGHT, function(p)
    p:sky(SKY, 0, HORIZON)
    p:box(SEA[1], 0, HORIZON, 240, HEIGHT - HORIZON)
  end)
end

local BLUE = { edge = { 112, 144, 200 }, light = { { 144, 176, 224 }, { 160, 192, 232 } },
  shade = { { 120, 152, 208 }, { 128, 168, 216 } }, foot = HORIZON - 1, flat = 2 }

-- The mountains of both sides, far away.
function TrainScenery.far()
  return Pixels.image(TrainScenery.FAR, HORIZON, function(p)
    for _, top in ipairs({ { 14, 40, 1.6, 3 }, { 66, 34, 1.5, 8 }, { 118, 50, 2, 5 }, { 262, 52, 2, 9 },
      { 384, 44, 1.5, 4 } }) do
      BLUE.x, BLUE.y, BLUE.slope, BLUE.seed = unpack(top)
      p:mountain(BLUE)
    end
    p:mountain({ x = 322, y = 14, flat = 5, slope = 1.05, foot = HORIZON - 1, seed = 21, edge = { 72, 96, 160 },
      light = { { 104, 136, 200 }, { 120, 152, 216 }, { 144, 176, 232 } },
      shade = { { 72, 96, 160 }, { 88, 112, 176 }, { 96, 128, 192 } },
      cap = { height = 15, light = { { 224, 240, 255 }, { 255, 255, 255 } },
        shade = { { 152, 176, 224 }, { 184, 208, 240 } } } })
  end)
end

-- How far down the land goes at a column; nil on the sea.
local function coast(x)
  local inland = math.max(JOHTO - x, x - KANTO)
  if inland < 0 then return nil end
  return math.min(SHORE, HORIZON + 3 + math.floor(inland ^ 0.8 * 0.55 + 2 * Pixels.rough(x, 7, 12)))
end

local function sea(p, from)
  for y = from, HEIGHT - 1 do
    for x = 0, p.width - 1 do p:dot(Pixels.tone(SEA, (y - from) / 60, x, y, 0.5), x, y) end
  end
  for i = 1, 240 do
    local y = from + 2 + math.floor(Pixels.chance(i, 2) * 40)
    p:box(FOAM, math.floor(Pixels.chance(i, 1) * p.width), y, 2 + math.floor((y - from) / 9), 1)
  end
end

local function shore(p)
  for x = 0, p.width - 1 do
    local last = coast(x)
    if last then
      for y = HORIZON - 2, last do p:dot(Pixels.tone(GRASS, (y - HORIZON + 2) / 22, x, y, 0.5), x, y) end
      p:box({ 240, 224, 168 }, x, last + 1, 1, 2)
      p:box(FOAM, x, last + 3, 1, 1)
    end
  end
end

-- The windows of a house: `lit(column, line)` gives the colour of each.
local function windows(p, row, lit)
  local x, w = row[1], row[2]
  for line = HORIZON + 13 - row[3], HORIZON + 1, 4 do
    for column = x + 3, x + w - 5, 4 do p:box(lit(column, line), column, line, 2, 2) end
  end
end

-- A house of a city: { left, wide, high, wall, roof }, on the grass.
local function house(p, row)
  local x, w, h, wall, roof = unpack(row)
  local y = HORIZON + 6 - h
  p:box(INK, x, y, w, h)
  p:box(wall, x + 1, y + 1, w - 2, h - 2)
  p:box(roof, x + 1, y + 1, w - 2, 4)
  p:box(STONE[1], x + 1, y + 1, w - 2, 1)
  p:box(STONE[4], x + w - 2, y + 5, 1, h - 6)
  windows(p, row, function(column, line) return GLASS[(column + line) % 8 < 4 and 2 or 3] end)
end

-- Goldenrod City's RADIO TOWER.
local function radioTower(p, x)
  local foot = HORIZON + 6
  p:box(INK, x + 9, foot - 66, 2, 16)
  p:box(RED, x + 9, foot - 66, 2, 3)
  for line = foot - 60, foot - 52, 4 do p:box(STONE[2], x + 7, line, 6, 1) end
  p:box(INK, x + 1, foot - 51, 18, 12)
  p:box(GOLD, x + 2, foot - 50, 16, 10)
  p:box(GLASS[2], x + 4, foot - 47, 12, 4)
  p:box(GLASS[1], x + 4, foot - 47, 4, 2)
  p:box(INK, x + 3, foot - 39, 14, 39)
  p:box(STONE[2], x + 4, foot - 38, 12, 37)
  p:box(STONE[1], x + 4, foot - 38, 2, 37)
  p:box(STONE[3], x + 14, foot - 38, 2, 37)
  for line = foot - 35, foot - 8, 5 do p:box(GLASS[3], x + 6, line, 7, 3) end
  p:box(GOLD, x + 4, foot - 5, 12, 2)
end

-- SILPH CO., the tallest of Saffron City.
local function silph(p, x)
  local foot = HORIZON + 6
  p:box(INK, x, foot - 56, 26, 56)
  p:box(STONE[2], x + 1, foot - 55, 24, 54)
  p:box(VIOLET, x + 1, foot - 55, 24, 10)
  p:box({ 168, 120, 208 }, x + 1, foot - 47, 24, 2)
  p:box(GLASS[1], x + 9, foot - 58, 8, 12)
  p:box(INK, x + 9, foot - 59, 8, 1)
  for line = foot - 43, foot - 7, 4 do
    p:box(GLASS[2], x + 3, line, 20, 2)
    p:box(GLASS[1], x + 3, line, 6, 1)
  end
  p:box(STONE[3], x + 23, foot - 44, 2, 43)
end

local GOLDENROD = { { 64, 16, 22, STONE[2], GOLD }, { 82, 14, 29, STONE[1], RED }, { 124, 18, 26, STONE[2], GOLD },
  { 143, 13, 19, STONE[1], STONE[3] }, { 157, 16, 15, STONE[2], RED } }
local SAFFRON = { { 556, 15, 18, YELLOW, GREEN }, { 572, 16, 27, YELLOW, STONE[1] }, { 620, 16, 27, YELLOW, STONE[1] },
  { 637, 15, 19, YELLOW, GREEN }, { 653, 17, 16, YELLOW, GREEN } }

-- Trees along the land, out of the way of the cities' middle.
local function trees(p, tones, from, to, seed)
  for x = from, to, 9 do
    local r = 4 + Pixels.chance(x, seed) * 3
    local y = math.min(HORIZON + 9, (coast(x) or HORIZON) - 1)
    p:balls(tones, { { x, y - r, r } }, { edge = INK, leaves = 0.4 })
  end
end

-- The two coasts and the sea between them.
function TrainScenery.land()
  return Pixels.image(TrainScenery.LAND, HEIGHT, function(p)
    sea(p, HORIZON)
    shore(p)
    for _, row in ipairs(GOLDENROD) do house(p, row) end
    radioTower(p, 102)
    for _, row in ipairs(SAFFRON) do house(p, row) end
    silph(p, 591)
    trees(p, LEAF, 74, 176, 9)
    trees(p, MAPLE, 2, 72, 5)
    trees(p, LEAF, 548, 718, 4)
  end)
end

-- At night, the lights of the cities over it.
function TrainScenery.lights()
  local lit = { 255, 232, 144 }
  local function some(column, line) return Pixels.chance(column, line, 6) > 0.35 and lit or nil end
  return Pixels.image(TrainScenery.LAND, HORIZON + 6, function(p)
    for _, rows in ipairs({ GOLDENROD, SAFFRON }) do
      for _, row in ipairs(rows) do windows(p, row, some) end
    end
    for line = HORIZON - 29, HORIZON - 2, 5 do p:box(some(1, line), 108, line, 7, 2) end
    p:box(lit, 106, HORIZON - 41, 12, 3)
    p:box(RED, 111, HORIZON - 60, 2, 2)
    for line = HORIZON - 37, HORIZON - 1, 4 do
      for column = 594, 612, 5 do p:box(some(column, line), column, line, 4, 1) end
    end
  end)
end

-- A stretch of the rail and what holds it: it is repeated all the way.
function TrainScenery.rail()
  return Pixels.image(TILE, HEIGHT, function(p)
    p:box(INK, 0, DECK, TILE, 11)
    p:box(STONE[1], 0, DECK + 1, TILE, 2)
    p:box(STONE[2], 0, DECK + 3, TILE, 5)
    p:box(STONE[4], 0, DECK + 8, TILE, 2)
    for x = 0, TILE - 1, 8 do p:box(STONE[3], x, DECK + 3, 1, 5) end
    p:box(INK, 17, DECK + 11, 14, HEIGHT - DECK)
    p:box(STONE[2], 18, DECK + 10, 12, HEIGHT - DECK)
    p:box(STONE[1], 18, DECK + 10, 3, HEIGHT - DECK)
    p:box(STONE[4], 27, DECK + 10, 3, HEIGHT - DECK)
    p:box(STONE[4], 18, DECK + 10, 12, 2)
  end)
end

-- The ground under it, on land or in the sea, repeated too.
function TrainScenery.ground(isSea)
  return Pixels.image(TILE, HEIGHT, function(p)
    local from = DECK + 6
    local tones = isSea and { SEA[3], SEA[4] } or { GRASS[2], GRASS[3], GRASS[4] }
    for y = from, HEIGHT - 1 do
      for x = 0, TILE - 1 do p:dot(Pixels.tone(tones, (y - from) / (HEIGHT - from), x, y, 0.8), x, y) end
    end
    for i = 1, isSea and 9 or 16 do
      local x, y = math.floor(Pixels.chance(i, 3) * 40), from + 6 + math.floor(Pixels.chance(i, 4) * 40)
      if isSea then p:box(i % 3 == 0 and FOAM or SEA[2], x, y, 8, 1) else p:box(GRASS[1], x, y, 2, 1) end
    end
  end)
end

return TrainScenery
