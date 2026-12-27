-- The iron and glass around Goldenrod City's GYM.  The glass is left empty:
-- src/GreenhouseDeep.lua draws the garden behind it.
local folder = (...):gsub("[^.]+$", "")
local Pixels = require(folder .. "Pixels")

local GreenhouseWall = {}

GreenhouseWall.HIGH = 80 -- of the glass at the end
GreenhouseWall.SIDE = 112 -- how wide what is seen at each side is
local BAY = 40 -- from one post to the next
local FOOT = 12 -- lines of the wall of stone under the glass
local BAR = 41 -- where a bar crosses, and the arches begin

local INK = { 66, 82, 115 }
local IRON = { { 255, 255, 255 }, { 231, 239, 247 }, { 181, 198, 222 }, { 123, 148, 181 } }
local STONE = { { 255, 255, 255 }, { 239, 231, 239 }, { 206, 198, 222 }, { 165, 156, 198 } }
local LEAF = { { 24, 90, 74 }, { 41, 123, 74 }, { 74, 165, 74 }, { 123, 206, 82 }, { 189, 239, 115 } }
local ROSES = { { { 255, 148, 181 }, { 231, 74, 123 } }, { { 255, 247, 239 }, { 247, 189, 198 } } }
local HEART = { { 255, 173, 189 }, { 239, 90, 132 }, { 173, 41, 90 } }

local ROSE = { ".Ld.", "LdLd", "dLLd", ".dd." }
local HEARTS = { ".##.##.", "#Ll#dd#", "#lldddd", "#ldddd#", ".#ddd#.", "..#d#..", "...#..." }

local function upright(c, x, from, to)
  c:box(INK, x - 1, from, 1, to - from)
  c:box(IRON[1], x, from, 2, to - from)
  c:box(IRON[2], x + 2, from, 1, to - from)
  c:box(IRON[3], x + 3, from, 1, to - from)
  c:box(INK, x + 4, from, 1, to - from)
end

local function level(c, x, y, w)
  c:box(INK, x, y - 1, w, 1)
  c:box(IRON[1], x, y, w, 2)
  c:box(IRON[3], x, y + 2, w, 1)
  c:box(INK, x, y + 3, w, 1)
end

-- An arch between two posts, with a heart where it is highest.
local function arch(c, x)
  local middle, half = x + BAY / 2 + 1.5, BAY / 2 - 3
  for dx = -half, half do
    local y = BAR - math.floor(26 * math.sqrt(math.max(0, 1 - (dx / (half + 0.5)) ^ 2)) + 0.5)
    local near = BAR - math.floor(26 * math.sqrt(math.max(0, 1 - ((math.abs(dx) + 1) / (half + 0.5)) ^ 2)) + 0.5)
    c:box(IRON[1], middle + dx, y, 1, math.max(2, near - y + 1))
    c:dot(INK, middle + dx, y - 1)
  end
  for _, angle in ipairs({ 0.75, 1.25, 1.9, 2.4 }) do
    for far = 9, 24 do c:dot(IRON[2], middle + math.cos(angle) * far * 0.68, BAR - math.sin(angle) * far) end
  end
  c:box(IRON[1], middle, BAR + 4, 1, GreenhouseWall.HIGH - FOOT - BAR - 4)
  c:stamp(HEARTS, { ["#"] = HEART[3], L = { 255, 255, 255 }, l = HEART[1], d = HEART[2] }, middle - 3, BAR - 8)
end

-- Roses that climb by a post or lie on the wall: how thick, by balls.
local function climb(c, x, from, to, seed)
  local balls = {}
  for y = from, to, 5 do
    balls[#balls + 1] = { x + math.sin(y * 0.3 + seed) * 3, y, 3.4 + Pixels.chance(y, seed, 1) * 1.8 }
  end
  c:balls(LEAF, balls, { edge = LEAF[1], leaves = 0.5, soft = 0.8 })
  for y = from, to, 7 do
    local tones = ROSES[(math.floor(y / 7) + seed) % 2 + 1]
    c:stamp(ROSE, { L = tones[1], d = tones[2] }, x - 3 + math.floor(Pixels.chance(seed, y, 2) * 5), y - 2)
  end
end

local function foot(c, from, wide)
  local top = GreenhouseWall.HIGH - FOOT
  c:box(INK, from, top - 1, wide, 1)
  c:box(STONE[1], from, top, wide, 3)
  c:box(STONE[4], from, top + 3, wide, 1)
  c:box(STONE[2], from, top + 4, wide, FOOT - 5)
  for x = from + 4, from + wide - 15, 20 do
    c:box(STONE[3], x, top + 5, 14, 5)
    c:box(STONE[1], x + 1, top + 6, 13, 4)
  end
  c:box(INK, from, GreenhouseWall.HIGH - 1, wide, 1)
end

local function farEnd(c, wide)
  local from, to = GreenhouseWall.SIDE - 4, wide - GreenhouseWall.SIDE
  level(c, from, 3, to - from)
  level(c, from, BAR, to - from)
  for x = from, to - 1, BAY do arch(c, x) end
  for x = from, to, BAY do upright(c, x, 0, GreenhouseWall.HIGH - FOOT) end
  foot(c, from - 4, to - from + 12)
  for i = 0, math.floor((to - from) / BAY) do
    if i % 2 == 0 then climb(c, from + i * BAY + 2, 10, GreenhouseWall.HIGH - FOOT - 2, i) end
  end
end

-- A side, seen from above: stone, and the glass with its bars.
local function side(c, x, high, isLeft)
  local top = GreenhouseWall.HIGH
  local near = isLeft and x + GreenhouseWall.SIDE - 8 or x
  c:box(INK, near, top, 8, high - top)
  c:box(STONE[2], near + 1, top, 6, high - top)
  c:box(STONE[1], near + 1, top, 2, high - top)
  c:box(STONE[4], near + 6, top, 1, high - top)
  for y = top + 8, high - 1, 40 do
    c:box(INK, near - 1, y - 1, 10, 7)
    c:box(IRON[1], near, y, 8, 5)
    c:box(IRON[3], near, y + 4, 8, 1)
  end
  for i = 0, 3 do climb(c, near + 4, top + 26 + i * 80, math.min(high - 4, top + 52 + i * 80), i + 3) end
end

function GreenhouseWall.draw(c, wide, high)
  side(c, 0, high, true)
  side(c, wide - GreenhouseWall.SIDE, high, false)
  farEnd(c, wide)
end

return GreenhouseWall
