-- The abyss of Ecruteak City's GYM (src/GhostFloor.lua): the dark, mist that
-- drifts at four depths, pillars that come up through it, flames of ghosts
-- that wander, and now and then a pair of eyes.
local folder = (...):gsub("[^.]+$", "")
local DeepView = require(folder .. "DeepView")
local GhostFloor = require(folder .. "GhostFloor")
local GhostLights = require(folder .. "GhostLights")
local Pixels = require(folder .. "Pixels")

local GhostDeep = { MAP = "JO_ECRUTEAK_GYM", FLOOR = GhostFloor.FLOOR }

local NIGHT = { 0.028, 0.016, 0.06 } -- the bottom, which is not seen
local MIST = 256 -- a side of the mist's picture, which goes on without a seam
-- The mist, from the deepest: how large it is seen, its color, how dense and
-- how fast it drifts, in pixels a second.
local LAYERS = {
  { size = 0.36, tone = { 0.15, 0.09, 0.3 }, alpha = 0.55, x = 3, y = 1 },
  { size = 0.5, tone = { 0.24, 0.13, 0.42 }, alpha = 0.5, x = -5, y = 1.5 },
  { size = 0.66, tone = { 0.32, 0.22, 0.56 }, alpha = 0.36, x = 7, y = -2 },
  { size = 0.84, tone = { 0.46, 0.36, 0.7 }, alpha = 0.2, x = -10, y = 2 },
}
local SLICES = 90
local LAST = 0.3
local RING = 40 -- from one ring of a pillar to the next
local STONE = { 0.52, 0.47, 0.68 }

local TAU = 2 * math.pi

-- How dense the mist is at a point, from 0 to 1, by waves that fit its side.
local function density(x, y, seed)
  local u, v = x / MIST * TAU, y / MIST * TAU
  local bend = math.sin(v * 2 + seed) * 0.9 + math.sin(u + v + seed * 2) * 0.7
  local sway = math.sin(u * 2 - seed) * 0.8 + math.sin(u * 3 + v + seed) * 0.4
  local value = math.sin(u * 2 + bend) + math.sin(v * 3 + sway) + 0.6 * math.sin(u * 5 - v * 2 + bend * 1.5)
    + 0.4 * math.sin(v * 7 + u * 3 + sway * 2)
  return math.max(0, value / 3 + 0.12)
end

local THIN = { 0, 0.34, 0.67, 1 } -- how much of it is seen in each of its tones

local function mist(seed)
  local data = love.image.newImageData(MIST, MIST)
  data:mapPixel(function(x, y)
    return 1, 1, 1, Pixels.tone(THIN, density(x, y, seed) * 1.15, x, y, 0.8)
  end)
  local image = love.graphics.newImage(data)
  image:setFilter("nearest", "nearest")
  image:setWrap("repeat", "repeat")
  return image
end

local WIDEST = 14

-- Slices of a pillar by half their width, the light from the left.
local function discs()
  local out = {}
  for half = 1, WIDEST do
    out[half] = Pixels.image(half * 2 + 1, half * 2 + 1, function(c)
      for y = -half, half do
        for x = -half, half do
          local share = (x + half) / (half * 2)
          local tone = 255 * (share < 0.12 and 0.7 or share < 0.38 and 1 or share < 0.68 and 0.72 or 0.46)
          if x * x + y * y <= (half + 0.3) ^ 2 then c:dot({ tone, tone, tone }, x + half, y + half) end
        end
      end
    end)
  end
  return out
end

local art

local function load()
  art = { discs = discs(), mist = {}, quad = love.graphics.newQuad(0, 0, 1, 1, MIST, MIST) }
  for i in ipairs(LAYERS) do art.mist[i] = mist(i * 1.7) end
end

-- What is left of the light at a depth: none at the bottom.
local function light(size) return math.max(0, (size - LAST - 0.04) / (1 - LAST - 0.04)) ^ 1.3 end

local function shade(size)
  local left = light(size)
  return NIGHT[1] + left * 0.9, NIGHT[2] + left * 0.86, NIGHT[3] + left
end

-- Every pillar: { x, y, half its width }.
local PILLARS = {}
for _, one in ipairs(GhostFloor.PILLARS) do PILLARS[#PILLARS + 1] = { one[1], one[2], one[3] - 1 } end
for _, spot in ipairs({ { 124, 88 }, { 292, 88 }, { 172, 88 }, { 244, 88 }, { 124, 306 }, { 292, 306 },
  { 172, 290 }, { 244, 290 } }) do
  PILLARS[#PILLARS + 1] = { spot[1], spot[2], 8 }
end

local slices = {}
for i = 0, SLICES do slices[i + 1] = LAST + (0.99 - LAST) * i / SLICES end

-- One pillar, from one size to another.
local function drawPillar(view, one, from, to)
  for _, size in ipairs(slices) do
    if size > from and size <= to then
      local half = math.max(1, DeepView.round(one[3] * size))
      local x, y = view:seen(size, one[1], one[2])
      local isRing = DeepView.depthOf(size) % RING < 7
      local left = light(size) * (isRing and 1.35 or 1)
      half = math.min(WIDEST, isRing and half + 1 or half)
      love.graphics.setColor(NIGHT[1] + STONE[1] * left, NIGHT[2] + STONE[2] * left, NIGHT[3] + STONE[3] * left)
      love.graphics.draw(art.discs[half], x - half, y - half)
    end
  end
end

local function drawMist(view, i, time)
  local layer, quad = LAYERS[i], art.quad
  local x, y = view.x * layer.size + time * layer.x, view.y * layer.size + time * layer.y
  quad:setViewport(math.floor(x) % MIST, math.floor(y) % MIST, view.w, view.h)
  love.graphics.setColor(layer.tone[1], layer.tone[2], layer.tone[3], layer.alpha)
  love.graphics.draw(art.mist[i], quad, 0, 0)
end

-- All that is seen between two sizes.
local function drawBand(view, from, to, time)
  for _, one in ipairs(PILLARS) do drawPillar(view, one, from, to) end
  GhostLights.drawDeep(view, from, to, time)
  local depth = view.fall:depth()
  local size = depth and DeepView.sizeAt(depth)
  if size and size > from and size <= to then view.fall:draw(view, size, shade) end
end

-- `view`: src/DeepView.lua.
function GhostDeep.draw(view)
  if not art then load() end
  local g, time, from = love.graphics, love.timer.getTime(), LAST
  g.setColor(NIGHT)
  g.rectangle("fill", 0, 0, view.w, view.h)
  for i, layer in ipairs(LAYERS) do
    drawBand(view, from, layer.size, time)
    drawMist(view, i, time)
    from = layer.size
  end
  drawBand(view, from, 1, time)
  GhostLights.drawWay(view, time)
  view:blacken()
end

function GhostDeep.over(view) GhostLights.drawHalos(view, love.timer.getTime()) end

return GhostDeep
