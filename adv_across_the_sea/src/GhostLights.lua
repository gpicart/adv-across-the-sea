-- What shines in Ecruteak City's GYM: the flames of ghosts and the eyes in
-- the abyss, the sparks of the way that is not seen and what is left of it
-- where the player has stepped, and the light of the candles.
local folder = (...):gsub("[^.]+$", "")
local GhostFloor = require(folder .. "GhostFloor")
local Pixels = require(folder .. "Pixels")

local GhostLights = {}

local CELL = 16
local TAU = 2 * math.pi
local BLUE = { { 239, 255, 255 }, { 148, 222, 255 }, { 82, 140, 239 }, { 66, 74, 181 } }
local VIOLET = { { 255, 239, 255 }, { 231, 165, 255 }, { 173, 90, 231 }, { 99, 57, 173 } }

-- Ghosts' flames: where they wander around, how far, how deep (by how large
-- they are seen), how long a turn takes, and of which color.
local WISPS = {
  { 90, 150, 26, 14, 0.58, 13, 1 }, { 150, 120, 30, 10, 0.44, 17, 2 }, { 262, 140, 34, 16, 0.6, 15, 2 },
  { 330, 180, 24, 20, 0.74, 11, 1 }, { 200, 210, 44, 12, 0.42, 19, 1 }, { 96, 224, 20, 16, 0.8, 12, 2 },
  { 310, 250, 28, 12, 0.5, 16, 1 }, { 150, 262, 36, 10, 0.56, 14, 2 }, { 40, 190, 22, 26, 0.64, 18, 1 },
  { 382, 130, 20, 22, 0.52, 13, 2 }, { 222, 96, 30, 8, 0.7, 12, 1 }, { 380, 260, 18, 18, 0.76, 15, 2 },
}

-- Eyes: where, how large they are seen, and when they open.
local EYES = { { 100, 190, 0.5, 0 }, { 320, 214, 0.46, 5 }, { 210, 160, 0.4, 9 }, { 60, 110, 0.55, 13 },
  { 370, 160, 0.48, 17 } }
local TURN, OPEN = 21, 3.4 -- seconds from once to the next, and with them open

local FRAMES = 4

-- A flame of so many pixels, one of its pictures.
local function flame(tones, tall, frame)
  local wide = math.floor(tall * 0.75)
  return Pixels.image(wide + 4, tall, function(c)
    for y = 0, tall - 1 do
      local up = 1 - y / (tall - 1)
      local half = wide / 2 * (1 - up) ^ 0.8 * math.min(1, 0.55 + up * 2.2) * 1.15
      local bend = math.sin(up * 3 + frame / FRAMES * TAU) * up * tall * 0.16
      for x = 0, wide + 3 do
        local far = math.abs(x - (wide + 3) / 2 - bend) / math.max(0.6, half)
        local tone = far < 0.35 and up < 0.5 and 1 or far < 0.6 and up < 0.72 and 2 or far < 0.85 and 3 or 4
        if far <= 1 then c:dot(tones[tone], x, y) end
      end
    end
  end)
end

-- Of a halo: how far, and how bright.
local STEPS = { { 1, 0.05 }, { 0.84, 0.06 }, { 0.67, 0.07 }, { 0.5, 0.08 }, { 0.32, 0.1 } }

local function halo(half)
  local data = love.image.newImageData(half * 2, half * 2)
  data:mapPixel(function(x, y)
    local far, bright = math.sqrt((x - half + 0.5) ^ 2 + (y - half + 0.5) ^ 2) / half, 0
    for _, step in ipairs(STEPS) do
      if far <= step[1] then bright = bright + step[2] end
    end
    return 1, 1, 1, bright
  end)
  local image = love.graphics.newImage(data)
  image:setFilter("nearest", "nearest")
  return image
end

-- The stone of the way, seen for a moment where one steps.
local function step()
  return Pixels.image(CELL, CELL, function(c)
    c:box(VIOLET[3], 1, 1, 14, 14)
    c:box(VIOLET[4], 2, 2, 12, 12)
    c:box(BLUE[2], 1, 1, 14, 1)
    c:box(BLUE[2], 1, 1, 1, 14)
    for i = 0, 3 do
      c:box(VIOLET[2], 7 - i, 4 + i, 2 + i * 2, 1)
      c:box(VIOLET[2], 7 - i, 11 - i, 2 + i * 2, 1)
    end
    c:box(BLUE[1], 7, 7, 2, 2)
  end)
end

local EYE = { "#......#", "##....##", "###..###", ".##..##." }

local art

local function load()
  art = { flames = {}, small = halo(18), large = halo(40), step = step() }
  for kind, tones in ipairs({ BLUE, VIOLET }) do
    art.flames[kind] = {}
    for tall = 6, 16 do
      art.flames[kind][tall] = {}
      for frame = 1, FRAMES do art.flames[kind][tall][frame] = flame(tones, tall, frame) end
    end
  end
  art.eyes = Pixels.image(8, 4, function(c) c:stamp(EYE, { ["#"] = { 255, 82, 115 } }, 0, 0) end)
end

local function glow(image, x, y, tone, bright)
  local g = love.graphics
  g.setBlendMode("add")
  g.setColor(tone[1] / 255, tone[2] / 255, tone[3] / 255, bright)
  g.draw(image, x - image:getWidth() / 2, y - image:getHeight() / 2)
  g.setBlendMode("alpha")
end

local function drawWisp(view, i, one, time)
  local x, y, far, high, size, turn, kind = unpack(one)
  local angle = (time / turn + i * 0.37) * TAU
  local left, top = view:seen(size, x + math.cos(angle) * far, y + math.sin(angle * 2) * high)
  local tall = math.floor(6 + (size - 0.4) * 24)
  local picture = art.flames[kind][math.min(16, tall)][math.floor(time * 7 + i) % FRAMES + 1]
  glow(art.small, left, top, (kind == 1 and BLUE or VIOLET)[3], 0.35 + size * 0.6)
  love.graphics.setColor(1, 1, 1, math.min(1, size + 0.25))
  love.graphics.draw(picture, left - math.floor(picture:getWidth() / 2), top - math.floor(tall * 0.7))
end

local function drawEyes(view, one, time)
  local since = (time - one[4]) % TURN
  if since > OPEN or since % 1.7 > 1.55 then return end
  local x, y = view:seen(one[3], one[1], one[2])
  love.graphics.setColor(1, 1, 1, math.min(1, since * 1.5, (OPEN - since) * 1.5) * 0.8)
  love.graphics.draw(art.eyes, x - 4, y - 2)
end

-- What shines between two sizes.
function GhostLights.drawDeep(view, from, to, time)
  if not art then load() end
  for _, one in ipairs(EYES) do
    if one[3] > from and one[3] <= to then drawEyes(view, one, time) end
  end
  for i, one in ipairs(WISPS) do
    if one[5] > from and one[5] <= to then drawWisp(view, i, one, time) end
  end
end

local WAY = {}
GhostFloor.FLOOR:cells(function(x, y, letter)
  if letter == "p" then WAY[#WAY + 1] = { x, y, key = x .. "," .. y } end
end)

local STAYS = 2.6 -- seconds a step is seen
local SPARK, SHORT = 3.2, 0.9 -- seconds between a cell's sparks, and of one
local stepped = {}

local function drawSpark(x, y, share)
  local long = share < 0.25 and 1 or share < 0.6 and 3 or 2
  love.graphics.setColor(0.86, 0.8, 1, 1 - math.abs(share - 0.45))
  love.graphics.rectangle("fill", x - long, y, long * 2 + 1, 1)
  love.graphics.rectangle("fill", x, y - long, 1, long * 2 + 1)
end

-- The way that is not seen.
function GhostLights.drawWay(view, time)
  local player = view.player
  stepped[player.cellX .. "," .. player.cellY] = time
  for i, cell in ipairs(WAY) do
    local x, y = view:seen(1, cell[1] * CELL, cell[2] * CELL)
    local since = time - (stepped[cell.key] or -STAYS)
    if since < STAYS then
      love.graphics.setColor(1, 1, 1, 0.85 * (1 - since / STAYS))
      love.graphics.draw(art.step, x, y)
    end
    local turn = (time + i * 1.13) / SPARK
    local at, share = math.floor(turn), (turn % 1) * SPARK / SHORT
    if share < 1 then
      drawSpark(x + 4 + math.floor(Pixels.chance(i, at, 2) * 8), y + 4 + math.floor(Pixels.chance(at, i, 6) * 8), share)
    end
  end
end

local WARM = { 255, 156, 74 }

-- The light of the candles, on everything around them.
function GhostLights.drawHalos(view, time)
  for i, one in ipairs(GhostFloor.PILLARS) do
    local x, y = view:seen(1, one[1], one[2] - 8)
    glow(art.large, x, y, WARM, 0.62 + 0.1 * math.sin(time * 5 + i * 2) + 0.06 * math.sin(time * 13 + i))
  end
  for i, spot in ipairs(GhostFloor.CANDLES) do
    local x, y = view:seen(1, spot[1] * CELL + 8, spot[2] * CELL + 6)
    glow(art.large, x, y, WARM, 0.55 + 0.1 * math.sin(time * 6 + i * 3) + 0.05 * math.sin(time * 17 + i))
  end
end

return GhostLights
