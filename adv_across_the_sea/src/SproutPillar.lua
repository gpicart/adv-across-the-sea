-- What we draw for the inside of SPROUT TOWER: the pillar that holds it up,
-- which sways and never breaks, and the steps in a wall.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local SproutPillar = {}

local INK, WHITE = Parts.INK, Parts.WHITE
local BARK = { { 239, 206, 140 }, { 222, 181, 107 }, { 189, 140, 82 }, { 148, 99, 66 }, { 107, 66, 58 } }
local ROPE = { { 255, 247, 206 }, { 222, 197, 140 }, { 165, 132, 90 } }
local LEAF = { { 173, 230, 123 }, { 99, 181, 82 }, { 58, 123, 66 } }
local SHADOW = { 181, 173, 107 }
local TREADS = { { 247, 222, 165 }, { 230, 197, 132 }, { 206, 165, 107 }, { 173, 132, 82 }, { 132, 99, 66 },
  { 90, 66, 58 } }
local WIDE, LEFT, THICK = 64, 20, 24 -- pixels
local STONE, STONE_WIDE = 16, 32
local HIGH, TOP = 176, 80 -- on the floors it goes through, and on the last one

-- It bends from its foot as a stalk in the wind, to one side and the other:
-- how many pixels its highest line goes, and in how many pictures.
local BEND, TOP_BEND = 8, 4
SproutPillar.FRAMES = 16

-- How the light falls on the wood, from side to side.
local function barkTone(column)
  if column == 0 or column == THICK - 1 then return INK end
  if column < 3 then return BARK[2] elseif column < 8 then return BARK[1] elseif column < 13 then return BARK[2] end
  return column < 18 and BARK[3] or BARK[4]
end

local function trunk(c, high, from)
  for column = 0, THICK - 1 do
    for line = from, high - 9 do
      -- The grain: short strokes that go up, each column with its own.
      local grain = Pixels.chance(column, math.floor((line + column * 7) / 11), 5) > 0.86
      local edge = column < 3 or column > THICK - 4
      c:dot(grain and not edge and BARK[column < 13 and 3 or 5] or barkTone(column), LEFT + column, line)
    end
  end
end

-- A thick rope around it, with folded papers that hang.
local function rope(c, y)
  for column = -2, THICK + 1 do
    local sag = math.floor(2.5 - math.abs(column - THICK / 2 + 0.5) / 5)
    for line = 0, 6 do
      local twist = (column + line) % 6
      local tone = twist == 0 and ROPE[3] or twist < 3 and ROPE[1] or ROPE[2]
      if line == 0 or line == 6 or column == -2 or column == THICK + 1 then tone = INK end
      c:dot(tone, LEFT + column, y + sag + line)
    end
  end
  for _, column in ipairs({ 2, 15 }) do
    for fold = 0, 2 do
      c:box(INK, LEFT + column + fold % 2 * 2 - 1, y + 9 + fold * 4, 6, 5)
      c:box(WHITE, LEFT + column + fold % 2 * 2, y + 9 + fold * 4, 4, 4)
    end
  end
end

-- Leaves at its foot, as those of a BELLSPROUT.
local function leaf(c, x, y, way)
  for i = 0, 10 do
    local thick = i < 2 and 2 or i < 7 and 6 or 11 - i
    local up = math.floor(i / 2)
    c:box(INK, x + i * way, y - up - 1, 1, thick + 2)
    c:box(LEAF[2], x + i * way, y - up, 1, thick)
    c:dot(LEAF[1], x + i * way, y - up)
    c:dot(LEAF[3], x + i * way, y - up + thick - 1)
  end
end

local function stone(c, high)
  c:box(SHADOW, STONE + 3, high - 5, 29, 5)
  c:box(INK, STONE, high - 14, STONE_WIDE, 11)
  c:box({ 206, 214, 222 }, STONE + 1, high - 13, STONE_WIDE - 2, 4)
  c:box({ 247, 247, 255 }, STONE + 1, high - 13, STONE_WIDE - 2, 1)
  c:box({ 148, 156, 173 }, STONE + 1, high - 9, STONE_WIDE - 2, 5)
  for x = 10, 22, 12 do c:box({ 99, 107, 132 }, STONE + x, high - 9, 1, 5) end
end

-- Where it ends: the rings of the wood, seen from above.
local RINGS = { INK, BARK[3], BARK[1], BARK[2], BARK[1], BARK[3] }

local function rings(c)
  local middle, deep = THICK / 2, 6
  for y = 0, 2 * deep - 1 do
    for column = 0, THICK - 1 do
      local across, down = (column + 0.5 - middle) / middle, (y + 0.5 - deep) / deep
      local far = across * across + down * down
      if far <= 1 then c:dot(RINGS[math.floor((1 - math.sqrt(far)) * 6.5) + 1] or BARK[4], LEFT + column, y) end
    end
  end
end

-- A canvas whose lines are moved to a side, more the higher they are.
local function bent(c, high, bend)
  local foot, own = high - 14, {}
  local function aside(y)
    local up = math.max(0, foot - y) / foot
    return math.floor(bend * up ^ 1.2 + 0.5)
  end
  function own.dot(_, rgb, x, y) c:dot(rgb, x + aside(y), y) end
  function own.box(_, rgb, x, y, w, h)
    for line = y, y + h - 1 do c:box(rgb, x + aside(line), line, w, 1) end
  end
  return own
end

-- `frame`: which of its pictures, from 0, when it stands straight.
local function standing(high, ropeAt, most, frame, after)
  local bend = most * math.sin(2 * math.pi * (frame or 0) / SproutPillar.FRAMES)
  return Picture.draw(WIDE, high, function(c)
    local swaying = bent(c, high, bend)
    trunk(swaying, high, after and 6 or 0)
    stone(c, high)
    rope(swaying, ropeAt)
    leaf(c, LEFT + 3, high - 20, -1)
    leaf(c, LEFT + 20, high - 20, 1)
    if after then after(swaying) end
  end)
end

function SproutPillar.pillar(frame) return standing(HIGH, 104, BEND, frame) end

function SproutPillar.top(frame) return standing(TOP, 20, TOP_BEND, frame, rings) end

-- An opening in the wall two cells high, with steps that go up into the light.
local function steps(tones)
  return Picture.draw(32, 32, function(c)
    c:box(INK, 0, 2, 32, 30)
    c:box(BARK[4], 1, 3, 30, 29)
    c:box(BARK[2], 1, 3, 30, 1)
    c:box(INK, 3, 6, 26, 26)
    for i = 0, 5 do
      local tone = tones[i + 1]
      c:box(tone, 4 + math.max(0, 2 - i), 7 + i * 4, 24 - 2 * math.max(0, 2 - i), 4)
      c:box(TREADS[5], 4 + math.max(0, 2 - i), 10 + i * 4, 24 - 2 * math.max(0, 2 - i), 1)
    end
  end)
end

function SproutPillar.stepsUp()
  return steps({ TREADS[4], TREADS[3], TREADS[3], TREADS[2], TREADS[2], TREADS[1] })
end

return SproutPillar
