-- The crater under Blackthorn City's GYM (src/CraterFloor.lua): a lake of
-- lava far below, its walls of basalt lit from there, the pillars that hold
-- the floors, two falls of lava, and embers that come up.
local folder = (...):gsub("[^.]+$", "")
local CraterFloor = require(folder .. "CraterFloor")
local DeepShapes = require(folder .. "DeepShapes")
local DeepView = require(folder .. "DeepView")
local Pixels = require(folder .. "Pixels")

local CraterDeep = {}

local LAST = 0.4 -- how large the lake is seen
local SLICES = 84
local HIGH = math.ceil(DeepView.depthOf(LAST)) + 1
local ROOM = { x = 16, y = 48, w = 384, h = 272 } -- between the crater's walls

local CRUST = { { 82, 24, 41 }, { 132, 33, 41 } }
local LAVA = { CRUST[1], CRUST[2], { 206, 57, 33 }, { 239, 99, 33 }, { 255, 148, 49 }, { 255, 206, 90 },
  { 255, 247, 181 } }
local BASALT = { { 214, 206, 222 }, { 173, 165, 189 }, { 132, 123, 148 }, { 90, 82, 107 } }
local VEIN = { 255, 181, 107 }

local TAU = 2 * math.pi
local LAKE, FRAMES = 128, 12 -- a side of its picture, which has no seam, and how many of them
local TICK = 0.16 -- seconds of each

-- How hot the lake is at a point, by waves that fit its side and come back to
-- where they began.
local function heat(x, y, turn)
  local u, v, t = x / LAKE * TAU, y / LAKE * TAU, turn * TAU
  local bend = math.sin(v * 2 + math.sin(t)) * 1.1 + math.sin(u * 3 - v + 1) * 0.6
  local sway = math.sin(u * 2 + math.cos(t)) * 1.1 + math.sin(v * 3 + u + 2) * 0.6
  local plates = math.abs(math.sin(u * 2 + bend) + math.sin(v * 3 + sway)) / 2
  local small = math.sin(u * 7 + bend * 2 + t) * math.sin(v * 6 + sway * 2 - t) * 0.16
  return 1 - plates ^ 0.7 * 0.95 + small
end

local function lakes()
  local out = {}
  for frame = 1, FRAMES do
    out[frame] = Pixels.image(LAKE, LAKE, function(c)
      for y = 0, LAKE - 1 do
        for x = 0, LAKE - 1 do
          c:dot(Pixels.tone(LAVA, heat(x, y, frame / FRAMES), x, y, 0.5), x, y)
        end
      end
    end)
    out[frame]:setWrap("repeat", "repeat")
  end
  return out
end

local COLUMN, JOINT = 14, 330 -- how wide the columns of basalt are, and how long till they break

-- Columns with three sides to the light, each broken at a height of its own,
-- with veins of fire near the lake.
local function wallTone(along, down)
  local column, across = math.floor(along / COLUMN), along % COLUMN
  local at = down + math.floor(Pixels.chance(column, 3, 1) * JOINT)
  local part, left = math.floor(at / JOINT), at % JOINT
  if across == COLUMN - 1 then
    return down > HIGH - 120 and Pixels.chance(column, math.floor(down / 60), 5) < 0.5 and VEIN or BASALT[4]
  end
  if left < 5 then return BASALT[1] elseif left < 10 then return BASALT[4] end
  local dark = Pixels.chance(column, part, 2) < 0.4 and 1 or 0
  return BASALT[math.min(4, (across < 3 and 1 or across < 8 and 2 or 3) + dark)]
end

local slices = {}
for i = 0, SLICES do slices[i + 1] = LAST + (0.995 - LAST) * i / SLICES end

local FIRE, DUSK = { 1.15, 0.56, 0.3 }, { 0.46, 0.38, 0.56 } -- the light down there, and up here

local function shade(size)
  local up = math.min(1, (size - LAST) / (1 - LAST) * 1.35) ^ 0.7
  local out = {}
  for i = 1, 3 do out[i] = FIRE[i] + (DUSK[i] - FIRE[i]) * up end
  return unpack(out)
end

local art

local function load()
  art = { lakes = lakes(), walls = DeepShapes.walls(ROOM, HIGH, wallTone),
    discs = DeepShapes.discs(14, { { 0.15, 0.8 }, { 0.42, 1 }, { 0.7, 0.76 }, { 1, 0.5 } }),
    quad = love.graphics.newQuad(0, 0, 1, 1, LAKE, LAKE) }
end

local function drawLake(view, time)
  local picture = art.lakes[math.floor(time / TICK) % FRAMES + 1]
  local x, y = view.x * LAST + time * 1.5, view.y * LAST - time * 2
  art.quad:setViewport(math.floor(x) % LAKE, math.floor(y) % LAKE, view.w, view.h)
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(picture, art.quad, 0, 0)
end

local BUBBLES, SWELL = 16, 1.6 -- how many at a time, and seconds each

-- Bubbles that swell in the lake and burst.
local function drawBubbles(view, time)
  local g = love.graphics
  for i = 1, BUBBLES do
    local turn = time / SWELL + i * 0.61
    local at, share = math.floor(turn), turn % 1
    local x = ROOM.x + Pixels.chance(i, at, 3) * ROOM.w
    local y = ROOM.y + Pixels.chance(at, i, 4) * ROOM.h
    local left, top = view:seen(LAST, x, y)
    if share < 0.7 then
      local half = math.floor(share * 5)
      g.setColor(1, 0.62, 0.22, 1)
      g.rectangle("fill", left - half + 1, top - half, half * 2 - 1, half * 2 + 1)
      g.rectangle("fill", left - half, top - half + 1, half * 2 + 1, half * 2 - 1)
      g.setColor(1, 0.95, 0.7, 1)
      g.rectangle("fill", left - half + 1, top - half + 1, math.max(1, half - 1), 1)
    else
      local half = 3 + math.floor((share - 0.7) * 14)
      g.setColor(1, 0.95, 0.7, (1 - share) * 3)
      for _, way in ipairs({ { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 }, { -0.7, -0.7 }, { 0.7, -0.7 } }) do
        g.rectangle("fill", DeepView.round(left + way[1] * half), DeepView.round(top + way[2] * half), 1, 1)
      end
    end
  end
end

local STREAM = 7 -- half the width of a fall of lava

-- A slice of the two falls, that run down.
local function drawFalls(view, size, time)
  local g, down = love.graphics, DeepView.depthOf(size)
  local wave = math.sin((down - time * 150) / 9) + math.sin((down - time * 150) / 23)
  local half = math.max(2, STREAM * size)
  for _, x in ipairs(CraterFloor.HEADS) do
    local left, top = view:seen(size, x, ROOM.y + 5)
    g.setColor(0.94, wave > 0.7 and 0.5 or 0.36, 0.13, 1)
    g.rectangle("fill", math.floor(left - half), top - 3, math.floor(half * 2), 5)
    g.setColor(1, wave > 0.4 and 0.94 or 0.72, wave > 0.4 and 0.6 or 0.28, 1)
    g.rectangle("fill", math.floor(left - half * 0.45), top - 2, math.max(1, math.floor(half * 0.9)), 4)
  end
end

local EMBERS = 70

-- What comes up from the lake, from one size to another.
local function drawEmbers(view, from, to, time)
  local g = love.graphics
  for i = 1, EMBERS do
    local long = 5 + Pixels.chance(i, 1, 1) * 6
    local turn = time / long + Pixels.chance(i, 2, 1)
    local at, share = math.floor(turn), turn % 1
    local size = LAST + share ^ 1.6 * (1.2 - LAST)
    if size > from and size <= to then
      local x = ROOM.x + Pixels.chance(i, at, 7) * ROOM.w + math.sin(time * 1.7 + i) * 9
      local y = ROOM.y + Pixels.chance(at, i, 8) * ROOM.h + math.cos(time * 1.3 + i * 2) * 6
      local left, top = view:seen(size, x, y)
      local wide = size > 0.75 and i % 3 == 0 and 2 or 1
      g.setColor(1, 0.95 - share * 0.55, 0.6 - share * 0.5, math.min(1, (1 - share) * 2.5))
      g.rectangle("fill", left, top, wide, wide)
    end
  end
end

local function drawPillar(view, one, size)
  local r, g, b = shade(size)
  local isRing = DeepView.depthOf(size) % 52 < 6
  local more = isRing and 1.2 or 0.92
  love.graphics.setColor(r * 0.72 * more, g * 0.68 * more, b * 0.8 * more)
  DeepShapes.post(view, art.discs, one, size, isRing and 1 or 0)
end

local function draw(view, pillars)
  if not art then load() end
  local time = love.timer.getTime()
  drawLake(view, time)
  drawBubbles(view, time)
  drawEmbers(view, LAST, 0.6, time)
  for _, size in ipairs(slices) do
    love.graphics.setColor(shade(size))
    art.walls:draw(view, size, DeepView.depthOf(size))
    drawFalls(view, size, time)
    for _, one in ipairs(pillars) do
      if size <= (one.top or 1) then drawPillar(view, one, size) end
    end
  end
  drawEmbers(view, 0.6, 1, time)
  view:blacken()
end

-- The lava that comes out of the heads, the light from below, and the embers
-- that are already over the floor.
local function over(view)
  local g, time = love.graphics, love.timer.getTime()
  for _, x in ipairs(CraterFloor.HEADS) do
    local left, top = view:seen(1, x, 36)
    for line = 0, 11 do
      local wave = math.sin((line - time * 60) / 3) + math.sin((line - time * 60) / 7)
      g.setColor(1, wave > 0.4 and 0.94 or 0.7, wave > 0.4 and 0.6 or 0.27, 1)
      g.rectangle("fill", left - 2, top + line, 4, 1)
    end
  end
  drawEmbers(view, 1, 2, time)
  g.setBlendMode("add")
  g.setColor(1, 0.35, 0.1, 0.05 + 0.015 * math.sin(time * 1.9) + 0.01 * math.sin(time * 5.3))
  g.rectangle("fill", 0, 0, view.w, view.h)
end

local function room(map, floor, pillars)
  return { MAP = map, FLOOR = floor, draw = function(view) draw(view, pillars) end, over = over }
end

-- { x, y, half its width }; those with a `top` end below the floor, where a
-- boulder can come to rest.
CraterDeep.BELOW = room("JO_BLACKTHORN_GYM_1F", CraterFloor.BELOW, {
  { 184, 76, 9 }, { 248, 76, 9 }, { 280, 92, 7 }, { 280, 168, 7 }, { 152, 124, 10 }, { 136, 200, 8 },
  { 136, 296, 10 }, { 216, 180, 9 }, { 272, 220, 9 }, { 280, 296, 10 }, { 184, 220, 8 },
  { 264, 56, 6, top = 0.93 }, { 264, 72, 6, top = 0.93 }, { 168, 88, 6, top = 0.93 }, { 168, 104, 6, top = 0.93 },
  { 264, 120, 6, top = 0.93 }, { 264, 136, 6, top = 0.93 },
})
CraterDeep.ABOVE = room("JO_BLACKTHORN_GYM_2F", CraterFloor.ABOVE, {
  { 140, 76, 10 }, { 276, 76, 10 }, { 140, 180, 10 }, { 276, 180, 10 }, { 140, 300, 11 }, { 276, 300, 11 },
  { 208, 300, 9 },
})

return CraterDeep
