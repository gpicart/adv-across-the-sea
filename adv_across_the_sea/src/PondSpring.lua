-- The spring in Ecruteak City's pond: water that comes out between two mossy
-- rocks, fills a hollow in a third one and falls from it.  And the pond's
-- water, with the rings it makes, some lilies and two fish.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local PondSpring = { FRAMES = 32 } -- its pictures, one after another and again

local INK, WHITE = Parts.INK, Parts.WHITE
local STONE = { { 222, 222, 214 }, { 181, 181, 181 }, { 140, 140, 156 }, { 107, 107, 132 } }
local MOSS = { { 165, 214, 107 }, { 107, 173, 82 }, { 66, 123, 74 } }
local WATER = { { 222, 247, 255 }, { 173, 222, 255 }, { 123, 189, 239 }, { 99, 165, 222 }, { 74, 132, 198 } }
local LEAF = { { 123, 206, 115 }, { 74, 165, 90 }, { 41, 115, 82 } }
local LILY = { { 255, 239, 247 }, { 247, 156, 189 } }
local SCALE = { { 247, 132, 74 }, { 206, 82, 57 } }

local WIDTH, HEIGHT, MIDDLE = 64, 48, 32
local TURNS = 4 -- of what is quick, while the fish go round once
local DASH, SPEED = 16, 2 -- pixels between two lights of what falls, and how many it goes in a picture

-- The rocks, from the back to the front: the middle of each, half its width
-- and half its height, and the line where the water hides it.  `faces` are its
-- flat sides: where each is, from -1 to 1, and its tone.
local BACK = {
  { x = 25, y = 22, wide = 14, high = 18, foot = 36,
    faces = { { -0.5, -0.7, 1 }, { -0.7, 0.1, 2 }, { 0, -0.2, 2 },
      { 0.5, -0.5, 3 }, { -0.2, 0.7, 3 }, { 0.6, 0.4, 4 } } },
  { x = 42, y = 26, wide = 12, high = 14, foot = 37,
    faces = { { -0.3, -0.7, 1 }, { 0.2, -0.2, 2 }, { -0.6, 0.2, 3 }, { 0.7, -0.1, 3 }, { 0.4, 0.6, 4 } } },
}
local FRONT = {
  { x = 11, y = 34, wide = 9, high = 8, foot = 40,
    faces = { { -0.4, -0.6, 1 }, { 0.1, 0, 2 }, { 0.7, 0, 3 }, { 0, 0.8, 4 } } },
  { x = 53, y = 36, wide = 8, high = 7, foot = 41,
    faces = { { -0.4, -0.6, 1 }, { 0.1, 0.1, 2 }, { 0.7, 0.2, 4 }, { -0.3, 0.8, 3 } } },
  { x = MIDDLE, y = 33, wide = 14, high = 9, foot = 40,
    faces = { { -0.7, -0.2, 1 }, { -0.5, 0.6, 2 }, { 0, 0, 3 }, { 0.6, 0.1, 3 }, { 0.8, 0.6, 4 } } },
}
local HOLLOW = { y = 28, wide = 11, high = 3 } -- that the water fills
-- What falls: its first line and its last, and half its width at each.
local UPPER = { top = 9, foot = 28, from = 2, to = 4 }
local LOWER = { top = 30, foot = 41, from = 7, to = 9 }

local function round(value) return math.floor(value + 0.5) end

-- How far from the middle of a rock a pixel is, 1 at its edge: squarer than an
-- ellipse.
local function depth(rock, x, y)
  local dx, dy = math.abs(x - rock.x) / rock.wide, math.abs(y - rock.y) / rock.high
  return (dx ^ 2.4 + dy ^ 2.4) ^ (1 / 2.4)
end

local function isRock(rock, x, y) return y <= rock.foot and depth(rock, x, y) < 0.98 end

-- The nearest of its flat sides, and how much nearer it is than the next one.
local function faceAt(rock, x, y)
  local first, second, tone = math.huge, math.huge, nil
  for _, face in ipairs(rock.faces) do
    local far = math.sqrt(((x - rock.x) / rock.wide - face[1]) ^ 2 + ((y - rock.y) / rock.high - face[2]) ^ 2)
    if far < first then first, second, tone = far, first, face[3] elseif far < second then second = far end
  end
  return tone, second - first
end

-- How thick the moss is on top of a rock at a column.
local function mossOn(rock, x) return 3 + round(1.5 * math.sin(x * 0.9 + rock.x) + (rock.x - x) / rock.wide * 1.5) end

local function rockTone(rock, x, y)
  if not (isRock(rock, x - 1, y) and isRock(rock, x + 1, y) and isRock(rock, x, y - 1)) then return INK end
  local up = 1
  while up < 8 and isRock(rock, x, y - up) do up = up + 1 end
  local moss = mossOn(rock, x)
  if up <= moss then return MOSS[up == moss and 3 or up <= 2 and x <= rock.x and 1 or 2] end
  local tone, edge = faceAt(rock, x, y)
  if y >= rock.foot - 1 then return STONE[4] end
  return edge < 0.07 and STONE[math.min(4, tone + 1)] or STONE[tone]
end

local function rocks(c, list)
  for _, rock in ipairs(list) do
    for y = rock.y - rock.high, rock.foot do
      for x = rock.x - rock.wide, rock.x + rock.wide do
        if isRock(rock, x, y) then c:dot(rockTone(rock, x, y), x, y) end
      end
    end
  end
end

-- The threads of what falls: each has its lights at another height.
local function fall(c, water, frame)
  for y = water.top, water.foot do
    local down = (y - water.top) / (water.foot - water.top)
    local half = round(water.from + (water.to - water.from) * down)
    for column = -half, half - 1 do
      local beat = (y - frame * SPEED + math.floor(Pixels.chance(column, water.top, 3) * DASH)) % DASH
      local tone = beat < 4 and WHITE or beat < 9 and WATER[1] or WATER[2]
      if column == -half or column == half - 1 then tone = beat < 9 and WATER[2] or WATER[3] end
      c:dot(tone, MIDDLE + column, y)
    end
  end
end

local function hollow(c, turn)
  for y = -HOLLOW.high, HOLLOW.high do
    for x = -HOLLOW.wide, HOLLOW.wide - 1 do
      local far = math.sqrt(((x + 0.5) / HOLLOW.wide) ^ 2 + (y / HOLLOW.high) ^ 2)
      local wave = math.abs(far - (turn * TURNS) % 1) < 0.14
      local tone = far > 0.85 and (y < 0 and WATER[5] or WATER[3]) or wave and WATER[1] or WATER[2]
      if far <= 1.05 then c:dot(tone, MIDDLE + x, HOLLOW.y + y) end
    end
  end
end

-- Foam that boils where water falls on water, `half` to each side.
local function foam(c, y, half, frame)
  for column = -half, half - 1 do
    local boil = Pixels.chance(math.floor(column / 2), math.floor(frame / 2) % 4, 7)
    local up = boil > 0.6 and 2 or 1
    local isEnd = column < 2 - half or column > half - 3
    c:box(WHITE, MIDDLE + column, y - (isEnd and 0 or up), 1, isEnd and 1 or up + 1)
    if boil > 0.3 then c:dot(WATER[1], MIDDLE + column, y + 1) end
  end
end

-- Drops that jump out of the foam to both sides.
local function drops(c, y, half, frame)
  for number = 0, 5 do
    local age = (frame / PondSpring.FRAMES * TURNS + number * 0.37) % 1
    local side = number % 2 == 0 and -1 or 1
    local x = MIDDLE + side * (half - 1 + age * (3 + number % 3))
    c:dot(WHITE, round(x), round(y - (5 + number % 3) * 4 * age * (1 - age)))
  end
end

-- `frame`: which of its pictures, from 0.
function PondSpring.rocks(_, frame)
  frame = frame or 0
  return Picture.draw(WIDTH, HEIGHT, function(c)
    rocks(c, BACK)
    fall(c, UPPER, frame)
    rocks(c, FRONT)
    hollow(c, frame / PondSpring.FRAMES)
    fall(c, { top = HOLLOW.y - 8, foot = HOLLOW.y - 1, from = 3, to = 4 }, frame)
    foam(c, HOLLOW.y, 5, frame)
    fall(c, LOWER, frame)
    foam(c, LOWER.foot, LOWER.to + 2, frame)
    drops(c, LOWER.foot, LOWER.to + 2, frame)
  end)
end

-- The pond, 8 cells by 3 without two at its lower left: where its water is
-- neither shore nor shade, { left, top, right, bottom }.
local OPEN = { { 8, 8, 119, 30 }, { 40, 31, 119, 46 } }
local FALLS = { x = 79.5, y = 28 } -- where the spring's water comes to it
local WAVE, LOW = 20, 0.5 -- pixels between two rings, and how high they are seen

-- Lilies: x, y, and whether one has its flower.
local PADS = { { 17, 14 }, { 27, 11, true }, { 115, 36, true }, { 106, 41 }, { 49, 41, true } }
-- Fish: where the middle of each path is, how long it is, and where it begins.
local FISH = { { x = 33, y = 23, far = 13, at = 0 }, { x = 73, y = 41, far = 13, at = 0.45 } }

local function isOpen(x, y)
  for _, box in ipairs(OPEN) do
    if x >= box[1] and x <= box[3] and y >= box[2] and y <= box[4] then return true end
  end
  return false
end

-- The rings, in pieces, weaker the further they are; nil between them.
local function ringTone(x, y, turn)
  local dx, dy = x - FALLS.x, (y - FALLS.y) / LOW
  local far = math.sqrt(dx * dx + dy * dy)
  if (far - turn * 2 * WAVE) % WAVE > 1.6 or far > 78 then return nil end
  local piece = math.floor((math.atan2(dy, dx) + math.pi) * 8)
  if Pixels.chance(piece, 0, 5) < 0.2 + far / 130 then return nil end
  return far < 34 and WATER[2] or WATER[3]
end

local function pad(c, x, y, hasFlower)
  c:box(WATER[5], x - 3, y + 3, 8, 1)
  c:box(LEAF[3], x - 4, y, 9, 3)
  c:box(LEAF[3], x - 3, y - 1, 7, 5)
  c:box(LEAF[2], x - 3, y, 7, 3)
  c:box(LEAF[1], x - 2, y, 4, 1)
  c:box(WATER[4], x + 2, y - 1, 3, 1)
  c:dot(LEAF[3], x + 1, y + 1)
  if not hasFlower then return end
  c:box(LILY[2], x - 2, y - 1, 5, 2)
  c:box(LILY[1], x - 1, y - 2, 3, 2)
  c:dot(LILY[2], x, y - 1)
end

-- A fish seen from above, that goes round a long ring under the water.
local function fish(c, path, turn)
  local angle = (turn + path.at) * 2 * math.pi
  for part = 0, 8 do
    local behind = angle - part * 0.1
    local x, y = path.x + math.cos(behind) * path.far, path.y + math.sin(behind) * path.far * 0.3
    local tone = part == 3 and WHITE or part > 6 and SCALE[2] or SCALE[1]
    local size = (part == 0 or part > 5) and 1 or 2
    c:box(WATER[5], round(x) + 1, round(y) + 2, size, 1)
    c:box(tone, round(x), round(y), size, size)
  end
end

-- What is on the pond, and under it, as `rocks`; see-through elsewhere.
function PondSpring.water(_, frame)
  local turn = (frame or 0) / PondSpring.FRAMES
  return Picture.draw(128, 48, function(c)
    for y = 0, 47 do
      for x = 0, 127 do
        if isOpen(x, y) then c:dot(ringTone(x, y, turn), x, y) end
      end
    end
    for _, path in ipairs(FISH) do fish(c, path, turn) end
    for _, row in ipairs(PADS) do pad(c, unpack(row)) end
  end)
end

return PondSpring
