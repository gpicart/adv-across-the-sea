-- What stands at the back of the frozen lake in Mahogany Town's GYM: blocks
-- of ice, a waterfall that froze as it fell, and crystals (src/IceFloor.lua).
local folder = (...):gsub("[^.]+$", "")
local Pixels = require(folder .. "Pixels")

local IceWall = {}

IceWall.HIGH = 48
local INK = { 41, 66, 115 }
local SNOW = { { 255, 255, 255 }, { 231, 239, 255 }, { 206, 222, 247 }, { 165, 189, 231 } }
local BLOCK = { { 165, 206, 239 }, { 115, 165, 214 }, { 82, 132, 189 }, { 57, 99, 156 }, { 41, 74, 132 } }
local FALL = { { 247, 255, 255 }, { 206, 239, 255 }, { 165, 222, 247 }, { 115, 181, 231 }, { 74, 140, 206 },
  { 49, 107, 173 } }

-- Blocks of ice, darker towards the floor, with the light that goes through.
local function blocks(c, wide)
  for y = 0, IceWall.HIGH - 1 do
    for x = 0, wide - 1 do
      local row = math.floor(y / 12)
      local block = math.floor((x + row % 2 * 13) / 26)
      local at, line = (x + row % 2 * 13) % 26, y % 12
      local deep = Pixels.chance(block, row, 3) < 0.35 and 1 or 0
      local tone = (line == 11 or at == 25) and 5 or (line == 0 or at == 0) and 1
        or (at + line) % 21 < 2 and 2 or 3 + deep
      c:dot(BLOCK[tone], x, y)
    end
  end
end

-- What hangs from the ceiling, under some snow.
local function icicles(c, wide)
  c:box(INK, 0, 0, wide, 1)
  for x = 0, wide - 1 do
    local which = math.floor(x / 9)
    local long = 1 + math.floor(Pixels.chance(which, 2, 3) * 4)
    local across = x % 9
    local spike = across > 6 and 0 or (3.5 - math.abs(across - 3)) * long
    local deep = 4 + math.floor(Pixels.rough(x, 21, 9) * 1.5)
    c:box(SNOW[1], x, 1, 1, deep)
    c:box(SNOW[4], x, 1 + deep, 1, 1)
    for line = 0, math.floor(spike) - 1 do
      c:dot(across < 3 and FALL[1] or across < 5 and FALL[3] or FALL[5], x, 2 + deep + line)
    end
  end
end

local HALF = 34 -- half the width of the fall at its foot

-- Strands that came down side by side and froze, each to a drop of its own.
local function frozenFall(c, middle)
  for x = -HALF, HALF do
    local wave = Pixels.rough(x, 5, 6)
    local strand = math.floor((x + HALF) / 6 + wave * 0.6)
    local across = ((x + HALF) / 6 + wave * 0.6) % 1
    local foot = 45 - math.floor(math.abs(x) / HALF * 6 + Pixels.chance(strand, 1, 6) * 7)
    for y = 0, foot do
      if math.abs(x) <= HALF - 8 + y * 0.18 then
        local band = math.floor((y + Pixels.chance(strand, 4, 2) * 20) / 9)
        local step = Pixels.chance(strand, band, 8) < 0.3 and 1 or 0
        local tone = across < 0.18 and 1 or across < 0.45 and 2 or across < 0.7 and 3 or across < 0.88 and 4 or 6
        c:dot(FALL[math.min(6, tone + step)], middle + x, y)
      end
    end
  end
end

-- Snow heaped at the foot of the wall.
local function drift(c, wide, middle)
  for x = 0, wide - 1 do
    local near = math.max(0, 1 - math.abs(x - middle) / 60)
    local high = 4 + math.floor(Pixels.rough(x, 31, 15) * 2.5 + near * 7)
    c:box(SNOW[1], x, IceWall.HIGH - high, 1, 2)
    c:box(SNOW[2], x, IceWall.HIGH - high + 2, 1, math.max(0, high - 4))
    c:box(SNOW[3], x, IceWall.HIGH - 2, 1, 1)
    c:box(SNOW[4], x, IceWall.HIGH - 1, 1, 1)
  end
end

-- One crystal that leans to a side: its foot, how tall and half how wide.
local function crystal(c, x, y, high, half, lean)
  for line = 0, high - 1 do
    local share = line / high
    local reach = share > 0.65 and half * (1 - share) / 0.35 or half
    local at = x + lean * share
    for i = -math.ceil(reach), math.ceil(reach) do
      local tone = math.abs(i) > reach - 0.5 and 6 or i < -reach * 0.35 and 1 or i < reach * 0.25 and 3 or 4
      c:dot(FALL[tone], at + i, y - line)
    end
  end
end

-- Three of them that grow from one place.
function IceWall.crystals(c, x, y, size)
  crystal(c, x - 4 * size, y - 1, 13 * size, 2.5 * size, -4 * size)
  crystal(c, x + 5 * size, y - 1, 11 * size, 2.5 * size, 4 * size)
  crystal(c, x, y, 20 * size, 3.5 * size, 0)
end

-- `middle`: where the waterfall is.
function IceWall.draw(c, wide, middle)
  blocks(c, wide)
  frozenFall(c, middle)
  icicles(c, wide)
  drift(c, wide, middle)
  for _, away in ipairs({ 58, 122 }) do
    IceWall.crystals(c, middle - away, IceWall.HIGH - 3, 1.3)
    IceWall.crystals(c, middle + away, IceWall.HIGH - 3, 1.3)
  end
end

return IceWall
