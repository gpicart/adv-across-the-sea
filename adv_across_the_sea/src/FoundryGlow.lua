-- What shines and smokes in Olivine City's GYM: the fire behind the arch, the
-- steel at the spouts, sparks, puffs of steam and the light of the lamps.
local folder = (...):gsub("[^.]+$", "")
local FoundryWall = require(folder .. "FoundryWall")
local Pixels = require(folder .. "Pixels")

local FoundryGlow = {}

local FIRE = { { 107, 41, 66 }, { 165, 57, 57 }, { 222, 99, 49 }, { 255, 156, 57 }, { 255, 214, 107 },
  { 255, 247, 189 } }

-- The fire behind the arch, brighter below.
function FoundryGlow.behind()
  local arch = FoundryWall.ARCH
  return Pixels.image(arch.w, arch.h, function(c)
    for y = 0, arch.h - 1 do
      for x = 0, arch.w - 1 do
        local side = math.abs(x / arch.w - 0.5)
        c:dot(Pixels.tone(FIRE, y / arch.h * 0.95 + 0.12 - side * 0.35, x, y, 0.9), x, y)
      end
    end
  end)
end

function FoundryGlow.flicker(left, top, arch, time)
  local g = love.graphics
  for i = 1, 14 do
    local long = 1.2 + Pixels.chance(i, 1, 5)
    local turn = time / long + Pixels.chance(i, 2, 5)
    local share, at = turn % 1, math.floor(turn)
    local x = left + Pixels.chance(i, at, 6) * arch.w + math.sin(time * 3 + i) * 3
    g.setColor(1, 0.95, 0.6, 1 - share)
    g.rectangle("fill", math.floor(x), math.floor(top + arch.h * (1 - share * 0.8)), 2, 2)
  end
end

local halos = {}

-- A round light in steps, so many pixels to its border.
local function halo(half)
  if halos[half] then return halos[half] end
  local data = love.image.newImageData(half * 2, half * 2)
  data:mapPixel(function(x, y)
    local far = math.sqrt((x - half + 0.5) ^ 2 + (y - half + 0.5) ^ 2) / half
    return 1, 1, 1, far > 1 and 0 or math.ceil((1 - far) * 5) / 5
  end)
  halos[half] = love.graphics.newImage(data)
  halos[half]:setFilter("nearest", "nearest")
  return halos[half]
end

local function glow(half, x, y, tone, much)
  local g = love.graphics
  g.setBlendMode("add")
  g.setColor(tone[1], tone[2], tone[3], much)
  g.draw(halo(half), x - half, y - half)
  g.setBlendMode("alpha")
end

FoundryGlow.glow = glow

function FoundryGlow.spouts(view, time)
  local g = love.graphics
  for i, spout in ipairs(FoundryWall.SPOUTS) do
    local x, y = view:seen(1, spout[1], spout[2])
    for line = 0, 22 do
      local wave = math.sin((line - time * 60) / 3) + math.sin((line - time * 60) / 7)
      local half = line < 3 and 5 or 4
      g.setColor(1, wave > 0.4 and 0.62 or 0.48, 0.16, 1)
      g.rectangle("fill", x - half, y + line, half * 2, 1)
      g.setColor(1, wave > 0.2 and 1 or 0.84, wave > 0.2 and 0.82 or 0.4, 1)
      g.rectangle("fill", x - half + 2, y + line, half * 2 - 4, 1)
    end
    glow(44, x, y + 12, { 1, 0.5, 0.18 }, 0.26 + 0.05 * math.sin(time * 5 + i * 2))
  end
end

function FoundryGlow.lamps(view, lamps, time)
  for i, lamp in ipairs(lamps) do
    local x, y = view:seen(1, lamp[1], lamp[2] - 9)
    glow(20, x, y, { 1, 0.8, 0.4 }, 0.24 + 0.03 * math.sin(time * 2.4 + i))
  end
end

local SPARKS = 9 -- at each spout

-- Sparks that jump from the steel and fall.
function FoundryGlow.sparks(view, time)
  local g = love.graphics
  for side, spout in ipairs(FoundryWall.SPOUTS) do
    for i = 1, SPARKS do
      local turn = time / 0.9 + Pixels.chance(i, side, 9)
      local at, share = math.floor(turn), turn % 1
      local way = (Pixels.chance(i, at, side) - 0.5) * 74
      local x, y = view:seen(1, spout[1] + way * share, spout[2] + 8 - share * 42 + share * share * 84)
      g.setColor(1, 1 - share * 0.4, 0.7 - share * 0.5, (1 - share) * 1.6)
      g.rectangle("fill", x, y, share < 0.4 and 2 or 1, 1)
    end
  end
end

-- Where the steam comes out: x, y, which way it goes, and every how long.
local VENTS = {
  [1] = { { 34, 176, 1, 5.5 }, { 398, 206, -1, 6.5 }, { 34, 268, 1, 7.5 }, { 398, 300, -1, 5.9 } },
  [0.7] = { { 150, 180, 1, 4.3 }, { 300, 170, -1, 5.1 }, { 60, 300, 1, 6.1 }, { 370, 240, -1, 4.7 },
    { 216, 300, 1, 5.7 } },
}
local PUFFS, LONG = 9, 2.6 -- in each jet, and seconds each lives

function FoundryGlow.steam(view, time, size)
  local g = love.graphics
  for i, vent in ipairs(VENTS[size]) do
    local since = (time + i * 1.7) % vent[4]
    for puff = 1, PUFFS do
      local age = (since - puff * 0.11) / LONG
      if age > 0 and age < 1 then
        local far = 52 * (1 - (1 - age) ^ 2)
        local x, y = view:seen(size, vent[1] + vent[3] * far + Pixels.chance(puff, i, 1) * 8,
          vent[2] - age * 26 + (Pixels.chance(i, puff, 2) - 0.5) * 12)
        g.setColor(0.93, 0.97, 1, (1 - age) * 0.34)
        g.circle("fill", x, y, math.floor(3 + age * 9) * size, 14)
      end
    end
  end
end

return FoundryGlow
