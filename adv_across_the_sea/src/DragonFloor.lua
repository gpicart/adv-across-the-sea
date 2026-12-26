-- The two floors of Blackthorn City's GYM: stone over a lake of lava, and
-- above it a room of blocks with holes, where boulders are pushed down to make
-- steps in the lava.  A floor is written with letters:
--
--   .  floor   L  lava   E  the face of a platform   B  a block of stone
--   b  the lava where a boulder may fall
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local DragonFloor = {}

local CELL, TOP = 16, 2 -- pixels, and rows of wall
local INK = { 33, 41, 74 }
local SLAB = { { 231, 239, 247 }, { 198, 214, 231 }, { 173, 189, 214 }, { 132, 148, 189 } }
local WALL = { { 156, 173, 222 }, { 107, 123, 181 }, { 82, 90, 148 }, { 57, 58, 107 } }
local BLOCK = { { 222, 222, 231 }, { 181, 181, 198 }, { 148, 148, 173 }, { 107, 107, 140 } }
local LAVA = { { 198, 57, 41 }, { 230, 90, 41 }, { 247, 132, 49 }, { 255, 189, 74 }, { 255, 239, 156 } }
DragonFloor.LAVA = LAVA
local CRUST = { { 156, 74, 66 }, { 107, 41, 49 } }
local GOLD = { { 255, 231, 132 }, { 230, 173, 57 }, { 156, 99, 49 } }
local DARK = { { 24, 24, 49 }, { 49, 49, 82 }, { 82, 82, 115 } }

DragonFloor.ROWS = {
  lava = {
    "LLL.....b.", "LLL.....b.", "LLb.....L.", "LLbEEEEEL.", "....LL..b.", "....LL..b.", "....L...L.", "..EEL...EE",
    "..LLL...LL", "..LLLEEELL", "..LL......", "..LL......", "..........", "..........", "..........", "..........",
  },
  blocks = {
    "..........", "BB..B.B...", "....B.B...", "....B.BBBB", "....B.....", "....B.BB..", "....B.....", "..BBB...B.",
    "....B...B.", "..B.BB.B..", "..B....B..", "..B.BB...B", "..B......B", "..B....B.B", "..B....B.B", "..B..B...B",
    "..B..B...B",
  },
}

local function isLava(letter) return letter == "L" or letter == "b" end

-- Slabs half as high as a cell, half of one off in every other row.
local function slab(c, x, y)
  for line = 0, 15 do
    for column = 0, 15 do
      local row = math.floor(line / 8)
      local at, down = (column + row * 8) % 16, line % 8
      local worn = Pixels.chance(x * 2 + row + math.floor((column + row * 8) / 16), y * 2 + row, 7) < 0.3
      local tone = (down == 7 or at == 15) and SLAB[3] or (down == 0 or at == 0) and SLAB[1]
        or worn and { 189, 206, 227 } or SLAB[2]
      c:dot(tone, x * CELL + column, y * CELL + line)
    end
  end
end

-- How bright the lava is at a pixel, from 1 to 5: slow waves, one over the
-- other, as wide as two pixels.
function DragonFloor.heat(x, y)
  x, y = math.floor(x / 2) * 2, math.floor(y / 2) * 2
  local wave = math.sin(x * 0.11 + math.sin(y * 0.13) * 2.1) + math.sin(y * 0.17 + math.sin(x * 0.07) * 2.6)
    + math.sin((x + y) * 0.23) * 0.5
  return wave > 1.75 and 5 or wave > 1.3 and 4 or wave > 0.1 and 3 or wave > -1.2 and 2 or 1
end

local ISLET = { "..####..", ".#aaaa#.", "#aaabb#.", ".#bb###.", "..##...." }

local function lava(c, x, y, at)
  local left, top = x * CELL, y * CELL
  for line = 0, 15 do
    for column = 0, 15 do c:dot(LAVA[DragonFloor.heat(left + column, top + line)], left + column, top + line) end
  end
  if Pixels.chance(x, y, 5) < 0.28 and isLava(at(x, y - 1)) then
    c:stamp(ISLET, { ["#"] = CRUST[2], a = CRUST[1], b = CRUST[2] }, left + math.floor(Pixels.chance(y, x, 2) * 7),
      top + 5 + math.floor(Pixels.chance(x, y, 9) * 5))
  end
end

-- The floor above some lava has a face, and at its sides a rim.
local function shore(c, x, y, at)
  local left, top = x * CELL, y * CELL
  if not isLava(at(x, y - 1)) then
    c:box(INK, left, top, CELL, 1)
    c:box(WALL[2], left, top + 1, CELL, 4)
    c:box(WALL[1], left, top + 1, CELL, 1)
    for column = 3, 15, 8 do c:box(WALL[4], left + column, top + 2, 1, 3) end
    c:box(INK, left, top + 5, CELL, 1)
    c:box(LAVA[5], left, top + 6, CELL, 1)
  end
  if not isLava(at(x - 1, y)) then
    c:box(INK, left, top, 1, CELL)
    c:box(WALL[3], left + 1, top, 1, CELL)
    c:box(LAVA[4], left + 2, top + 1, 1, CELL - 1)
  end
  if not isLava(at(x + 1, y)) then
    c:box(INK, left + 15, top, 1, CELL)
    c:box(WALL[2], left + 14, top, 1, CELL)
    c:box(LAVA[4], left + 13, top + 1, 1, CELL - 1)
  end
  if not isLava(at(x, y + 1)) then
    c:box(LAVA[1], left, top + 13, CELL, 1)
    c:box(CRUST[2], left, top + 14, CELL, 1)
    c:box(INK, left, top + 15, CELL, 1)
  end
end

-- Stones with a band of gold, and scales carved on them.
local function face(c, x, y, at)
  local left, top = x * CELL, y * CELL
  c:box(INK, left, top, CELL, CELL)
  c:box(SLAB[1], left, top + 1, CELL, 1)
  c:box(GOLD[2], left, top + 2, CELL, 2)
  c:box(GOLD[1], left, top + 2, CELL, 1)
  c:box(GOLD[3], left, top + 4, CELL, 1)
  for line = 5, 13 do
    for column = 0, 15 do
      local row = math.floor((line - 5) / 3)
      local across, down = (column + row % 2 * 4) % 8, (line - 5) % 3
      local edge = down == 2 and across > 1 and across < 6 or down < 2 and (across == 0 or across == 7)
      c:dot(edge and WALL[4] or across == 2 and down == 0 and WALL[1] or WALL[2 + math.floor(row / 2)],
        left + column, top + line)
    end
  end
  if isLava(at(x, y + 1)) then c:box(LAVA[4], left, top + 15, CELL, 1) end
  if at(x - 1, y) ~= "E" then c:box(INK, left, top + 1, 1, CELL - 1) end
  if at(x + 1, y) ~= "E" then c:box(INK, left + 15, top + 1, 1, CELL - 1) end
end

-- A block with its top cut flat, and the light on two of its sides.
local function block(c, x, y, at)
  local left, top = x * CELL, y * CELL
  local low = at(x, y + 1) ~= "B"
  c:box(INK, left, top, CELL, CELL)
  c:box(BLOCK[1], left + 1, top + 1, 14, 13)
  c:box(BLOCK[4], left + 13, top + 2, 2, 12)
  c:box(BLOCK[2], left + 3, top + 3, 10, low and 7 or 10)
  c:box(BLOCK[3], left + 3, top + (low and 10 or 13), 12, low and 5 or 2)
  c:box(BLOCK[1], left + 4, top + 4, 4, 1)
  if low then
    c:box(BLOCK[4], left + 1, top + 14, 14, 1)
    c:box(BLOCK[4], left + 7, top + 11, 1, 3)
  end
end

-- A wall of dark stone with a frieze of gold and, on it, banners.
local function wall(c, wide)
  for y = 0, 31 do
    for x = 0, wide - 1 do
      local row = math.floor(y / 8)
      local at, line = (x + row % 2 * 8) % 16, y % 8
      c:dot((line == 7 or at == 15) and WALL[4] or (line == 0 or at == 0) and WALL[2] or WALL[3], x, y)
    end
  end
  c:box(INK, 0, 0, wide, 1)
  c:box(GOLD[1], 0, 1, wide, 1)
  c:box(GOLD[2], 0, 2, wide, 2)
  c:box(GOLD[3], 0, 4, wide, 1)
  c:box(INK, 0, 5, wide, 1)
  c:box(WALL[4], 0, 27, wide, 4)
  c:box(INK, 0, 31, wide, 1)
end

local BANNER = {
  "GGGGGGGGGGGG", "gRRRRRRRRRRg", ".RRRRRYYRRR.", ".RRYYYYYYRR.", ".RRRRYRYYRR.", ".RRRRRRYYRR.", ".RRRRYYYRRR.",
  ".RRRYYYRRRR.", ".RRRYYRRYRR.", ".RRRYYYYYRR.", ".RRRRYYYRRR.", ".RrrrrrrrrR.", ".rrrrrrrrrr.", "..rr.rr.rr..",
}

local function banners(c, columns)
  for _, x in ipairs(columns) do
    c:stamp(BANNER, { G = GOLD[1], g = GOLD[3], R = { 206, 66, 74 }, r = { 148, 41, 66 }, Y = GOLD[1] }, x, 9)
  end
end

local function draw(name, columns)
  local rows = DragonFloor.ROWS[name]
  local function at(x, y)
    local row = rows[y - TOP + 1]
    return row and x >= 0 and row:sub(x + 1, x + 1) or ""
  end
  return Picture.draw(#rows[1] * CELL, (#rows + TOP) * CELL, function(c)
    wall(c, #rows[1] * CELL)
    banners(c, columns)
    for y = TOP, TOP + #rows - 1 do
      for x = 0, #rows[1] - 1 do
        local letter = at(x, y)
        if isLava(letter) then
          lava(c, x, y, at)
          shore(c, x, y, at)
        elseif letter == "E" then face(c, x, y, at) elseif letter == "B" then block(c, x, y, at) else slab(c, x, y) end
        if letter == "." and at(x, y - 1):find("[B#]") then c:box(SLAB[4], x * CELL, y * CELL, CELL, 3) end
      end
    end
  end)
end

local function solids(rows)
  local out = { "", "" }
  for _, row in ipairs(rows) do out[#out + 1] = (row:gsub("[LbEB]", "#")) end
  return out
end

-- A boulder in the lava, its top as flat as a step.
local STEP = {
  "................", "...##########...", "..#hhhhhhhhhH#..", ".#hhhhhhhhhhHH#.", "#hhhhhhhhhhhHHH#",
  "#hhhhhhhhhhHHHH#", "#hhhhhhhhhHHHHH#", "#hhhhhhhhhHHHHH#", "#HhhhhhhhHHHHHx#", "#HHHhhhHHHHHHxx#",
  "#HHHHHHHHHHHxxx#", "#xHHHHHHHHxxxxx#", "O#xxHHHHxxxxxx#O", "YO##xxxxxxxx##OY", ".YOO########OOY.",
  "...YYYYYYYYYY...",
}

local function step(count)
  return function()
    return Picture.draw(CELL, CELL * count, function(c)
      for i = 0, count - 1 do
        for line = 0, 15 do
          for column = 0, 15 do c:dot(LAVA[DragonFloor.heat(column, line + i * 16)], column, line + i * CELL) end
        end
        c:stamp(STEP, { ["#"] = { 74, 49, 49 }, h = { 222, 189, 140 }, H = { 189, 148, 107 }, x = { 140, 99, 82 },
          O = LAVA[4], Y = LAVA[5] }, 0, i * CELL)
      end
    end)
  end
end

local function hole()
  return Picture.draw(CELL, CELL, function(c)
    for line = 0, 15 do
      for column = 0, 15 do
        local far = math.max(math.abs(column - 7.5), math.abs(line - 7.5)) + math.abs(column - 7.5) * 0.1
          + math.abs(line - 7.5) * 0.1 + Pixels.chance(math.floor(column / 2), math.floor(line / 2), 4) * 0.9
        local tone = far < 5.6 and DARK[1] or far < 6.6 and DARK[2] or far < 7.7 and DARK[3] or far < 8.4 and INK
        if tone then c:dot(tone, column, line) end
      end
    end
    c:box(LAVA[1], 5, 11, 6, 1)
    c:box(LAVA[2], 6, 12, 4, 1)
  end)
end

-- A dragon of stone with its wings open, on a pedestal.
local DRAGON = {
  ".......##.......", "......#Aa#......", ".##..#AAaa#..##.", ".#A#.#AAaa#.#a#.", ".#AA##GAaG##ab#.",
  "#AAA#AAAaab#aab#", "#AaA#aAAaab#aab#", "#AaaA#aAab#aabb#", "#AaaA##AA##aabb#", "#Aa#A#AAab#a#bb#",
  "#A#.#AAAaab#.#b#", "##..#AaAabb#..##", "#...#AAAaab#...#", "....#aAAabb#....", "...#A#aaab#b#...",
  "..#AA#####abb#..", ".#aaA#AAa#abbb#.", ".##############.", ".#PPPPPPPPPPPp#.", ".#PQQQQQQQQQQp#.",
  ".#PQqYYYYYYqQp#.", ".#PQqYqqqqYqQp#.", ".#PQqYqYYqYqQp#.", ".#PQqYYYYYYqQp#.", ".#PQQQQQQQQQQp#.",
  ".#pppppppppppp#.", "################",
}

local function statue()
  return Picture.draw(CELL, CELL * 2, function(c)
    c:stamp(DRAGON, { ["#"] = INK, A = SLAB[1], a = SLAB[3], b = SLAB[4], G = { 230, 74, 58 }, P = BLOCK[1],
      p = BLOCK[4], Q = BLOCK[2], q = BLOCK[3], Y = GOLD[2] }, 0, 5)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function DragonFloor.add(pieces)
  for name, columns in pairs({ lava = { 26, 74, 122 }, blocks = { 10, 58, 90, 138 } }) do
    local rows = DragonFloor.ROWS[name]
    pieces[name .. "Room"] = { draw = function() return draw(name, columns) end, high = #rows + TOP, flat = true,
      solid = solids(rows) }
  end
  pieces.lavaStep = { draw = step(1), high = 1, flat = true, solid = { "=" } }
  pieces.lavaSteps = { draw = step(2), high = 2, flat = true, solid = { "=", "=" } }
  pieces.stoneHole = { draw = hole, high = 1, flat = true }
  pieces.dragonStatue = { draw = statue, high = 2, solid = { ".", "#" } }
  return pieces
end

return DragonFloor
