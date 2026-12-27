-- The lake of Mahogany Town's GYM (src/IceFloor.lua): dark water down to a bed
-- that is hardly seen, who swims in it (src/LakeSwimmers.lua), the ice over
-- it with its cracks and bubbles, and at the sides water with floes.
local folder = (...):gsub("[^.]+$", "")
local DeepShapes = require(folder .. "DeepShapes")
local DeepView = require(folder .. "DeepView")
local IceFloor = require(folder .. "IceFloor")
local LakeSwimmers = require(folder .. "LakeSwimmers")
local Pixels = require(folder .. "Pixels")

local LakeDeep = { MAP = "JO_MAHOGANY_GYM", FLOOR = IceFloor.FLOOR }

local CELL = 16
local LAKE = { x = 16, y = 48, w = 384, h = 256 } -- all the water
local ICE = { x = 112, y = 48, w = 192, h = 256 } -- what is frozen of it
local LAST = 0.5 -- how large the bed is seen
local SLICES = 44
local HIGH = math.ceil(DeepView.depthOf(LAST)) + 1

local BED = { { 16, 49, 107 }, { 24, 62, 125 }, { 33, 78, 145 }, { 44, 96, 167 } }
local STONE = { { 132, 189, 222 }, { 99, 156, 206 }, { 74, 123, 181 }, { 49, 90, 148 } }
local WHITE, PALE = { 1, 1, 1 }, { 0.72, 0.9, 1 }
local TILE = 128

local function bed()
  local image = Pixels.image(TILE, TILE, function(c)
    local turn = 2 * math.pi / TILE
    for y = 0, TILE - 1 do
      for x = 0, TILE - 1 do
        local u, v = x * turn, y * turn
        local value = 0.42 + 0.24 * math.sin(u * 2 + math.sin(v * 3) * 1.3) * math.sin(v * 2 + math.cos(u) * 1.7)
          + 0.16 * math.sin(v * 7 + math.sin(u * 3) * 2)
        c:dot(Pixels.tone(BED, value, x, y, 0.8), x, y)
      end
    end
  end)
  image:setWrap("repeat", "repeat")
  return image
end

local function wallTone(along, down)
  local rough = math.floor(Pixels.rough(along, math.floor(down / 30), 11) * 6)
  local layer = math.floor((down + rough) / 16)
  local line = (down + rough) % 16
  if line < 2 then return STONE[1] end
  return STONE[Pixels.chance(math.floor(along / 9), layer, 4) < 0.4 and 3 or line > 12 and 4 or 2]
end

-- A picture with parts that let see what is below.  `draw(put)`, with
-- put(x, y, rgb, how much it covers).
local function clear(wide, high, draw)
  local data = love.image.newImageData(wide, high)
  draw(function(x, y, rgb, cover)
    x, y = math.floor(x), math.floor(y)
    if x < 0 or y < 0 or x >= wide or y >= high then return end
    local _, _, _, old = data:getPixel(x, y)
    if cover > old then data:setPixel(x, y, rgb[1], rgb[2], rgb[3], cover) end
  end)
  local image = love.graphics.newImage(data)
  image:setFilter("nearest", "nearest")
  return image
end

-- A crack that goes on until it is too thin, and others that leave it.
local function crack(put, x, y, angle, long, seed, cover)
  for step = 1, long do
    angle = angle + (Pixels.chance(step, seed, 3) - 0.5) * 0.7
    x, y = x + math.cos(angle), y + math.sin(angle)
    put(x, y, WHITE, cover)
    if step < long * 0.5 then put(x, y + 1, PALE, cover * 0.45) end
    if cover > 0.4 and Pixels.chance(seed, step, 8) < 0.05 then
      local side = Pixels.chance(step, seed, 9) < 0.5 and -1 or 1
      crack(put, x, y, angle + side * 0.9, math.floor((long - step) * 0.55), seed + step, cover * 0.75)
    end
  end
end

local CRACKS = 11

local function cracks()
  return clear(ICE.w, ICE.h, function(put)
    for i = 1, CRACKS do
      crack(put, Pixels.chance(i, 1, 2) * ICE.w, (i - 0.5) / CRACKS * ICE.h, Pixels.chance(i, 2, 2) * 6.28,
        50 + math.floor(Pixels.chance(i, 3, 2) * 60), i * 100, 0.85)
    end
  end)
end

-- Bubbles that froze one over the other as they came up.
local function bubbles(seed)
  return clear(ICE.w, ICE.h, function(put)
    for i = 1, 46 do
      local group = i % 9
      local x = (Pixels.chance(group, 1, 5) + (Pixels.chance(i, 2, 5) - 0.5) * 0.16) * ICE.w
      local y = (Pixels.chance(group, 3, 5) + (Pixels.chance(i, 4, 5) - 0.5) * 0.14) * ICE.h
      local half = 1 + Pixels.chance(i, 6, 5) * 3 * (seed == 1 and 1 or 0.75)
      for dy = -4, 4 do
        for dx = -4, 4 do
          local far = math.sqrt(dx * dx + dy * dy)
          if far <= half then put(x + dx, y + dy, WHITE, far > half - 1 and 0.55 or 0.28) end
        end
      end
    end
  end)
end

-- Frost near what stands on the ice, thin away from it.
local function frost()
  local function near(x, y)
    local least = 9
    for dy = -1, 1 do
      for dx = -1, 1 do
        local cx, cy = math.floor(x / CELL) + dx, math.floor(y / CELL) + dy
        if IceFloor.letter(cx, cy):find("[.TSWR]") then
          local ax = math.max(cx * CELL - x, 0, x - cx * CELL - CELL + 1)
          local ay = math.max(cy * CELL - y, 0, y - cy * CELL - CELL + 1)
          least = math.min(least, math.sqrt(ax * ax + ay * ay))
        end
      end
    end
    return least
  end
  return clear(ICE.w, ICE.h, function(put)
    for y = 0, ICE.h - 1 do
      for x = 0, ICE.w - 1 do
        local far = near(ICE.x + x, ICE.y + y) + Pixels.chance(x, y, 6) * 3
        put(x, y, PALE, far < 6 and 0.42 or far < 9 and 0.26 or 0.13)
      end
    end
  end)
end

-- A floe seen from above, and its side under the water.
local function floe(seed)
  local wide, high = 18 + seed * 5 % 17, 13 + seed * 7 % 9
  return clear(wide + 2, high + 6, function(put)
    for y = 0, high + 4 do
      for x = 0, wide do
        local function inside(line)
          local angle = math.atan2(line - high / 2, x - wide / 2)
          local rough = 0.86 + Pixels.rough((angle + 3.2) * 4, seed, 3) * 0.22
          return ((x - wide / 2) / (wide / 2)) ^ 2 + ((line - high / 2) / (high / 2)) ^ 2 < rough
        end
        if inside(y) then
          local isLit = not inside(y - 2)
          put(x, y, isLit and WHITE or Pixels.chance(math.floor(x / 4), math.floor(y / 2), seed) < 0.2
            and { 0.8, 0.88, 0.97 } or { 0.92, 0.95, 1 }, 1)
        elseif inside(y - 2) then
          put(x, y, { 0.45, 0.68, 0.88 }, 1)
        elseif inside(y - 5) then
          put(x, y, { 0.35, 0.62, 0.86 }, 0.5)
        end
      end
    end
  end)
end

local art

local function load()
  art = { bed = bed(), quad = love.graphics.newQuad(0, 0, 1, 1, TILE, TILE),
    walls = DeepShapes.walls(LAKE, HIGH, wallTone),
    cracks = cracks(), bubbles = { bubbles(1), bubbles(2) }, frost = frost(), floes = {} }
  for seed = 1, 6 do art.floes[seed] = floe(seed) end
end

local function drawBed(view, time)
  local x, y = view.x * LAST, view.y * LAST
  art.quad:setViewport(math.floor(x) % TILE, math.floor(y + math.sin(time * 0.3) * 2) % TILE, view.w, view.h)
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(art.bed, art.quad, 0, 0)
end

local function drawWalls(view)
  for i = 0, SLICES do
    local size = LAST + (0.995 - LAST) * i / SLICES
    local light = (i / SLICES) ^ 1.6
    love.graphics.setColor(0.17 + light * 0.6, 0.28 + light * 0.6, 0.46 + light * 0.5, 1)
    art.walls:draw(view, size, DeepView.depthOf(size))
  end
end

local RAYS = 7

-- Light that comes in from above, slanted, and moves as the water does.
local function drawRays(view, time)
  local g = love.graphics
  g.setBlendMode("add")
  for i = 1, RAYS do
    local x = LAKE.x + (i - 0.5) / RAYS * LAKE.w + math.sin(time * 0.25 + i * 2) * 22
    local wide = 10 + 7 * math.sin(time * 0.4 + i)
    local light = 0.05 + 0.035 * math.sin(time * 0.6 + i * 1.7)
    local x1, y1 = view:seen(1, x, LAKE.y)
    local x2, y2 = view:seen(LAST, x - 130, LAKE.y + LAKE.h)
    g.setColor(light * 0.6, light, light * 1.3, 1)
    g.polygon("fill", x1, y1, x1 + wide * 2, y1, x2 + wide, y2 + 40, x2, y2 + 40)
  end
  g.setBlendMode("alpha")
end

local RISING = 40

-- Bubbles on their way up.
local function drawRising(view, time)
  local g = love.graphics
  for i = 1, RISING do
    local turn = time / (4 + i % 4) + i * 0.37
    local at, share = math.floor(turn), turn % 1
    local size = LAST + share * (0.98 - LAST)
    local group = i % 8
    local x = LAKE.x + Pixels.chance(group, math.floor(at / 3), 2) * LAKE.w + math.sin(time * 3 + i) * 3 + i % 5 * 3
    local y = LAKE.y + Pixels.chance(math.floor(at / 3), group, 6) * LAKE.h + i % 3 * 4
    local left, top = view:seen(size, x, y)
    g.setColor(0.55, 0.8, 1, 0.25 + share * 0.5)
    g.rectangle(share > 0.6 and "line" or "fill", left, top, share > 0.6 and 2 or 1, share > 0.6 and 2 or 1)
  end
end

local STRIPES = { { 0, 9, 0.17 }, { 15, 3, 0.13 }, { 70, 4, 0.1 }, { 118, 14, 0.12 }, { 138, 2, 0.16 } }

-- What shines on the ice, and goes by as one moves.
local function drawShine(view, left, top)
  local g, round = love.graphics, 190
  local shift = view.x * 0.45 + view.y * 0.3
  g.setScissor(left, top, ICE.w, ICE.h)
  for start = -2, 3 do
    for _, one in ipairs(STRIPES) do
      local x = left + (start * round + one[1] + shift) % (round * 5) - round
      g.setColor(0.85, 0.96, 1, one[3])
      g.polygon("fill", x + ICE.h * 0.5, top, x + ICE.h * 0.5 + one[2], top, x + one[2], top + ICE.h, x, top + ICE.h)
    end
  end
  g.setScissor()
end

local function layer(view, image, size, r, green, b, a)
  local x, y = view:seen(size, ICE.x, ICE.y)
  love.graphics.setColor(r, green, b, a)
  love.graphics.draw(image, x, y, 0, size, size)
end

local function drawIce(view)
  layer(view, art.bubbles[2], 0.93, 0.55, 0.78, 1, 0.7)
  layer(view, art.cracks, 0.965, 0.3, 0.55, 0.85, 0.7)
  layer(view, art.bubbles[1], 0.98, 0.85, 0.96, 1, 0.9)
  layer(view, art.frost, 1, 1, 1, 1, 1)
  local left, top = view:seen(1, ICE.x, ICE.y)
  drawShine(view, left, top)
  layer(view, art.cracks, 1, 1, 1, 1, 1)
end

local FLOES = 9 -- at each side

-- The water that is not frozen: what glitters on it, and floes that rock.
local function drawWater(view, time)
  local g = love.graphics
  for side = 0, 1 do
    local from = side == 0 and LAKE.x or ICE.x + ICE.w
    for i = 1, 34 do
      local turn = time / 2.6 + i * 0.29
      local at, share = math.floor(turn), turn % 1
      local x = from + 4 + Pixels.chance(i + side * 40, at, 1) * 84
      local y = LAKE.y + Pixels.chance(at, i + side * 40, 2) * LAKE.h
      local left, top = view:seen(1, x, y)
      local long = math.floor(math.sin(share * math.pi) * 7)
      g.setColor(0.6, 0.84, 1, 0.55)
      g.rectangle("fill", left - math.floor(long / 2), top, long, 1)
    end
    for i = 1, FLOES do
      local x = from + 8 + Pixels.chance(i, side, 11) * 52 + math.sin(time * 0.5 + i * 1.9) * 3
      local y = LAKE.y + 6 + (i - 1 + Pixels.chance(side, i, 12) * 0.5) / FLOES * (LAKE.h - 10)
      local left, top = view:seen(1, x, y + math.sin(time * 1.1 + i) * 1.2)
      g.setColor(1, 1, 1, 1)
      g.draw(art.floes[(i + side * 2) % #art.floes + 1], left, top)
    end
  end
end

function LakeDeep.draw(view)
  if not art then load() end
  local time = love.timer.getTime()
  drawBed(view, time)
  drawWalls(view)
  LakeSwimmers.draw(view, LAKE, time)
  drawRays(view, time)
  drawRising(view, time)
  drawIce(view)
  drawWater(view, time)
  view:blacken()
end

local FLAKES = 46

-- Snow so fine that it hardly falls.
function LakeDeep.over(view)
  local g, time = love.graphics, love.timer.getTime()
  local left, top = view:seen(1, 0, 0)
  g.setScissor(left, top, view.floor.wide, view.floor.high - CELL)
  for i = 1, FLAKES do
    local fast = 7 + i % 4 * 4
    local x = (Pixels.chance(i, 1, 13) * view.w + math.sin(time * 0.6 + i) * 9 - view.x * (1 + i % 3 * 0.1)) % view.w
    local y = (Pixels.chance(i, 2, 13) * view.h + time * fast - view.y * (1 + i % 3 * 0.1)) % view.h
    g.setColor(1, 1, 1, 0.45 + i % 3 * 0.2)
    local wide = i % 7 == 0 and 2 or 1
    g.rectangle("fill", math.floor(x), math.floor(y), wide, wide)
  end
  g.setScissor()
end

return LakeDeep
