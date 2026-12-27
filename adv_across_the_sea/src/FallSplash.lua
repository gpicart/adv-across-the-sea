-- What the waterfall of Cianwood City's GYM throws up (src/FallDeep.lua):
-- foam, rings on the pool, spray, and MAGIKARP that leap.
local folder = (...):gsub("[^.]+$", "")
local DojoFloor = require(folder .. "DojoFloor")
local Pixels = require(folder .. "Pixels")

local FallSplash = {}

local FALL = DojoFloor.FALL
local FOOT = FALL.y + FALL.h
local TAU = 2 * math.pi

-- A ring as a few dashes, wider than it is high.
local function ring(x, y, wide, light)
  local g = love.graphics
  g.setColor(0.86, 0.97, 1, light)
  local many = math.max(8, math.floor(wide * 1.1))
  for i = 0, many - 1 do
    if i % 5 > 0 then
      local angle = i / many * TAU
      g.rectangle("fill", math.floor(x + math.cos(angle) * wide), math.floor(y + math.sin(angle) * wide * 0.45), 2, 1)
    end
  end
end

local RINGS = 9

function FallSplash.rings(view, time)
  for i = 1, RINGS do
    local turn = time / 1.8 + i / RINGS * 3.7
    local at, share = math.floor(turn), turn % 1
    local x = FALL.x + Pixels.chance(i, at, 1) * FALL.w
    local left, top = view:seen(1, x, FOOT + 8 + Pixels.chance(at, i, 2) * 12)
    ring(left, top, 5 + share * 26, (1 - share) * 0.7)
  end
end

local PUFFS = 90

-- Foam where the water falls: puffs that swell and go.
function FallSplash.foam(view, time)
  local g = love.graphics
  for i = 1, PUFFS do
    local turn = time * 1.5 + i * 0.37
    local at, share = math.floor(turn), turn % 1
    local x = FALL.x + 4 + (i - Pixels.chance(i, at, 3)) / PUFFS * (FALL.w - 8)
    local y = FOOT - 1 + (Pixels.chance(at, i, 4) - 0.45) * 13 - share * 5
    local left, top = view:seen(1, x, y)
    local half = math.floor(2 + math.sin(share * math.pi) * (3 + i % 3))
    g.setColor(0.72, 0.89, 0.98, 1)
    g.circle("fill", left, top + 1, half)
    g.setColor(1, 1, 1, 1)
    g.circle("fill", left - 1, top, math.max(1, half - 1))
  end
end

-- White water around a stone, thrown up against the flow.
function FallSplash.around(view, stones, time)
  local g = love.graphics
  for i, stone in ipairs(stones) do
    local left, top = view:seen(1, stone[1], stone[2] + stone[3] * 0.5)
    for step = 0, 11 do
      local angle = step / 12 * TAU
      local swell = math.sin(time * 5 + step * 1.9 + i)
      local wide = stone[3] * 1.25 + swell
      g.setColor(1, 1, 1, 0.65 + swell * 0.25)
      g.rectangle("fill", math.floor(left + math.cos(angle) * wide), math.floor(top + math.sin(angle) * wide * 0.42),
        3, 2)
    end
  end
end

local DROPS = 60

-- Spray that goes up from the foot of the waterfall, and comes down again.
function FallSplash.spray(view, time)
  local g = love.graphics
  for i = 1, DROPS do
    local turn = time / (0.7 + i % 4 * 0.12) + i * 0.41
    local at, share = math.floor(turn), turn % 1
    local x = FALL.x + Pixels.chance(i, at, 5) * FALL.w + (Pixels.chance(at, i, 6) - 0.5) * 40 * share
    local up = (14 + Pixels.chance(i, at, 7) * 22) * 4 * share * (1 - share)
    local left, top = view:seen(1, x, FOOT + 4 - up)
    g.setColor(1, 1, 1, 0.9 * (1 - share * 0.6))
    g.rectangle("fill", left, top, i % 5 == 0 and 2 or 1, i % 5 == 0 and 2 or 1)
  end
end

local MISTS = 16

-- Mist that drifts away from the waterfall over the first stones.
function FallSplash.mist(view, time)
  local g = love.graphics
  for i = 1, MISTS do
    local turn = time / (5 + i % 3) + i * 0.31
    local at, share = math.floor(turn), turn % 1
    local x = FALL.x - 10 + Pixels.chance(i, at, 8) * (FALL.w + 20) + math.sin(time * 0.4 + i) * 8
    local left, top = view:seen(1, x, FOOT - 6 + share * 34)
    local light = math.sin(share * math.pi) * 0.09
    for ringed = 3, 1, -1 do
      g.setColor(0.93, 0.98, 1, light)
      g.ellipse("fill", left, top, (10 + share * 14) * ringed / 2, (5 + share * 6) * ringed / 2)
    end
  end
end

local KARP = {
  ".....YY.......", "....YYY..rr...", "..RRRRRR.rrw..", ".RRoRRRRRrrw..", "wkRooRoRRRr...", "wRRoRooRRRrw..",
  "y.RRRRRR.rrw..", ".y..ww...rr...", ".....w........",
}
local INKS = { R = { 231, 90, 57 }, r = { 247, 173, 123 }, o = { 189, 57, 49 }, Y = { 255, 222, 90 },
  y = { 255, 222, 90 }, w = { 255, 255, 255 }, k = { 33, 33, 49 } }

local LEAPS = { { 66, 158, 5.5, 34 }, { 350, 162, 7.3, 38 }, { 74, 300, 9.1, 30 }, { 342, 330, 8.3, 32 } }
local LONG = 0.85 -- seconds in the air

local karp

-- { x, y, seconds between two leaps, how high }
function FallSplash.leaps(view, time)
  karp = karp or Pixels.image(14, 9, function(c) c:stamp(KARP, INKS, 0, 0) end)
  local g = love.graphics
  for i, leap in ipairs(LEAPS) do
    local gone = (time + i * 2.3) % leap[3]
    local way = i % 2 == 0 and -1 or 1
    local share = gone / LONG
    if share < 1 then
      local x, y = leap[1] + way * (share - 0.5) * 34, leap[2] - leap[4] * 4 * share * (1 - share)
      local left, top = view:seen(1, x, y)
      g.setColor(1, 1, 1, 1)
      g.draw(karp, left, top, (share - 0.5) * 2 * way, -way, 1, 7, 4)
    end
    for splash = 0, 1 do
      local after = gone - splash * LONG
      if after >= 0 and after < 0.7 then
        local left, top = view:seen(1, leap[1] + way * (splash - 0.5) * 34, leap[2] + 3)
        ring(left, top, 3 + after * 18, 1 - after / 0.7)
      end
    end
  end
end

return FallSplash
