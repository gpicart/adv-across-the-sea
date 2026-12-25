-- What is behind each region's three POKéMON (src/TrioPicture.lua): Kanto in
-- the morning, Johto at dusk, Hoenn by the sea.  Drawn by hand, once.
local TrioScenery = {}

TrioScenery.WIDTH, TrioScenery.HEIGHT = 240, 120
local WIDTH, HEIGHT = TrioScenery.WIDTH, TrioScenery.HEIGHT
local HORIZON = 74

local function color(rgb, alpha) love.graphics.setColor(rgb[1] / 255, rgb[2] / 255, rgb[3] / 255, alpha or 1) end

local function box(rgb, x, y, w, h)
  color(rgb)
  love.graphics.rectangle("fill", x, y, w, h)
end

local function shape(rgb, ...)
  color(rgb)
  love.graphics.polygon("fill", ...)
end

local function disc(rgb, x, y, radius, alpha)
  color(rgb, alpha)
  love.graphics.circle("fill", x, y, radius)
end

local function mix(a, b, share)
  return { a[1] + (b[1] - a[1]) * share, a[2] + (b[2] - a[2]) * share, a[3] + (b[3] - a[3]) * share }
end

local function gradient(from, to, y, h, step)
  for i = 0, h - 1, step do box(mix(from, to, i / h), 0, y + i, WIDTH, step) end
end

-- Ground whose edge goes up and down.
local function hills(rgb, y, height, length, shift)
  color(rgb)
  for x = 0, WIDTH - 1, 2 do
    local top = math.floor(y - height * math.sin((x + shift) * 2 * math.pi / length) + 0.5)
    love.graphics.rectangle("fill", x, top, 2, HEIGHT - top)
  end
end

local function cloud(x, y)
  for _, part in ipairs({ { 0, 5, 30, 5 }, { 5, 2, 18, 5 }, { 10, 0, 8, 4 } }) do
    box({ 255, 255, 255 }, x + part[1], y + part[2], part[3], part[4])
  end
end

local function kanto()
  gradient({ 88, 168, 240 }, { 248, 232, 200 }, 0, HORIZON, 4)
  cloud(66, 18)
  cloud(150, 30)
  shape({ 112, 136, 192 }, 64, HORIZON + 6, 110, 26, 130, 26, 176, HORIZON + 6)
  shape({ 240, 248, 255 }, 99, 38, 110, 26, 130, 26, 141, 38, 133, 43, 126, 38, 119, 45, 111, 39, 105, 43)
  hills({ 88, 168, 104 }, HORIZON - 2, 5, 120, 20)
  hills({ 72, 144, 72 }, HORIZON + 12, 4, 160, 70)
  gradient({ 104, 184, 80 }, { 56, 120, 56 }, HORIZON + 20, HEIGHT - HORIZON - 20, 4)
end

-- A tower of five roofs, `x` its middle.
local function pagoda(x, foot)
  local roof, wall = { 104, 40, 64 }, { 160, 72, 72 }
  for i = 0, 4 do
    local y, half = foot - 12 - i * 11, 20 - i * 3
    box(wall, x - half + 7, y, (half - 7) * 2, 12)
    shape(roof, x - half - 2, y, x - half + 6, y - 5, x + half - 6, y - 5, x + half + 2, y)
    box(roof, x - half - 3, y - 1, half * 2 + 6, 2)
  end
  box(roof, x - 1, foot - 72, 2, 12)
end

local function johto()
  gradient({ 120, 72, 144 }, { 255, 192, 96 }, 0, HORIZON, 4)
  disc({ 255, 232, 168 }, 138, 50, 22, 0.35)
  disc({ 255, 240, 192 }, 138, 50, 17)
  hills({ 184, 88, 96 }, HORIZON - 4, 6, 140, 90)
  pagoda(104, HORIZON + 6)
  hills({ 200, 104, 48 }, HORIZON + 8, 4, 100, 10)
  gradient({ 208, 136, 56 }, { 128, 64, 40 }, HORIZON + 16, HEIGHT - HORIZON - 16, 4)
end

local function palm(x, y)
  local leaf = { 32, 120, 72 }
  shape({ 136, 88, 56 }, x, y, x + 4, y, x + 9, y - 30, x + 7, y - 30)
  for _, tip in ipairs({ { -14, -4 }, { -10, -14 }, { 6, -18 }, { 22, -12 }, { 24, 0 } }) do
    shape(leaf, x + 8, y - 34, x + 8 + tip[1], y - 30 + tip[2], x + 8, y - 28)
  end
end

local function hoenn()
  gradient({ 32, 136, 216 }, { 184, 240, 232 }, 0, HORIZON - 8, 4)
  cloud(152, 14)
  disc({ 255, 255, 255 }, 112, 25, 5, 0.7)
  disc({ 255, 255, 255 }, 105, 18, 7, 0.55)
  shape({ 72, 128, 128 }, 70, HORIZON - 6, 108, 32, 122, 32, 164, HORIZON - 6)
  shape({ 232, 104, 56 }, 108, 32, 122, 32, 118, 40, 115, 36, 111, 42)
  gradient({ 32, 120, 208 }, { 64, 200, 216 }, HORIZON - 8, 32, 4)
  for i = 0, 17 do box({ 200, 248, 248 }, (i * 53) % 232, HORIZON - 3 + i % 4 * 6, 7, 1) end
  hills({ 240, 248, 240 }, HORIZON + 18, 3, 90, 0)
  hills({ 240, 216, 152 }, HORIZON + 20, 3, 90, 0)
  palm(146, HORIZON + 26)
end

local DRAWN = { KANTO = kanto, JOHTO = johto, HOENN = hoenn }
local ready = {}

-- The picture of a region.
function TrioScenery.of(name)
  if ready[name] then return ready[name] end
  local g = love.graphics
  local canvas = g.newCanvas(WIDTH, HEIGHT)
  canvas:setFilter("nearest", "nearest")
  g.push("all")
  g.reset()
  g.setCanvas(canvas)
  DRAWN[name]()
  g.pop()
  ready[name] = canvas
  return canvas
end

return TrioScenery
