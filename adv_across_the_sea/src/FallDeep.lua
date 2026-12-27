-- The water of Cianwood City's GYM (src/DojoFloor.lua): the great waterfall,
-- its pool, and the streams that go by both sides of the dojo.
local folder = (...):gsub("[^.]+$", "")
local DojoFloor = require(folder .. "DojoFloor")
local FallSplash = require(folder .. "FallSplash")
local Pixels = require(folder .. "Pixels")

local FallDeep = { MAP = "JO_CIANWOOD_GYM", FLOOR = DojoFloor.FLOOR }

local FALL = DojoFloor.FALL
local TILE = 128
local TAU = 2 * math.pi

local BED = { { 24, 74, 115 }, { 33, 90, 132 }, { 41, 107, 148 }, { 57, 123, 165 } }
local SHEET = { { 49, 115, 173 }, { 74, 148, 206 }, { 115, 189, 231 }, { 173, 222, 247 }, { 231, 247, 255 },
  { 255, 255, 255 } }

local function loop(image)
  image:setWrap("repeat", "repeat")
  return image
end

-- Pebbles under the water.
local function bed()
  return loop(Pixels.image(TILE, TILE, function(c)
    for y = 0, TILE - 1 do
      for x = 0, TILE - 1 do
        local u, v = x / TILE * TAU, y / TILE * TAU
        local value = 0.5 + 0.3 * math.sin(u * 5 + math.sin(v * 4) * 1.6) * math.sin(v * 6 + math.cos(u * 3) * 1.8)
          + 0.15 * math.sin(u * 2 + v)
        c:dot(Pixels.tone(BED, value, x, y, 0.7), x, y)
      end
    end
  end))
end

-- A number from 0 to 1 that changes slowly downwards and quickly across, with
-- no seam.
local function strand(x, y, thin, seed)
  local column = math.floor(x / thin)
  local first = Pixels.chance(column, seed, 81)
  local long = 1 + math.floor(Pixels.chance(column, seed, 82) * 3)
  return 0.5 + 0.5 * math.sin(y / TILE * TAU * long + first * TAU) * (0.4 + Pixels.chance(column, seed, 83) * 0.6)
end

-- The water that comes down, in strands.
local function sheet()
  return loop(Pixels.image(TILE, TILE, function(c)
    for y = 0, TILE - 1 do
      for x = 0, TILE - 1 do
        local value = strand(x, y, 8, 1) * 0.35 + strand(x, y, 4, 2) * 0.35 + strand(x, y, 2, 3) * 0.3
        c:dot(Pixels.tone(SHEET, value * 0.95, x, y, 0.35), x, y)
      end
    end
  end))
end

-- Only the whitest of some strands, over the others and faster.
local function streaks()
  return loop(Pixels.image(TILE, TILE, function(c)
    for y = 0, TILE - 1 do
      for x = 0, TILE - 1 do
        local value = strand(x, y, 2, 7) * 0.6 + strand(x, y, 8, 8) * 0.4
        if value > 0.72 then c:dot(SHEET[value > 0.8 and 6 or 5], x, y) end
      end
    end
  end))
end

-- Lines of foam that the streams carry.
local function current()
  return loop(Pixels.image(TILE, TILE, function(c)
    for i = 1, 46 do
      local x, y = math.floor(Pixels.chance(i, 1, 84) * TILE), math.floor(Pixels.chance(i, 2, 84) * TILE)
      local long = 6 + math.floor(Pixels.chance(i, 3, 84) * 18)
      for step = 0, long do
        local bend = math.floor(math.sin(step / 5 + i) * 1.6 + 0.5)
        c:dot(SHEET[(step < 2 or step > long - 2) and 3 or i % 3 == 0 and 6 or 4], (x + bend) % TILE, (y + step) % TILE)
      end
    end
  end))
end

local art

local function load()
  art = { bed = bed(), sheet = sheet(), streaks = streaks(), current = current(),
    quad = love.graphics.newQuad(0, 0, 1, 1, TILE, TILE) }
end

-- Fills a box of the screen with a picture that repeats, from its point x, y.
local function fill(image, box, x, y)
  art.quad:setViewport(math.floor(x) % TILE, math.floor(y) % TILE, box[3], box[4])
  love.graphics.draw(image, art.quad, box[1], box[2])
end

local function drawStreams(view, time)
  local g, screen = love.graphics, { 0, 0, view.w, view.h }
  local x, y = view.x - view.w / 2, view.y - view.h / 2
  g.setColor(1, 1, 1, 1)
  fill(art.bed, screen, view.x * 0.93 + math.sin(time * 1.3) * 1.5, view.y * 0.93)
  g.setColor(0.35, 0.72, 0.9, 0.28 + 0.05 * math.sin(time * 1.1))
  g.rectangle("fill", unpack(screen))
  g.setColor(1, 1, 1, 0.45)
  fill(art.current, screen, x + 37, y - time * 26)
  g.setColor(1, 1, 1, 0.85)
  fill(art.current, screen, x, y - time * 44)
end

-- Darker behind, where the rock is, and white where it breaks.
local function drawFall(view, time)
  local g = love.graphics
  local left, top = view:seen(1, FALL.x, FALL.y)
  local box = { left, top, FALL.w, FALL.h }
  g.setColor(1, 1, 1, 1)
  fill(art.sheet, box, 0, -time * 120)
  g.setColor(1, 1, 1, 0.55)
  fill(art.sheet, box, 51, -time * 170)
  g.setColor(1, 1, 1, 0.9)
  fill(art.streaks, box, 13, -time * 215)
  for line = 0, 39 do
    g.setColor(0.05, 0.14, 0.3, 0.55 * (1 - line / 40) ^ 1.4)
    g.rectangle("fill", left, top + line, FALL.w, 1)
    g.setColor(1, 1, 1, 0.5 * (line / 40) ^ 2)
    g.rectangle("fill", left, top + FALL.h - 40 + line, FALL.w, 1)
  end
end

-- The water leaves the ledges in two, and there is shade under them.
local function drawLedges(view, time)
  local g = love.graphics
  for i, ledge in ipairs(DojoFloor.LEDGES) do
    local left, top = view:seen(1, ledge[1], ledge[2])
    local half = ledge[3]
    for line = 0, 30 do
      local share = line / 30
      g.setColor(0.1, 0.28, 0.46, 0.7 * (1 - share))
      local wide = math.floor(half * 1.1 * (1 - share * 0.7))
      g.rectangle("fill", left - wide, top + half * 0.5 + line, wide * 2, 1)
    end
    g.setColor(1, 1, 1, 0.95)
    for drop = 0, 15 do
      local share = (time * 1.9 + drop * 0.23 + i) % 1
      local way = drop % 2 == 0 and 1 or -1
      local x = left + way * (half * (0.4 + share * 0.95))
      g.rectangle("fill", math.floor(x), math.floor(top - half * 0.9 + share * share * half * 2.4), 3, 3)
    end
  end
end

function FallDeep.draw(view)
  if not art then load() end
  local time = love.timer.getTime()
  drawStreams(view, time)
  FallSplash.rings(view, time)
  FallSplash.around(view, DojoFloor.STONES, time)
  drawFall(view, time)
  drawLedges(view, time)
  FallSplash.foam(view, time)
  view:blacken()
end

local COLORS = { { 1, 0.3, 0.3 }, { 1, 0.65, 0.2 }, { 1, 1, 0.3 }, { 0.3, 1, 0.4 }, { 0.3, 0.6, 1 }, { 0.6, 0.35, 1 } }

-- The rainbow in the spray, that comes and goes.
local function drawRainbow(view, time)
  local g = love.graphics
  g.setBlendMode("add")
  g.setLineStyle("rough")
  g.setLineWidth(3)
  local left, top = view:seen(1, 262, 150)
  for i, color in ipairs(COLORS) do
    local light = 0.1 + 0.05 * math.sin(time * 0.7)
    g.setColor(color[1] * light, color[2] * light, color[3] * light, 1)
    g.arc("line", "open", left, top, 86 - i * 3, math.pi * 1.04, math.pi * 1.8)
  end
  g.setBlendMode("alpha")
end

local function drawLamps(view, time)
  local g = love.graphics
  g.setBlendMode("add")
  for i, flame in ipairs(DojoFloor.LAMPS) do
    local left, top = view:seen(1, flame[1], flame[2])
    local light = 0.045 + 0.012 * math.sin(time * 7 + i * 2) + 0.01 * math.sin(time * 11 + i)
    for _, half in ipairs({ 30, 19, 10 }) do
      g.setColor(light * 1.3, light * 0.85, light * 0.35, 1)
      g.circle("fill", left, top, half)
    end
  end
  g.setBlendMode("alpha")
end

function FallDeep.over(view)
  local g, time = love.graphics, love.timer.getTime()
  local left, top = view:seen(1, 0, 0)
  g.setScissor(left, top, view.floor.wide, view.floor.high)
  FallSplash.spray(view, time)
  FallSplash.leaps(view, time)
  drawRainbow(view, time)
  drawLamps(view, time)
  FallSplash.mist(view, time)
  g.setScissor()
end

return FallDeep
