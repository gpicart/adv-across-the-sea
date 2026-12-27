-- What we draw for the inside of SPROUT TOWER: the pillar that holds it up, a
-- great beam with iron bands that goes down into a hole in the floor and
-- moves in it a little, and the steps in a wall.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local SproutPillar = {}

local INK = Parts.INK
local BARK = { { 239, 206, 140 }, { 222, 181, 107 }, { 189, 140, 82 }, { 148, 99, 66 }, { 107, 66, 58 } }
local TREADS = { { 247, 222, 165 }, { 230, 197, 132 }, { 206, 165, 107 }, { 173, 132, 82 }, { 132, 99, 66 },
  { 90, 66, 58 } }
-- The beam's wood, from the light down into the hole.
local WOOD = { { 222, 148, 90 }, { 206, 123, 66 }, { 181, 99, 58 }, { 148, 74, 49 }, { 115, 58, 41 }, { 82, 41, 33 },
  { 58, 25, 33 } }
local IRON = { { 222, 230, 239 }, { 148, 156, 181 }, { 99, 107, 132 }, { 74, 74, 99 }, { 49, 49, 66 } }
local DARK = { { 82, 58, 58 }, { 49, 33, 49 }, { 25, 16, 33 }, { 16, 8, 25 } }

local WIDE, LEFT, THICK = 64, 19, 26 -- pixels
local HOLE = { x = 12, y = 3, w = 40, h = 44, rim = 4 }
local HOLE_HIGH = 48
local HIGH, TOP = 176, 80 -- on the floors it goes through, and on the last one
local SIDE = 3 -- of the beam, seen at its left

-- All of it goes to one side and the other: how many pixels, and in how many
-- pictures.
local AWAY = 2
SproutPillar.FRAMES = 16

-- How dark the wood is at a line, from 0 to 1: the light does not get into
-- the hole.
local function gloom(line, foot)
  local up = foot - line
  return up < 34 and 0.94 - up / 34 * 0.36 or math.max(0.2, 0.58 - (up - 34) / (foot - 50) * 0.38)
end

-- One tone gives way to the next along the grain, not at the same line in
-- every column.
local function woodTone(dark, column)
  local at = math.floor((dark + (Pixels.chance(math.floor(column / 2), 3, 8) - 0.5) * 0.1) * #WOOD) + 1
  return WOOD[math.max(1, math.min(#WOOD, at))]
end

-- The grain: long strokes that wave a little and end here and there.
local VEINS = { 7, 12, 17, 21 }

local function isVein(column, line)
  for i, at in ipairs(VEINS) do
    local wave = math.floor(at + Pixels.rough(line, i, 34) * 1.6 + 0.5)
    local isThere = Pixels.rough(line, i + 9, 26) > -0.25
    if isThere and (column == wave or i % 2 == 0 and column == wave + 1) then return true end
  end
  return false
end

local function wood(column, line, foot)
  if column == 0 or column == THICK - 1 then return INK end
  local dark = gloom(line, foot)
  if column < SIDE then return woodTone(dark + 0.3, column) end
  if column == SIDE then dark = dark - 0.14 elseif column > THICK - 5 then dark = dark + 0.12 end
  if isVein(column, line) then dark = dark + 0.15 end
  return woodTone(dark, column)
end

local function trunk(c, from, foot)
  for line = from, foot do
    for column = 0, THICK - 1 do c:dot(wood(column, line, foot), LEFT + column, line) end
  end
end

-- An iron band around it, with three great nails.
local function band(c, y)
  local left, wide = LEFT - 1, THICK + 2
  c:box(INK, left, y, wide, 11)
  c:box(IRON[4], left + 1, y + 1, wide - 2, 9)
  c:box(IRON[3], left + SIDE + 1, y + 1, wide - SIDE - 2, 1)
  c:box(IRON[5], left + 1, y + 1, SIDE - 1, 9)
  c:box(IRON[5], left + 1, y + 9, wide - 2, 1)
  for nail = 0, 2 do
    local x = left + 6 + nail * 7
    c:box(IRON[5], x + 1, y + 4, 4, 4)
    c:box(IRON[3], x + 1, y + 3, 3, 4)
    c:box(IRON[3], x, y + 4, 5, 2)
    c:box(IRON[2], x + 1, y + 3, 2, 3)
    c:dot(IRON[1], x + 1, y + 4)
  end
end

-- Where it ends: the cut wood, seen from above.
local CUT = 9

local function cut(c)
  c:box(INK, LEFT, 0, THICK, CUT + 1)
  c:box(BARK[2], LEFT + 1, 1, THICK - 2, CUT - 1)
  c:box(BARK[1], LEFT + 1, 1, THICK - 2, 1)
  for i, tone in ipairs({ BARK[3], BARK[4] }) do
    local x, y = LEFT + 1 + i * 3, 1 + i
    c:box(tone, x, y, THICK - 2 - i * 6, CUT - 1 - i * 2)
    c:box(BARK[2], x + 1, y + 1, THICK - 4 - i * 6, CUT - 3 - i * 2)
  end
end

-- The canvas, with all that is drawn on it some pixels to a side.
local function aside(c, away)
  local own = {}
  function own.dot(_, rgb, x, y) c:dot(rgb, x + away, y) end
  function own.box(_, rgb, x, y, w, h) c:box(rgb, x + away, y, w, h) end
  return own
end

-- `frame`: which of its pictures, from 0, when it stands in the middle.
local function standing(high, bands, frame, isCut)
  local away = math.floor(AWAY * math.sin(2 * math.pi * (frame or 0) / SproutPillar.FRAMES) + 0.5)
  local foot = high - HOLE_HIGH + HOLE.y + HOLE.h - HOLE.rim - 1
  return Picture.draw(WIDE, high, function(c)
    local moved = aside(c, away)
    trunk(moved, isCut and CUT or 0, foot)
    if isCut then cut(moved) end
    for _, y in ipairs(bands) do band(moved, y) end
  end)
end

function SproutPillar.pillar(frame) return standing(HIGH, { 0, 58, 116 }, frame) end

function SproutPillar.top(frame) return standing(TOP, { 20 }, frame, true) end

-- The hole it goes down into, with its wooden rim.
function SproutPillar.hole()
  return Picture.draw(WIDE, HOLE_HIGH, function(c)
    local x, y, w, h, rim = HOLE.x, HOLE.y, HOLE.w, HOLE.h, HOLE.rim
    c:box(INK, x, y, w, h)
    c:box(BARK[3], x + 1, y + 1, w - 2, h - 2)
    c:box(BARK[1], x + 1, y + 1, w - 2, 1)
    c:box(BARK[2], x + 1, y + 2, 1, h - 3)
    c:box(BARK[4], x + 1, y + h - 2, w - 2, 1)
    c:box(INK, x + rim - 1, y + rim - 1, w - 2 * rim + 2, h - 2 * rim + 1)
    for line = 0, h - 2 * rim - 1 do
      for column = 0, w - 2 * rim - 1 do
        c:dot(Pixels.tone(DARK, line / 14, column, line), x + rim + column, y + rim + line)
      end
    end
  end)
end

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
