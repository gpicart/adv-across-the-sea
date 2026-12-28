-- What lies on the ground of the National Park: the pool around its fountain,
-- with a rim of stone and water that shines, and the ball of coloured slabs in
-- its square.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

-- `FRAMES`: pictures of the water, as many as the fountain has.
local ParkFloor = { FRAMES = 8 }

local CELL = 16
local STONE = { { 239, 247, 255 }, { 206, 214, 231 }, { 173, 181, 206 }, { 132, 140, 173 } }
local WATER = { { 165, 214, 255 }, { 123, 189, 239 }, { 99, 165, 222 }, { 82, 148, 214 }, { 66, 123, 189 } }
local LEAF, LILY = { { 123, 206, 115 }, { 74, 165, 90 }, { 41, 115, 82 } }, { { 255, 239, 247 }, { 247, 156, 189 } }

-- The water by rows of cells: how many of its fifteen there are on each side
-- without it.
ParkFloor.SHORE = { 4, 4, 2, 2, 0, 0, 0, 2, 2, 4, 4 }
local SHORE, COLUMNS = ParkFloor.SHORE, 15
local RIM, WALL, SHADE = 5, 5, 3 -- pixels: the stone, its inner face, and its shadow on the water
local MIDDLE = { x = 119.5, y = 96 } -- of the fountain's basin
local WAVE, FLAT = 24, 0.55 -- pixels between two waves, and how high they are seen

-- Lily pads, in the pool's corners: x, y, and whether one has its flower.
local PADS = { { 76, 28 }, { 88, 36, true }, { 161, 26, true }, { 152, 36 }, { 45, 58, true }, { 197, 62 },
  { 46, 122 }, { 58, 130, true }, { 194, 124, true }, { 80, 158, true }, { 92, 164 }, { 166, 160 } }

local function isWater(x, y)
  local row = SHORE[math.floor(y / CELL) + 1]
  if x < 0 or y < 0 or not row then return false end
  local column = math.floor(x / CELL)
  return column >= row and column < COLUMNS - row
end

-- How far the ground is from a pixel of the pool in a direction, up to `most`.
local function reach(x, y, dx, dy, most)
  for step = 1, most do
    if not isWater(x + dx * step, y + dy * step) then return step end
  end
  return most + 1
end

local function nearest(x, y)
  local far = RIM + 1
  for dx = -1, 1 do
    for dy = -1, 1 do
      if dx ~= 0 or dy ~= 0 then far = math.min(far, reach(x, y, dx, dy, RIM)) end
    end
  end
  return far
end

-- A pixel of the rim, `far` from the ground: joints between its stones, and a
-- line at both edges.
local function rimTone(x, y, far)
  if far == 1 then return STONE[3] elseif far == RIM then return STONE[4] end
  local isAcross = reach(x, y, 0, -1, RIM) <= RIM or reach(x, y, 0, 1, RIM) <= RIM
  if (isAcross and x or y) % CELL == 7 then return STONE[3] end
  return far == 2 and STONE[1] or STONE[2]
end

-- How far below the rim a pixel is, up to `most`.
local function belowRim(x, y, most)
  for step = 1, most do
    if not isWater(x, y - step) or nearest(x, y - step) <= RIM then return step end
  end
  return most + 1
end

-- The water at rest, or nil where there is something else: what the picture
-- has under its waves.
local function edgeTone(x, y)
  local far = nearest(x, y)
  if far <= RIM then return rimTone(x, y, far) end
  local up = belowRim(x, y, WALL + SHADE)
  if up <= WALL then return up == WALL and WATER[5] or x % 8 == 3 and STONE[4] or STONE[3] end
  if up <= WALL + SHADE or reach(x, y, -1, 0, RIM + SHADE) <= RIM + SHADE then return WATER[4] end
end

-- The waves that go out from the fountain, broken in pieces, weaker the
-- further they are.
local function waveTone(x, y, turn)
  local dx, dy = x - MIDDLE.x, (y - MIDDLE.y) / FLAT
  local far = math.sqrt(dx * dx + dy * dy)
  local at = (far - turn * WAVE) % WAVE
  if at > 2 then return WATER[3] end
  local piece = math.floor((math.atan2(dy, dx) + math.pi) * 9)
  local isSeen = Pixels.chance(piece, 0, 5) > 0.35 + far / 260
  return isSeen and (far < 60 and WATER[1] or WATER[2]) or WATER[3]
end

local function pad(c, x, y, hasFlower)
  c:box(WATER[4], x - 3, y + 3, 9, 1)
  c:box(LEAF[3], x - 4, y, 9, 3)
  c:box(LEAF[3], x - 3, y - 1, 7, 5)
  c:box(LEAF[2], x - 3, y, 7, 3)
  c:box(LEAF[1], x - 2, y, 4, 1)
  c:box(WATER[3], x + 2, y - 1, 3, 1)
  c:dot(LEAF[3], x + 1, y + 1)
  if not hasFlower then return end
  c:box(LILY[2], x - 2, y - 1, 5, 2)
  c:box(LILY[1], x - 1, y - 2, 3, 2)
  c:dot(LILY[2], x, y - 1)
end

local still -- what does not move of the pool, by pixel, once it is known

local function edges()
  if still then return still end
  still = {}
  for y = 0, #SHORE * CELL - 1 do
    for x = 0, COLUMNS * CELL - 1 do
      still[y * COLUMNS * CELL + x] = isWater(x, y) and (edgeTone(x, y) or "water") or nil
    end
  end
  return still
end

-- `frame`: which of its pictures, from 0.
function ParkFloor.pool(_, frame)
  local width, turn = COLUMNS * CELL, (frame or 0) / ParkFloor.FRAMES
  return Picture.draw(width, #SHORE * CELL, function(c)
    for at, tone in pairs(edges()) do
      local x, y = at % width, math.floor(at / width)
      c:dot(tone == "water" and waveTone(x, y, turn) or tone, x, y)
    end
    for _, row in ipairs(PADS) do pad(c, unpack(row)) end
  end)
end

local BALL = { size = 80, half = 37, ring = 4, button = 11 }
local ROSE = { { 222, 165, 173 }, { 206, 148, 160 } }
local PALE = { { 231, 239, 239 }, { 214, 222, 231 } }
local BAND = { { 156, 165, 189 }, { 140, 148, 173 } }

-- A slab of the ball: two tones in a pattern of bricks, and a joint.
local function slab(tones, x, y)
  local row = math.floor(y / 8)
  local column = math.floor((x + row % 2 * 8) / CELL)
  if y % 8 == 7 or (x + row % 2 * 8) % CELL == 15 then return tones[2] end
  return Pixels.chance(column, row, 9) > 0.7 and tones[2] or tones[1]
end

-- The ball in the middle of the square, in slabs of three colours.
function ParkFloor.emblem()
  local middle = (BALL.size - 1) / 2
  return Picture.draw(BALL.size, BALL.size, function(c)
    for y = 0, BALL.size - 1 do
      for x = 0, BALL.size - 1 do
        local far, up = math.sqrt((x - middle) ^ 2 + (y - middle) ^ 2), y - middle
        local isBand = far > BALL.half - BALL.ring or math.abs(up) < 2.6 and far > BALL.button or
          far > BALL.button - 4 and far <= BALL.button
        local tones = isBand and BAND or far > BALL.button and up < 0 and ROSE or PALE
        if far <= BALL.half then c:dot(slab(tones, x, y), x, y) end
      end
    end
  end)
end

return ParkFloor
