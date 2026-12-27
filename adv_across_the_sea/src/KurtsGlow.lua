-- What moves in KURT's workshop (src/KurtsWorkshop.lua): the fire in its
-- hearth and the garden by the window, both behind the wall, and over the
-- room their light, sparks, dust in the sun and the steam of the tea.
local folder = (...):gsub("[^.]+$", "")
local FoundryGlow = require(folder .. "FoundryGlow")
local KurtsHearth = require(folder .. "KurtsHearth")
local KurtsRoom = require(folder .. "KurtsRoom")
local KurtsWorkshop = require(folder .. "KurtsWorkshop")
local Pixels = require(folder .. "Pixels")

local KurtsGlow = { MAP = "JO_KURTS_HOUSE", FLOOR = KurtsWorkshop.FLOOR }

local TAU = 2 * math.pi
local MOUTH, WINDOW, ANVIL = KurtsHearth.MOUTH, KurtsRoom.WINDOW, KurtsHearth.ANVIL
local FRAMES, SPEED = 12, 10 -- pictures of the fire, and how many a second
local FIRE = { { 90, 33, 57 }, { 148, 41, 49 }, { 222, 82, 41 }, { 255, 148, 49 }, { 255, 214, 99 }, { 255, 255, 214 } }
local LAMP = { x = 122, y = 23 }
local TEA = { x = 212, y = 72 }

-- How high the fire is at a column, of 1, in one of its pictures.
local function flameAt(x, frame)
  local turn = frame / FRAMES * TAU
  local tongue = 0.5 + 0.5 * math.sin(x * 1.05 + math.sin(turn) * 1.6)
  local wave = math.sin(x * 0.5 - turn) * 0.16 + math.sin(x * 1.9 + turn * 2) * 0.1
  local side = math.abs(x / (MOUTH.w - 1) - 0.5) * 2
  return (0.5 + tongue * 0.34 + wave) * (1 - side * side * 0.55)
end

local function fire(frame)
  return Pixels.image(MOUTH.w, MOUTH.h, function(c)
    for x = 0, MOUTH.w - 1 do
      local high = flameAt(x, frame)
      for y = 0, MOUTH.h - 1 do
        local left = 1 - (1 - y / MOUTH.h) / high
        local tone = left < 0 and (y > 4 and 2 or 1) or left < 0.18 and 3 or left < 0.42 and 4 or left < 0.72 and 5 or 6
        if y > MOUTH.h - 3 then tone = (x + frame) % 4 < 2 and 3 or 4 end
        c:dot(FIRE[tone], x, y)
      end
    end
  end)
end

local SKY = { { 140, 206, 247 }, { 181, 231, 255 }, { 222, 247, 247 } }
local LEAF = { { 173, 222, 107 }, { 99, 181, 90 }, { 57, 132, 90 } }
local STEM = { { 148, 198, 90 }, { 82, 140, 82 } }

local function garden()
  local size = WINDOW.r * 2 + 1
  return Pixels.image(size, size, function(c)
    c:sky(SKY, 0, size)
    c:balls({ LEAF[3], LEAF[2], LEAF[1] }, { { 2, 19, 6 }, { 10, 21, 6 }, { 17, 18, 5 } }, { soft = 0.5 })
  end)
end

local function bamboo()
  return Pixels.image(9, 26, function(c)
    c:box(STEM[2], 3, 0, 3, 26)
    c:box(STEM[1], 3, 0, 1, 26)
    for y = 5, 25, 7 do c:box(LEAF[3], 3, y, 3, 1) end
    for i, y in ipairs({ 4, 10, 17 }) do
      local way = i % 2 == 0 and -1 or 1
      for far = 1, 4 do c:box(LEAF[far < 3 and 2 or 1], 4 + way * far, y + math.floor(far / 2), 1, 2) end
    end
  end)
end

local art

local function load()
  art = { fire = {}, garden = garden(), bamboo = bamboo() }
  for frame = 1, FRAMES do art.fire[frame] = fire(frame) end
end

local function drawGarden(view, time)
  local g = love.graphics
  local left, top = view:seen(1, WINDOW.x - WINDOW.r, WINDOW.y - WINDOW.r)
  g.setScissor(left, top, WINDOW.r * 2 + 1, WINDOW.r * 2 + 1)
  g.draw(art.garden, left, top)
  for i, x in ipairs({ 0, 6, 12 }) do
    g.draw(art.bamboo, left + x + math.floor(math.sin(time * 0.9 + i * 1.3) * 1.2 + 0.5), top - 3 - i * 2 % 5)
  end
  g.setScissor()
end

function KurtsGlow.draw(view)
  if not art then load() end
  local g, time = love.graphics, love.timer.getTime()
  view:blacken()
  g.setColor(1, 1, 1, 1)
  local left, top = view:seen(1, MOUTH.x, MOUTH.y)
  g.draw(art.fire[math.floor(time * SPEED) % FRAMES + 1], left, top)
  drawGarden(view, time)
end

-- Sparks that go up from a place: x, y, how many, how far up and to the sides.
local function drawSparks(view, time, x, y, count, high, wide)
  local g = love.graphics
  for i = 1, count do
    local turn = time / (1.1 + Pixels.chance(i, x, 9) * 0.8) + Pixels.chance(i, y, 3)
    local at, share = math.floor(turn), turn % 1
    if Pixels.chance(at, i, x) < 0.6 then
      local way = (Pixels.chance(i, at, 4) - 0.5) * wide
      local left, top = view:seen(1, x + way * (0.3 + share), y - high * share)
      g.setColor(1, 1 - share * 0.5, 0.6 - share * 0.5, 1 - share)
      g.rectangle("fill", left, top, 1, 1)
    end
  end
end

-- Dust, from the window down to the sun on the boards.
local function drawDust(view, time)
  for i = 1, 14 do
    local turn = time / (7 + i % 4) + Pixels.chance(i, 1, 2)
    local share = turn % 1
    local x = WINDOW.x + share * 26 + (Pixels.chance(i, 3, 2) - 0.5) * 18 + math.sin(time * 0.7 + i) * 2
    local left, top = view:seen(1, x, WINDOW.y + 14 + share * 32)
    love.graphics.setColor(1, 1, 0.86, math.sin(share * math.pi) * 0.75)
    love.graphics.rectangle("fill", left, top, 1, 1)
  end
end

local function drawSteam(view, time)
  for i = 1, 5 do
    local share = (time / 2.6 + i / 5) % 1
    local left, top = view:seen(1, TEA.x + math.sin(share * 6 + i) * 2, TEA.y - share * 16)
    love.graphics.setColor(1, 1, 1, (1 - share) * 0.55)
    love.graphics.rectangle("fill", left, top, share < 0.5 and 2 or 3, 2)
  end
end

function KurtsGlow.over(view)
  local g, time = love.graphics, love.timer.getTime()
  local left, top = view:seen(1, 0, 0)
  g.setScissor(left, top, view.floor.wide, view.floor.high)
  local flicker = 0.03 * math.sin(time * 9) + 0.02 * math.sin(time * 23)
  local x, y = view:seen(1, MOUTH.x + MOUTH.w / 2, MOUTH.y + MOUTH.h - 4)
  FoundryGlow.glow(46, x, y, { 1, 0.45, 0.15 }, 0.2 + flicker)
  x, y = view:seen(1, ANVIL.x, ANVIL.y + 7)
  FoundryGlow.glow(14, x, y, { 1, 0.5, 0.15 }, 0.2 + 0.07 * math.sin(time * 2.2))
  x, y = view:seen(1, LAMP.x, LAMP.y)
  FoundryGlow.glow(20, x, y, { 1, 0.8, 0.4 }, 0.2 + flicker / 2)
  drawSparks(view, time, MOUTH.x + 10, MOUTH.y + 14, 12, 26, 26)
  drawSparks(view, time, ANVIL.x, ANVIL.y + 4, 4, 12, 14)
  drawDust(view, time)
  drawSteam(view, time)
  g.setScissor()
end

return KurtsGlow
