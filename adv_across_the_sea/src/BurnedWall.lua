-- The wall of the BURNED TOWER inside (src/BurnedFloor.lua): posts that the
-- fire left black, the plaster between them full of soot, and two places where
-- it fell and the autumn of the city is seen.
local folder = (...):gsub("[^.]+$", "")
local BurnedWood = require(folder .. "BurnedWood")
local Pixels = require(folder .. "Pixels")

local BurnedWall = {}

local INK, OLD, CHAR = BurnedWood.INK, BurnedWood.OLD, BurnedWood.CHAR
local FOOT, STEP = 26, 32 -- pixels: where the plaster ends, and from a post to the next
local GONE = 64 -- the post that came down
local PLASTER = { { 222, 206, 181 }, { 189, 165, 148 }, { 140, 123, 123 }, { 99, 82, 90 } }
local SKY = { { 206, 239, 255 }, { 165, 222, 247 } }
local LEAVES = { { { 255, 206, 90 }, { 239, 165, 57 }, { 198, 115, 41 } },
  { { 247, 140, 82 }, { 222, 90, 57 }, { 165, 57, 49 } } }

BurnedWall.HIGH = 32
-- Where it fell: from which pixel to which.
BurnedWall.OPEN = { { 37, 91 }, { 197, 219 } }

-- The higher, the more soot.
local function plaster(c)
  for x = 0, c.width - 1 do
    for y = 4, FOOT do
      local soot = (FOOT - y) / 22 + Pixels.rough(x, 21, 24) * 0.28
      c:dot(PLASTER[soot < 0.2 and 1 or soot < 0.45 and 2 or soot < 0.75 and 3 or 4], x, y)
    end
  end
end

-- Canes that were inside of the plaster.
local function canes(c, x, y, w, h)
  c:box(CHAR[3], x, y, w, h)
  for line = y + 1, y + h - 1, 4 do c:box(OLD[2], x, line, w, 1) end
  for column = x + 2, x + w - 1, 5 do c:box(OLD[3], column, y, 1, h) end
end

local function patches(c)
  for _, at in ipairs({ { 108, 9, 14, 11 }, { 145, 17, 9, 8 }, { 232, 11, 12, 9 } }) do
    canes(c, at[1], at[2], at[3], at[4])
    c:box(PLASTER[4], at[1], at[2], 3, 2)
    c:box(PLASTER[3], at[1] + at[3] - 2, at[2] + at[4] - 2, 2, 2)
  end
end

-- A canvas that is only from one column to another.
local function between(c, from, to)
  return Pixels.new(to, FOOT + 1, function(x, y, rgb) if x >= from then c:dot(rgb, x, y) end end)
end

local function tree(c, x, y, size, tones)
  c:balls({ tones[3], tones[2], tones[1] }, { { x, y, size },
    { x - size, y + 4, size - 2 }, { x + size, y + 3, size - 2 } },
    { edge = tones[3], floor = FOOT, soft = 0 })
end

local function outside(c, from, to)
  c:box(SKY[2], from, 4, to - from, FOOT - 3)
  c:box(SKY[1], from, 14, to - from, FOOT - 13)
  local clear = between(c, from, to)
  for x = from + 6, to, 19 do
    local isRed = (x - from) % 2 == 0
    tree(clear, x, isRed and 21 or 18, 7, LEAVES[isRed and 2 or 1])
  end
end

-- The plaster that is left at both sides of it ends in points.
local function edges(c, from, to)
  for y = 6, FOOT do
    local left = math.floor(Pixels.chance(math.floor(y / 3), from, 2) * 6)
    local right = math.floor(Pixels.chance(math.floor(y / 3), to, 2) * 6)
    local tone = PLASTER[y < 13 and 4 or y < 20 and 3 or 2]
    c:box(tone, from, y, left, 1)
    c:box(tone, to - right, y, right, 1)
    c:dot(INK, from + left, y)
    c:dot(INK, to - right - 1, y)
  end
end

local function post(c, x)
  local left = math.min(math.max(x - 4, 0), c.width - 8)
  c:box(INK, left, 0, 8, FOOT + 3)
  c:box(CHAR[2], left + 1, 0, 6, FOOT + 3)
  c:box(CHAR[1], left + 1, 0, 2, FOOT + 3)
  for y = 3 + x % 5, FOOT, 7 do c:box(CHAR[3], left + 3, y, 4, 1) end
end

local function posts(c)
  for x = 0, c.width, STEP do
    if x == GONE then BurnedWood.post(c, x - 4, FOOT, 8, 12, 3) else post(c, x) end
  end
end

local function rails(c)
  c:box(INK, 0, 0, c.width, 6)
  c:box(CHAR[2], 0, 0, c.width, 5)
  c:box(CHAR[1], 0, 0, c.width, 2)
  c:box(INK, 0, FOOT, c.width, 6)
  c:box(OLD[3], 0, FOOT + 1, c.width, 4)
  c:box(OLD[2], 0, FOOT + 1, c.width, 1)
  for x = 5, c.width, 19 do c:box(CHAR[2], x, FOOT + 2, 8, 3) end
end

function BurnedWall.draw(c)
  plaster(c)
  patches(c)
  for _, open in ipairs(BurnedWall.OPEN) do
    outside(c, open[1], open[2])
    edges(c, open[1], open[2])
  end
  posts(c)
  rails(c)
end

return BurnedWall
