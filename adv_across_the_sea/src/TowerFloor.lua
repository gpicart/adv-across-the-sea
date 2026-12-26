-- What we draw for the inside of Olivine City's lighthouse: white walls with
-- the sea in their windows, floors of stone around inner walls, holes to fall
-- through, and the great lamp at the top.  A floor is written with letters,
-- from its first row below the wall:
--
--   .  floor   #  an inner wall   O  a hole   x  floor under a thing
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local TowerFloor = {}

local CELL, TOP = 16, 2 -- pixels, and rows of wall
local INK, WHITE = Parts.INK, Parts.WHITE
local WALL = { { 247, 247, 255 }, { 231, 231, 239 }, { 206, 206, 222 }, { 165, 165, 198 } }
local BLUE = { { 115, 173, 239 }, { 82, 132, 214 }, { 57, 99, 173 } }
local FLOOR = { { 222, 222, 214 }, { 214, 214, 198 }, { 181, 181, 173 }, { 156, 156, 156 } }
local LID = { { 173, 181, 206 }, { 148, 156, 189 }, { 123, 132, 165 } }
local SKY, SEA = { { 156, 214, 255 }, { 206, 239, 255 } }, { { 66, 123, 214 }, { 99, 165, 239 } }
local DARK = { { 24, 24, 49 }, { 49, 49, 82 }, { 82, 82, 115 } }
local TREADS = { { 239, 239, 247 }, { 214, 214, 231 }, { 181, 181, 206 }, { 148, 148, 181 }, { 107, 107, 148 },
  { 74, 74, 115 } }
local LAMP = { { 255, 255, 239 }, { 255, 247, 173 }, { 247, 214, 90 }, { 222, 156, 57 } }

-- Bricks as wide as a cell, half of one off in every other row.
local function brick(c, x, y, left, top)
  local line, column = y % 8, (x + math.floor(y / 8) % 2 * 8) % 16
  c:dot((line == 7 or column == 15) and WALL[3] or line == 0 and WALL[1] or WALL[2], left + x, top + y)
end

local function wall(c, wide)
  for y = 0, 31 do
    for x = 0, wide - 1 do brick(c, x, y, 0, 0) end
  end
  c:box(INK, 0, 0, wide, 1)
  c:box(BLUE[1], 0, 1, wide, 1)
  c:box(BLUE[2], 0, 2, wide, 2)
  c:box(BLUE[3], 0, 4, wide, 1)
  c:box(WALL[4], 0, 28, wide, 1)
  c:box(LID[3], 0, 29, wide, 3)
end

-- A round window, a cell and a half wide.
local function window(c, x, y)
  for line = -8, 8 do
    for column = -8, 8 do
      local far = math.sqrt(column * column + line * line)
      local water = SEA[(column + line * 2) % 7 < 2 and 2 or 1]
      local tone = far > 7.4 and INK or far > 5.8 and WALL[line < 0 and 4 or 1]
        or far > 5 and INK or line > 1 and water or SKY[line < -2 and 1 or 2]
      if far <= 8.4 then c:dot(tone, x + column, y + line) end
    end
  end
  c:box(WHITE, x - 3, y - 3, 2, 1)
end

-- A stone of the floor; `under` and `beside`: whether a wall above it, or on
-- its left, takes some of its light.
local function flagstone(c, x, y, under, beside)
  local left, top, tone = x * CELL, y * CELL, 1 + (x + y) % 2
  c:box(FLOOR[tone], left, top, CELL, CELL)
  c:box(FLOOR[3], left, top + 15, CELL, 1)
  c:box(FLOOR[3], left + 15, top, 1, CELL)
  c:box(WHITE, left + 1, top + 1, 2, 1)
  if under then c:box(FLOOR[4], left, top, CELL, 5) end
  if beside then c:box(FLOOR[4], left, top, 4, CELL) end
end

-- A cell of an inner wall: its top, and its face where there is floor below.
local function inner(c, x, y, at)
  local left, top = x * CELL, y * CELL
  if at(x, y + 1) == "#" then
    c:box(LID[1], left, top, CELL, CELL)
  else
    for line = 0, 15 do
      for column = 0, 15 do brick(c, column + left, line + 8, 0, top - 8) end
    end
    c:box(INK, left, top, CELL, 1)
    c:box(BLUE[2], left, top + 1, CELL, 2)
    c:box(LID[3], left, top + 14, CELL, 2)
  end
  if at(x, y - 1) ~= "#" then
    c:box(INK, left, top, CELL, 1)
    c:box(WHITE, left, top + 1, CELL, 1)
  end
  if at(x - 1, y) ~= "#" then
    c:box(INK, left, top, 1, CELL)
    c:box(WHITE, left + 1, top + 1, 1, CELL - 1)
  end
  if at(x + 1, y) ~= "#" then
    c:box(LID[3], left + 14, top + 1, 1, CELL - 1)
    c:box(INK, left + 15, top, 1, CELL)
  end
end

-- Broken stones around, and nothing below.
local function hole(c, x, y, at)
  local left, top = x * CELL, y * CELL
  for line = 0, 15 do
    for column = 0, 15 do
      local from = 99
      if at(x - 1, y) ~= "O" then from = math.min(from, column) end
      if at(x + 1, y) ~= "O" then from = math.min(from, 15 - column) end
      if at(x, y - 1) ~= "O" then from = math.min(from, line) end
      if at(x, y + 1) ~= "O" then from = math.min(from, 15 - line) end
      from = from + math.floor(Pixels.chance(math.floor((left + column) / 3), math.floor((top + line) / 3), 4) * 3) - 2
      local tone = from >= 4 and DARK[1] or from >= 2 and DARK[2] or from >= 1 and DARK[3]
        or from >= 0 and FLOOR[4]
      if tone then c:dot(tone, left + column, top + line) end
    end
  end
end

-- `rows`: its letters; `windows`: the middle of each, in pixels.
local function floor(rows, windows)
  local wide = #rows[1]
  local function at(x, y)
    local row = rows[y - TOP + 1]
    return row and row:sub(x + 1, x + 1) or ""
  end
  return Picture.draw(wide * CELL, (#rows + TOP) * CELL, function(c)
    wall(c, wide * CELL)
    for _, x in ipairs(windows) do window(c, x, 16) end
    for y = TOP, TOP + #rows - 1 do
      for x = 0, wide - 1 do
        flagstone(c, x, y, y == TOP or at(x, y - 1) == "#", at(x - 1, y) == "#")
        if at(x, y) == "#" then inner(c, x, y, at) elseif at(x, y) == "O" then hole(c, x, y, at) end
      end
    end
  end)
end

-- Where nobody walks: a row of letters for each row of the room.
local function solids(rows)
  local out = { "", "" }
  for _, row in ipairs(rows) do out[#out + 1] = (row:gsub(".", { O = ".", x = "#" })) end
  return out
end

-- The cells of the holes, for a scene.
function TowerFloor.holes(name)
  local out = {}
  for line, row in ipairs(TowerFloor.ROWS[name]) do
    for x = 0, #row - 1 do
      if row:sub(x + 1, x + 1) == "O" then out[#out + 1] = { x, TOP + line - 1 } end
    end
  end
  return out
end

-- A cell of the floor with steps up into the light, or down into the dark.
local function steps(up)
  return Picture.draw(CELL, CELL, function(c)
    c:box(INK, 0, 0, CELL, CELL)
    c:box(LID[1], 1, 1, CELL - 2, CELL - 2)
    for i = 0, 3 do
      c:box(TREADS[up and 4 - i or i * 2 < 5 and i * 2 + 1 or 6], 2, 2 + i * 3, CELL - 4, 2)
      c:box(DARK[2], 2, 4 + i * 3, CELL - 4, 1)
    end
  end)
end

-- A way in the wall, two cells wide, with steps up or down.
local function stairs(up)
  return Picture.draw(32, 32, function(c)
    c:box(INK, 1, 3, 30, 29)
    c:box(DARK[up and 2 or 1], 2, 4, 28, 28)
    for i = 0, 5 do
      local tone = TREADS[up and 6 - i or i + 1]
      local inset = up and 5 - i or 0
      c:box(tone, 3 + inset, 6 + i * 4 + 1, 26 - inset * 2, 4)
      c:box(DARK[2], 3 + inset, 6 + i * 4 + 4, 26 - inset * 2, 1)
    end
    c:box(WALL[1], 0, 3, 1, 27)
    c:box(WALL[4], 31, 3, 1, 27)
  end)
end

local function glow(c, x, y, half)
  for line = -half, half do
    for column = -half, half do
      local far = math.sqrt(column * column + line * line * 1.4) / half
      if far <= 1 then c:dot(Pixels.tone(LAMP, far * 0.95, x + column, y + line, 0.6), x + column, y + line) end
    end
  end
end

-- The lamp that lights the sea, three cells wide and four high.
local function lamp()
  return Picture.draw(48, 64, function(c)
    c:box(INK, 3, 42, 42, 20)
    for column = 0, 39 do
      c:box(column < 6 and BLUE[1] or column < 30 and BLUE[2] or BLUE[3], 4 + column, 43, 1, 18)
    end
    c:box(WALL[1], 4, 46, 40, 2)
    c:box(INK, 6, 7, 36, 36)
    c:box(BLUE[1], 7, 8, 34, 34)
    glow(c, 24, 25, 17)
    for _, x in ipairs({ 6, 17, 30, 41 }) do c:box(INK, x, 7, 1, 36) end
    c:box(WHITE, 10, 11, 3, 12)
    c:box(WHITE, 14, 11, 1, 8)
    for line = 0, 6 do c:box(line == 0 and INK or BLUE[line < 3 and 1 or 2], 10 - line, line + 1, 28 + line * 2, 1) end
    c:box(INK, 3, 8, 42, 2)
  end)
end

TowerFloor.ROWS = {
  lighthouse1 = {
    "##............##", "##............##", "....######......", "....######......", "..##########....",
    "..##########....", "..##########....", "..##########....", "..##########....", "..##########....",
    "##########......", "##########......", "########......##", "########......##", "########..######",
    "########..######",
  },
  lighthouse2 = {
    "##............##", "##............##", "##########......", "##########......", "############....",
    "############....", "############....", "############....", "..##########....", "..##########....",
    "....######......", "....######....OO", "##............##", "##............##",
  },
  lighthouse3 = {
    "##..##..##....##", "##..##..##....##", "....##..##......", "....##..##......", "..##########....",
    "..##########....", "..##########....", "..##########....", "..##########....", "..##########..OO",
    "....######......", "....######......", "##............##", "##............##",
  },
  lighthouse4 = {
    "##..##........##", "##..##OO......##", "....##..##......", "....##..##......", "..####..####....",
    "..####..####....", "..##########....", "..##########..OO", "..##########....", "..##########....",
    "....######......", "....######......", "##............##", "##............##",
  },
  lighthouse5 = {
    "##............##", "##............##", "....######......", "....######......", "..####..####....",
    "..####..####..OO", "..##......##....", "..##......##....", "..##......##....", "..##......##....",
    "..##......##....", "..##......##....", "####......##..##", "####......##..##",
  },
  lighthouse6 = {
    "##............##", "##............##", "..####..####....", "..####..####..OO", "..##.....###....",
    "..##.....###....", "................", "....xx..........", "..#xxx....##....", "..#xxx....##....",
    "..####..####....", "..####..####....", "##............##", "##............##",
  },
}
-- Where each one has its windows.
local WINDOWS = {
  lighthouse1 = { 56, 104, 152, 200 }, lighthouse2 = { 56, 128, 200 }, lighthouse3 = { 48, 112, 176 },
  lighthouse4 = { 48, 128, 176 }, lighthouse5 = { 56, 104, 152, 200 }, lighthouse6 = { 56, 92, 128, 164, 200 },
}

-- `pieces`: those of src/Furniture.lua.
function TowerFloor.add(pieces)
  for name, rows in pairs(TowerFloor.ROWS) do
    pieces[name] = { draw = function() return floor(rows, WINDOWS[name]) end, high = #rows + TOP, flat = true,
      solid = solids(rows) }
  end
  pieces.towerUp = { draw = function() return stairs(true) end, high = 2, flat = true }
  pieces.towerDown = { draw = function() return stairs(false) end, high = 2, flat = true }
  pieces.stoneUp = { draw = function() return steps(true) end, high = 1, flat = true }
  pieces.stoneDown = { draw = function() return steps(false) end, high = 1, flat = true }
  pieces.lamp = { draw = lamp, high = 4, solid = { "...", "...", "###", "###" } }
  return pieces
end

return TowerFloor
