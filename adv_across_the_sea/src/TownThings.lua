-- The small things of Johto's towns, on a canvas of src/Pixels.lua: trees,
-- flowers, signs, mailboxes, fences and the turbines that the wind turns.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local TownThings = {}

local INK, STEEL, RED = Parts.INK, Parts.STEEL, Parts.RED
-- From the tip to the lowest branches.
local LEAVES = { { 136, 184, 48 }, { 120, 168, 40 }, { 112, 152, 32 }, { 96, 128, 32 }, { 88, 112, 40 },
  { 80, 96, 48 }, { 72, 80, 56 } }
local BARK = { { 144, 104, 64 }, { 80, 64, 48 }, { 64, 56, 48 } }
local LOG = { { 216, 184, 152 }, { 200, 144, 96 }, { 152, 104, 72 }, { 104, 48, 16 } }
local PLANK = { { 216, 200, 168 }, { 152, 136, 104 }, { 120, 96, 72 } }

local TREE = { w = 34, h = 50, foot = 44 }
TownThings.TREE = TREE

-- Half the width of a tree at a line from its tip.
local function spread(line)
  if line < 30 then return 0.8 + 15.8 * math.sqrt(1 - ((30 - line) / 30) ^ 2) ^ 1.3 end
  if line < 36 then return 16.6 end
  return 16.6 * math.sqrt(math.max(0, 1 - ((line - 36) / 9) ^ 2))
end

-- Branches hang in points: every tone ends in teeth, and between two rows of
-- them there is a darker line.
local function branch(line, away)
  local tooth = math.abs((away + 3) % 6 - 3) * 0.9
  local far = math.max(0, line - 6) * 0.86 + away * 0.8 - tooth
  local tone = math.floor(far / 5.2) + 1
  local fold = (line + math.floor(tooth * 1.6)) % 7
  if line > 10 and fold == 0 then tone = tone + 2 elseif line > 10 and fold == 1 then tone = tone - 1 end
  return math.max(1, math.min(#LEAVES, tone))
end

function TownThings.tree(c)
  local middle = (TREE.w - 1) / 2
  for line = TREE.foot - 6, TREE.h - 1 do
    local half = 15 * math.sqrt(math.max(0, 1 - ((line - TREE.foot + 1) / 6) ^ 2))
    for x = 0, TREE.w - 1 do
      if math.abs(x - middle) <= half then c:dot(Picture.SHADE, x, line) end
    end
  end
  c:box(BARK[3], 12, TREE.foot - 3, 10, 5)
  c:box(BARK[1], 14, TREE.foot - 2, 6, 3)
  for line = 0, TREE.foot - 1 do
    local half = spread(line) - (line > 6 and line % 5 == 4 and 0.9 or 0)
    for x = 0, TREE.w - 1 do
      local away = math.abs(x - middle)
      if away <= half then
        local rim = away > half - 1 and line > 8 or line > 40
        c:dot(rim and BARK[3] or LEAVES[branch(line, away)], x, line)
      end
    end
  end
end

-- Two blossoms leaning on each other.
function TownThings.flowers(petal, heart)
  return function(c)
    for _, at in ipairs({ { 2, 2 }, { 6, 8 } }) do
      local x, y = at[1], at[2]
      c:box(Picture.SHADE, x, y + 2, 8, 5)
      c:box(petal, x + 1, y, 3, 5)
      c:box(petal, x + 5, y, 3, 5)
      c:box(petal, x, y + 1, 9, 2)
      c:box(heart, x + 3, y + 1, 3, 2)
      c:box(petal, x + 3, y + 5, 3, 1)
    end
  end
end

function TownThings.sign(c)
  c:box(Picture.SHADE, 1, 15, 15, 5)
  c:box(INK, 6, 0, 4, 18)
  c:box(PLANK[2], 7, 1, 2, 16)
  c:box(INK, 0, 4, 16, 10)
  c:box(PLANK[2], 1, 5, 14, 8)
  c:box(PLANK[1], 1, 5, 14, 2)
  c:box(PLANK[3], 3, 8, 9, 1)
  c:box(PLANK[3], 4, 10, 8, 1)
end

function TownThings.mailbox(c)
  c:box(Picture.SHADE, 0, 20, 15, 7)
  c:box(INK, 5, 18, 4, 7)
  c:box(STEEL[4], 6, 19, 2, 5)
  c:box(INK, 1, 1, 12, 18)
  c:box(INK, 2, 0, 10, 1)
  c:box(RED[2], 2, 1, 10, 9)
  c:box(RED[1], 4, 1, 4, 9)
  c:box(STEEL[3], 2, 10, 10, 2)
  c:box(RED[3], 2, 12, 10, 6)
  c:box(RED[4], 2, 16, 10, 2)
  c:box(INK, 4, 13, 6, 2)
end

local function log(c, x, y, h)
  c:box(LOG[4], x, y, 6, h)
  c:box(LOG[3], x, y + 1, 5, h - 1)
  c:box(LOG[2], x + 1, y, 3, h - 1)
  c:box(LOG[1], x + 1, y + 1, 3, 2)
end

-- Two logs, side by side or one behind the other.
function TownThings.fence(c)
  c:box(Picture.SHADE, 2, 13, 14, 3)
  log(c, 1, 1, 14)
  log(c, 9, 1, 14)
end

function TownThings.sideFence(c)
  c:box(Picture.SHADE, 9, 3, 3, 13)
  log(c, 4, 0, 9)
  log(c, 4, 7, 9)
end

local HUB = { x = 14, y = 26 }

-- A line of a blade, `wide` at the hub and thin at its end.
local function blade(c, angle, length, tones)
  local ux, uy = math.cos(angle), math.sin(angle)
  for out = 2, length do
    local half = 2.6 * (1 - out / length) + 0.5
    for side = -half, half, 0.5 do
      c:dot(tones[side < 0 and 1 or 2], HUB.x + ux * out - uy * side, HUB.y + uy * out + ux * side)
    end
  end
end

-- A wind turbine as tall as a house.
function TownThings.turbine(c)
  for step = 0, 20 do c:box(Picture.SHADE, 20 + step, 80 + math.floor(step * 0.7), 3, 2) end
  c:box(INK, 7, 72, 15, 12)
  c:box({ 72, 136, 128 }, 8, 73, 13, 10)
  c:box({ 104, 160, 144 }, 10, 75, 9, 6)
  c:box(STEEL[2], 11, 69, 7, 9)
  c:box(STEEL[1], 11, 69, 3, 9)
  c:box(STEEL[4], 12, HUB.y, 5, 43)
  c:box(STEEL[2], 13, HUB.y, 3, 43)
  c:box(STEEL[1], 13, HUB.y, 1, 43)
  blade(c, math.rad(-62), 26, { STEEL[1], { 184, 224, 224 } })
  blade(c, math.rad(58), 14, { STEEL[3], STEEL[4] })
  blade(c, math.rad(178), 15, { STEEL[3], STEEL[4] })
  c:box({ 48, 56, 72 }, HUB.x - 2, HUB.y - 2, 5, 5)
  c:box({ 96, 200, 216 }, HUB.x, HUB.y - 2, 3, 2)
end

return TownThings
