-- The garden around Goldenrod City's GYM (src/GreenhouseFloor.lua), as it is
-- seen by the glass: the city, clouds that pass, a pond and trees in flower;
-- and in the room the sun, petals, butterflies and water.
local folder = (...):gsub("[^.]+$", "")
local GreenhouseAir = require(folder .. "GreenhouseAir")
local GreenhouseFloor = require(folder .. "GreenhouseFloor")
local GreenhouseWall = require(folder .. "GreenhouseWall")
local Pixels = require(folder .. "Pixels")

local GreenhouseDeep = { MAP = "JO_GOLDENROD_GYM", FLOOR = GreenhouseFloor.FLOOR }

local WIDE, HIGH = GreenhouseFloor.FLOOR.wide, GreenhouseFloor.FLOOR.high
local END, SIDE = GreenhouseWall.HIGH, GreenhouseWall.SIDE
local LAND = 48 -- where the meadow begins, at the end of the room

local SKY = { { 90, 173, 247 }, { 123, 198, 255 }, { 165, 222, 255 }, { 206, 239, 255 }, { 239, 255, 255 } }
local CLOUD = { { 189, 214, 247 }, { 222, 239, 255 }, { 255, 255, 255 }, { 255, 255, 255 } }
local GRASS = { { 74, 173, 90 }, { 99, 198, 99 }, { 123, 214, 107 }, { 156, 231, 123 } }
local CITY = { { 148, 181, 222 }, { 123, 156, 206 }, { 189, 214, 239 } }
local HILLS = { { 99, 181, 156 }, { 123, 206, 165 } }
local BLOSSOM = { { 189, 74, 123 }, { 231, 115, 156 }, { 255, 156, 189 }, { 255, 198, 214 }, { 255, 239, 239 } }
local GREEN = { { 24, 90, 74 }, { 41, 123, 74 }, { 74, 165, 74 }, { 123, 206, 82 }, { 189, 239, 115 } }
local EDGE = { { 132, 41, 90 }, { 24, 66, 66 } }

-- Buildings far away: x, how wide, and how high.
local HOUSES = { { 4, 20, 8 }, { 30, 14, 13 }, { 48, 24, 9 }, { 78, 14, 16 }, { 96, 22, 10 }, { 124, 14, 15 },
  { 144, 20, 11 }, { 170, 12, 19 }, { 186, 26, 12 }, { 308, 18, 14 }, { 330, 14, 20 }, { 348, 26, 10 },
  { 378, 12, 17 }, { 394, 24, 12 }, { 424, 16, 16 }, { 446, 22, 9 }, { 474, 14, 14 }, { 494, 26, 10 } }

local function windows(c, x, y, w, h)
  for row = y + 3, y + h - 3, 4 do
    for column = x + 2, x + w - 3, 4 do c:box(CITY[3], column, row, 2, 2) end
  end
end

-- The RADIO TOWER, over all the others.
local function tower(c, x)
  c:box(CITY[2], x - 6, LAND - 34, 13, 34)
  c:box(CITY[1], x - 6, LAND - 34, 5, 34)
  c:box(CITY[2], x - 9, LAND - 26, 19, 3)
  c:box(CITY[2], x - 3, LAND - 39, 7, 5)
  c:box(CITY[2], x, LAND - 47, 1, 8)
  windows(c, x - 6, LAND - 23, 13, 23)
end

local function hill(c, tone, seed, y, high)
  for x = 0, WIDE - 1 do
    local top = math.floor(y - high * (Pixels.rough(x, seed, 90) * 0.5 + 0.5))
    c:box(tone, x, top, 1, LAND + 2 - top)
  end
end

local function grass(c, x, y)
  local value = 0.5 + 0.3 * math.sin(x / 23 + math.sin(y / 17) * 2) + (Pixels.chance(x, y, 3) - 0.5) * 0.35
  c:dot(Pixels.tone(GRASS, value, x, y, 0.6), x, y)
end

local DOTS = { { 255, 255, 255 }, { 255, 231, 99 }, { 255, 156, 189 } }

local function ground(c)
  for y = LAND, HIGH - 1 do
    for x = 0, WIDE - 1 do
      if y < END or x < SIDE or x >= WIDE - SIDE then grass(c, x, y) end
    end
  end
  for i = 1, 320 do
    local x = math.floor(Pixels.chance(i, 1, 6) * SIDE)
    if i % 2 == 0 then x = WIDE - 1 - x end
    c:box(DOTS[i % 3 + 1], x, END + Pixels.chance(i, 2, 6) * (HIGH - END), 2, 2)
  end
end

local function tree(c, x, y, half, kind)
  local tones = kind == 1 and BLOSSOM or GREEN
  for line = -5, 5 do
    local reach = math.floor(half * math.sqrt(1 - (line / 5.5) ^ 2))
    c:box({ 82, 156, 90 }, x - reach + 4, y + half + line, reach * 2, 1)
  end
  c:box({ 115, 74, 66 }, x - 2, y + half - 4, 5, 8)
  c:balls(tones, { { x, y, half * 0.72 }, { x - half * 0.45, y + half * 0.2, half * 0.56 },
    { x + half * 0.45, y + half * 0.2, half * 0.56 }, { x, y + half * 0.35, half * 0.6 },
    { x - 2, y - half * 0.4, half * 0.5 } }, { edge = EDGE[kind], leaves = 0.45, soft = 0.8 })
end

local TREES = { { 22, 74, 20, 1 }, { 74, 66, 17, 2 }, { 82, 118, 19, 1 }, { 22, 136, 21, 1 }, { 84, 250, 20, 1 },
  { 18, 262, 19, 2 }, { 58, 308, 23, 1 }, { 8, 330, 18, 1 }, { 468, 68, 18, 1 }, { 518, 80, 21, 2 },
  { 462, 128, 18, 1 }, { 522, 152, 22, 1 }, { 460, 228, 19, 2 }, { 520, 246, 20, 1 }, { 468, 306, 21, 1 },
  { 526, 320, 19, 2 }, { 132, 51, 11, 1 }, { 236, 50, 10, 2 }, { 402, 51, 12, 1 } }

local WATER = { { 74, 148, 214 }, { 107, 189, 239 }, { 173, 231, 255 } }
local SHORE = { { 231, 214, 165 }, { 189, 165, 123 } }

-- A pond with lilies, at the left.
local function pond(c, x, y, w, h)
  for dy = -h, h do
    for dx = -w, w do
      local angle = math.atan2(dy, dx)
      local far = math.sqrt((dx / w) ^ 2 + (dy / h) ^ 2) + math.sin(angle * 3) * 0.06
      local tone = far <= 0.8 and WATER[(dx + dy * 5) % 23 < 5 and dy % 6 == 0 and 3 or far > 0.62 and 1 or 2]
        or far <= 0.86 and WATER[3] or far <= 0.95 and SHORE[1] or far <= 1 and SHORE[2]
      c:dot(tone or nil, x + dx, y + dy)
    end
  end
  for _, lily in ipairs({ { -14, -6 }, { 10, 6 }, { -6, 9 }, { 17, -5 } }) do
    c:box(GREEN[2], x + lily[1] - 3, y + lily[2] - 1, 8, 4)
    c:box(GREEN[4], x + lily[1] - 2, y + lily[2] - 1, 6, 3)
    c:box(BLOSSOM[3], x + lily[1], y + lily[2] - 2, 3, 2)
    c:dot(BLOSSOM[5], x + lily[1] + 1, y + lily[2] - 2)
  end
end

-- Stones to step on, at the right.
local function stones(c)
  for i = 0, 13 do
    local x, y = 492 + math.floor(math.sin(i * 0.8) * 9), END + 14 + i * 20
    c:box({ 82, 156, 90 }, x - 6, y - 2, 13, 8)
    c:box({ 206, 198, 206 }, x - 6, y - 3, 13, 7)
    c:box({ 247, 239, 239 }, x - 5, y - 3, 11, 2)
  end
end

local function garden()
  return Pixels.image(WIDE, HIGH, function(c)
    hill(c, HILLS[2], 4, LAND, 16)
    for i, house in ipairs(HOUSES) do
      c:box(CITY[i % 2 + 1], house[1], LAND - house[3], house[2], house[3])
      windows(c, house[1], LAND - house[3], house[2], house[3])
    end
    tower(c, 272)
    hill(c, HILLS[1], 7, LAND, 6)
    ground(c)
    pond(c, 50, 194, 36, 25)
    stones(c)
    for _, one in ipairs(TREES) do tree(c, unpack(one)) end
  end)
end

local function sky()
  return Pixels.image(64, LAND + 2, function(c) c:sky(SKY, 0, LAND + 2) end)
end

local function cloud(seed)
  return Pixels.image(64, 26, function(c)
    local balls = {}
    for i = 0, 6 do
      balls[#balls + 1] = { 10 + i * 7.4, 18 - math.sin(i / 6 * math.pi) * (4 + Pixels.chance(i, seed, 1) * 5),
        5 + math.sin(i / 6 * math.pi) * 5 }
    end
    c:balls(CLOUD, balls, { floor = 22, soft = 0.4 })
  end)
end

local art

local function load()
  art = { garden = garden(), sky = sky(), clouds = { cloud(1), cloud(2), cloud(3) } }
end

local function drawSky(view, left, top, time)
  local g = love.graphics
  for x = 0, WIDE - 1, 64 do g.draw(art.sky, left + x, top) end
  for i = 0, 6 do
    local x = (i * 118 + time * (3 + i % 3)) % (WIDE + 128) - 64
    local size = i % 2 == 0 and 1 or 0.75
    local at = view.x * (0.12 + i % 3 * 0.05)
    g.draw(art.clouds[i % 3 + 1], math.floor(left + x + at * 0.4), top + (i * 11) % 27 - 4, 0, size, size)
  end
end

function GreenhouseDeep.draw(view)
  if not art then load() end
  local time = love.timer.getTime()
  local left, top = view:seen(1, 0, 0)
  love.graphics.setColor(1, 1, 1, 1)
  drawSky(view, left, top, time)
  love.graphics.draw(art.garden, left, top)
  GreenhouseAir.glass(left, top, time)
  view:blacken()
end

function GreenhouseDeep.over(view)
  local time = love.timer.getTime()
  local left, top = view:seen(1, 0, 0)
  love.graphics.setScissor(left, top, WIDE, HIGH)
  GreenhouseAir.water(left, top, time)
  GreenhouseAir.petals(view, time)
  GreenhouseAir.butterflies(left, top, time)
  GreenhouseAir.sun(left, top, time)
  love.graphics.setScissor()
end

return GreenhouseDeep
