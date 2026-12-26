-- The top of the TIN TOWER: a walk of boards along the ridge of its last
-- roof, whose golden tiles go down to both sides, over the clouds.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local TinRoof = {}

local INK, CELL = Parts.INK, 16
local WIDE, HIGH, FIRST, LAST = 22, 19, 5, 13 -- cells: the picture, and the rows of the walk
local WALK, EDGE = 160, 288 -- pixels: the left of the walk, and where the tiles end
local MIDDLE, HALF = 176, 16
local SLOPE = 104 -- pixels of tiles at each side
local GOLD = { { 255, 239, 148 }, { 239, 198, 82 }, { 206, 148, 57 }, { 156, 99, 49 }, { 99, 66, 57 } }
local WOOD = { { 255, 231, 173 }, { 239, 189, 115 }, { 206, 140, 74 }, { 148, 90, 57 } }
local RED = { { 255, 148, 123 }, { 222, 66, 57 }, { 165, 33, 49 } }
local SKY = { { 90, 156, 222 }, { 115, 181, 239 }, { 148, 206, 247 }, { 189, 231, 255 } }
local CLOUD = { { 255, 255, 255 }, { 222, 239, 255 }, { 181, 214, 247 } }

-- Round heads in rows, white above and blue below.
local CLOUDS = { { 14, 40, 26 }, { 40, 52, 20 }, { 338, 28, 24 }, { 316, 44, 16 }, { 8, 150, 22 }, { 344, 140, 26 },
  { 322, 156, 17 }, { 30, 164, 15 }, { 12, 250, 24 }, { 340, 246, 28 }, { 36, 262, 18 }, { 312, 264, 18 } }

local function cloud(c, x, y, size)
  for line = -size, math.floor(size * 0.4) do
    for column = -size, size do
      local far = math.sqrt(column * column + line * line * 1.7) / size
      if far <= 1 then
        c:dot(Pixels.tone(CLOUD, line / size * 0.9 + 0.45 + far * 0.1, x + column, y + line, 0.5), x + column, y + line)
      end
    end
  end
end

local function sky(c)
  for y = 0, HIGH * CELL - 1 do
    for x = 0, WIDE * CELL - 1 do c:dot(Pixels.tone(SKY, y / (HIGH * CELL), x, y, 0.4), x, y) end
  end
  for _, at in ipairs(CLOUDS) do cloud(c, at[1], at[2], at[3]) end
end

-- One of the round tiles: they lie in rows that go down from the ridge.
local function tile(far, y, lit)
  local row, across = (y + math.floor(far * 0.35)) % 12, far % 13
  if row == 0 or across == 0 then return GOLD[5] end
  local tone = row < 3 and 1 or row < 7 and 2 or row < 10 and 3 or 4
  if across > 9 then tone = tone + 1 end
  return GOLD[math.min(5, tone + (lit and 0 or 1))]
end

local function slopes(c)
  for far = 0, SLOPE - 1 do
    -- The eaves turn up at the corners.
    local below = EDGE - 14 + math.floor((far / SLOPE) ^ 3 * -26)
    for y = 0, below do
      c:dot(tile(far, y, true), MIDDLE - HALF - 1 - far, y)
      c:dot(tile(far, y, false), MIDDLE + HALF + far, y)
    end
    for i = 1, 6 do
      local tone = i == 1 and INK or i < 4 and RED[2] or i < 6 and RED[3] or INK
      c:dot(tone, MIDDLE - HALF - 1 - far, below + i)
      c:dot(tone, MIDDLE + HALF + far, below + i)
    end
  end
  for y = 0, EDGE - 40 do
    for i, tone in ipairs({ RED[1], RED[2], RED[3], INK }) do
      c:dot(tone, MIDDLE - HALF - SLOPE + 3 - i, y)
      c:dot(tone, MIDDLE + HALF + SLOPE - 4 + i, y)
    end
  end
end

-- The ridge where nobody walks: a round beam with rings of gold.
local function ridge(c, from, to)
  for y = from, to do
    for x = 0, 31 do
      local tone = x == 0 or x == 31 or x == 15 or x == 16
      local part = x % 16
      c:dot(tone and INK or RED[part < 5 and 1 or part < 11 and 2 or 3], WALK + x, y)
    end
  end
  for y = from + 4, to - 3, 24 do
    c:box(INK, WALK, y - 1, 32, 6)
    c:box(GOLD[2], WALK + 1, y, 30, 4)
    c:box(GOLD[1], WALK + 1, y, 30, 1)
    c:box(GOLD[4], WALK + 1, y + 3, 30, 1)
  end
end

local function walk(c)
  local top, below = FIRST * CELL, (LAST + 1) * CELL
  c:box(WOOD[2], WALK, top, 32, below - top)
  for y = top, below - 1, 8 do
    c:box(WOOD[1], WALK, y, 32, 1)
    c:box(WOOD[3], WALK, y + 6, 32, 1)
    c:box(WOOD[4], WALK, y + 7, 32, 1)
    c:box(WOOD[3], WALK + (y / 8 % 3) * 9 + 5, y + 1, 1, 6)
  end
  for _, x in ipairs({ WALK - 3, WALK + 32 }) do
    c:box(INK, x - 1, top - 2, 5, below - top + 4)
    c:box(GOLD[2], x, top - 1, 3, below - top + 2)
    c:box(GOLD[1], x, top - 1, 1, below - top + 2)
  end
end

local function draw()
  return Picture.draw(WIDE * CELL, HIGH * CELL, function(c)
    sky(c)
    slopes(c)
    ridge(c, 0, FIRST * CELL - 1)
    ridge(c, (LAST + 1) * CELL, EDGE - 8)
    c:box(INK, WALK, EDGE - 8, 32, 1)
    walk(c)
  end)
end

local function solid()
  local out = {}
  for y = 0, HIGH - 1 do
    local isWalk = y >= FIRST and y <= LAST
    out[y + 1] = ("#"):rep(WALK / CELL) .. (isWalk and ".." or "##") .. ("#"):rep(WIDE - WALK / CELL - 2)
  end
  return out
end

TinRoof.WIDE, TinRoof.HIGH = WIDE, HIGH - 1 -- a room has a row more, below

function TinRoof.add(pieces)
  pieces.tinRoof = { draw = draw, high = HIGH, flat = true, solid = solid() }
  return pieces
end

return TinRoof
