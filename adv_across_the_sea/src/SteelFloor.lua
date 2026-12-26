-- The room of Olivine City's GYM, all of it of steel: plates on the walls, a
-- floor with bolts, a way with lights up to a platform, and columns.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local SteelFloor = {}

local CELL = 16
local WIDE, HIGH = 13, 17 -- cells
local INK, WHITE = Parts.INK, Parts.WHITE
local STEEL = { { 239, 247, 255 }, { 206, 214, 231 }, { 173, 181, 206 }, { 132, 140, 173 }, { 90, 99, 132 } }
local PLATE = { { 206, 214, 222 }, { 181, 189, 206 }, { 156, 165, 189 }, { 123, 132, 165 } }
local MINT = { { 206, 255, 231 }, { 140, 231, 189 }, { 82, 181, 148 } }
local ORANGE = { { 255, 198, 115 }, { 239, 132, 74 } }
local WAY = { from = 5, to = 7 } -- columns

local function bolt(c, x, y)
  c:box(PLATE[4], x, y, 2, 2)
  c:dot(WHITE, x, y)
end

-- A plate two cells wide.
local function plate(c, x, y, tones)
  c:box(tones[2], x, y, 32, 32)
  c:box(tones[1], x, y, 32, 1)
  c:box(tones[1], x, y, 1, 32)
  c:box(tones[4], x, y + 31, 32, 1)
  c:box(tones[4], x + 31, y, 1, 32)
  for i = 0, 4 do c:box(tones[1], x + 20 - i, y + 7 + i, 3, 1) end
  for _, at in ipairs({ { 3, 3 }, { 27, 3 }, { 3, 27 }, { 27, 27 } }) do bolt(c, x + at[1], y + at[2]) end
end

local function wall(c)
  local wide = WIDE * CELL
  for x = 0, wide - 1, 26 do
    c:box(STEEL[3], x, 0, 26, 32)
    c:box(STEEL[1], x, 5, 1, 22)
    c:box(STEEL[5], x + 25, 5, 1, 22)
    c:box(STEEL[2], x + 3, 8, 19, 15)
    c:box(STEEL[1], x + 3, 8, 19, 1)
    c:box(STEEL[4], x + 3, 22, 19, 1)
    bolt(c, x + 5, 10)
    bolt(c, x + 18, 10)
  end
  c:box(INK, 0, 0, wide, 1)
  c:box(MINT[2], 0, 1, wide, 2)
  c:box(MINT[3], 0, 3, wide, 1)
  c:box(STEEL[5], 0, 28, wide, 4)
  c:box(PLATE[4], 0, 32, wide, 5)
end

local function way(c, top)
  local x, w = WAY.from * CELL, (WAY.to - WAY.from + 1) * CELL
  local h = (HIGH - 1) * CELL - top
  c:box(PLATE[4], x, top, w, h)
  c:box(MINT[3], x + 2, top, w - 4, h)
  c:box(MINT[2], x + 4, top, w - 8, h)
  for y = top + 6, top + h - 6, 16 do
    for i = 0, 4 do
      c:box(MINT[1], x + 23 - i * 2, y + i, 2, 2)
      c:box(MINT[1], x + 23 + i * 2, y + i, 2, 2)
    end
  end
  for y = top + 8, top + h - 8, 32 do
    c:box(ORANGE[1], x, y, 2, 6)
    c:box(ORANGE[1], x + w - 2, y, 2, 6)
  end
end

-- A little higher than the rest, with steps in front.
local function platform(c)
  local x, y, w, h = 3 * CELL, 3 * CELL, 7 * CELL, 3 * CELL
  c:box(INK, x, y, w, h + 8)
  c:box(STEEL[2], x + 1, y + 1, w - 2, h - 1)
  c:box(STEEL[1], x + 1, y + 1, w - 2, 2)
  c:box(MINT[2], x + 4, y + 5, w - 8, 1)
  c:box(MINT[2], x + 4, y + h - 4, w - 8, 1)
  c:box(MINT[2], x + 4, y + 5, 1, h - 8)
  c:box(MINT[2], x + w - 5, y + 5, 1, h - 8)
  c:box(STEEL[4], x + 1, y + h, w - 2, 7)
  for column = x + 8, x + w - 10, 16 do bolt(c, column, y + h + 2) end
  for i = 0, 2 do
    c:box(STEEL[1], WAY.from * CELL + 2, y + h + i * 4, 44, 2)
    c:box(STEEL[3], WAY.from * CELL + 2, y + h + i * 4 + 2, 44, 2)
  end
end

local function room()
  return Picture.draw(WIDE * CELL, HIGH * CELL, function(c)
    for y = 32, HIGH * CELL - 1, 32 do
      for x = -8, WIDE * CELL, 32 do plate(c, x, y, PLATE) end
    end
    wall(c)
    way(c, 6 * CELL)
    platform(c)
  end)
end

-- A column of iron with a light on it, a cell wide and three high.
local function column()
  return Picture.draw(16, 48, function(c)
    for x = 2, 13 do
      c:box(STEEL[x < 4 and 2 or x < 7 and 1 or x < 11 and 3 or 4], x, 9, 1, 34)
    end
    for _, y in ipairs({ 8, 18, 30, 41 }) do
      c:box(INK, 1, y, 14, 5)
      c:box(STEEL[2], 2, y + 1, 12, 1)
      c:box(STEEL[4], 2, y + 2, 12, 2)
    end
    c:box(INK, 0, 43, 16, 5)
    c:box(STEEL[3], 1, 44, 14, 3)
    c:box(INK, 3, 1, 10, 8)
    c:box(ORANGE[2], 4, 2, 8, 6)
    c:box(ORANGE[1], 4, 2, 5, 4)
    c:box(WHITE, 5, 3, 2, 2)
  end)
end

-- Where nobody walks: the edge of the platform, but its steps.
local SOLID = { "", "", "", "", "", "", "...##...##..." }

-- `pieces`: those of src/Furniture.lua.
function SteelFloor.add(pieces)
  pieces.steelRoom = { draw = room, high = HIGH, flat = true, solid = SOLID }
  pieces.steelColumn = { draw = column, high = 3, solid = { ".", ".", "#" } }
  return pieces
end

return SteelFloor
