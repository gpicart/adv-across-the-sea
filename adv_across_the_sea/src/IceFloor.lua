-- The room of Mahogany Town's GYM: snow at the door, and a floor of ice
-- where the player slides until a rock or some snow stops them.  With the
-- trainers of src/PlaceMahoganyGym.lua where they are there is always a way on
-- (adv_across_the_sea/tests/ice_floor_test.lua).
--
--   .  snow   i  ice   R  a rock   T  snow under a fir
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local IceFloor = {}

local CELL = 16
IceFloor.TOP = 2 -- the first row, below the wall
IceFloor.ROWS = {
  ".iiiii.iRi",
  "iiiiiiiiRi",
  "iRi.i.iiii",
  "iRiiii.iii",
  "iRiiiiiiii",
  "iRii.iiii.",
  ".iiiiiiiRi",
  "iiiiiiiiRi",
  "iR.ii.iii.",
  "iRiiiii.ii",
  "iRiiiiiiRi",
  "iRi.ii.iRi",
  "iR.T..T.Ri",
  "iR.T..T.Ri",
  ".i......i.",
  "ii......ii",
}

local INK = { 49, 82, 132 }
local SNOW = { { 255, 255, 255 }, { 231, 239, 255 }, { 206, 222, 247 }, { 165, 189, 231 } }
local ICE = { { 222, 247, 255 }, { 181, 231, 255 }, { 156, 214, 247 }, { 123, 189, 239 } }
local ROCK = { { 206, 239, 255 }, { 132, 189, 231 }, { 90, 148, 206 }, { 66, 107, 173 } }
local WALL = { { 189, 222, 247 }, { 148, 189, 231 }, { 115, 156, 214 }, { 82, 123, 189 } }

function IceFloor.letter(x, y)
  local row = IceFloor.ROWS[y - IceFloor.TOP + 1]
  return row and x >= 0 and row:sub(x + 1, x + 1) or ""
end

-- Snow with a few soft steps on it.
local function snow(c, x, y)
  local left, top = x * CELL, y * CELL
  c:box(SNOW[2], left, top, CELL, CELL)
  for i = 0, 2 do
    local dx, dy = math.floor(Pixels.chance(x, y, i) * 12), math.floor(Pixels.chance(y, x, i + 5) * 13)
    c:box(SNOW[3], left + dx, top + dy + 1, 4, 1)
    c:box(SNOW[1], left + dx, top + dy, 3, 1)
  end
end

local function isIce(letter) return letter == "i" or letter == "R" end

-- Ice, lit in slanted stripes that go on from a cell to the next.
local function ice(c, x, y)
  local left, top = x * CELL, y * CELL
  for line = 0, CELL - 1 do
    for column = 0, CELL - 1 do
      local slant = (left + column + (top + line) * 2) % 112
      local tone = slant < 6 and ICE[1] or slant < 14 and ICE[2] or slant > 20 and slant < 24 and ICE[2] or ICE[3]
      c:dot(tone, left + column, top + line)
    end
  end
  c:box(ICE[4], left, top + 15, CELL, 1)
  c:box(ICE[4], left + 15, top, 1, CELL)
end

-- A bank of snow where the ice ends.
local function banks(c, x, y)
  local left, top = x * CELL, y * CELL
  for column = 0, CELL - 1 do
    local reach = 3 + math.floor(Pixels.rough(left + column, 9, 7) * 1.6)
    if not isIce(IceFloor.letter(x, y - 1)) then
      c:box(SNOW[4], left + column, top, 1, reach + 1)
      c:box(SNOW[2], left + column, top, 1, reach - 1)
    end
    if not isIce(IceFloor.letter(x, y + 1)) then
      c:box(SNOW[1], left + column, top + CELL - reach, 1, reach)
      c:box(SNOW[4], left + column, top + CELL - reach - 1, 1, 1)
    end
    if x == 0 then c:box(column % 5 < 2 and SNOW[2] or SNOW[1], left, top + column, 2, 1) end
    if x == #IceFloor.ROWS[1] - 1 then c:box(column % 5 < 2 and SNOW[2] or SNOW[1], left + 14, top + column, 2, 1) end
  end
end

local BOULDER = {
  "....######......", "..##WWWWWW##....", ".#WWWWWWWWWW#...", ".#WWwWWWWWWWw#..", "#WWWWWWwWWWWWw#.",
  "#WwWWWWWWWwWWs#.", "#awWWwaWWWWwsb#.", "#aawwaaawwsabbc#", "#abaaaabbaabbcc#", "#aabaaabbbabbcc#",
  "#aabbaabbbbbccd#", "#abbbbabbbbbccd#", "#bbbbbbbbbccccd#", ".#cbbbccccccdd#.", ".##ccccccddddd#.",
  "...##########...",
}

local function boulder(c, x, y)
  c:stamp(BOULDER, { ["#"] = INK, W = SNOW[1], w = SNOW[3], s = SNOW[4], a = ROCK[1], b = ROCK[2], c = ROCK[3],
    d = ROCK[4] }, x * CELL, y * CELL)
end

-- Blocks of ice up to the ceiling, and what hangs from it.
local function wall(c, wide)
  for y = 0, 31 do
    for x = 0, wide - 1 do
      local row = math.floor(y / 11)
      local at, line = (x + row * 11) % 22, y % 11
      local tone = (line == 10 or at == 21) and WALL[4] or (line == 0 or at == 0) and WALL[1]
        or (at + line) % 15 < 2 and WALL[1] or WALL[2]
      c:dot(tone, x, y)
    end
  end
  c:box(INK, 0, 0, wide, 1)
  for x = 0, wide - 1 do
    local deep = 5 + math.floor(Pixels.rough(x, 21, 9) * 2)
    local long = 1 + math.floor(Pixels.chance(math.floor(x / 13), 2, 3) * 3)
    local spike = x % 13 > 8 and 0 or (4 - math.abs(x % 13 - 4)) * long
    c:box(SNOW[1], x, 1, 1, deep)
    c:box(spike > 0 and ICE[x % 13 < 4 and 1 or 3] or SNOW[4], x, 1 + deep, 1, math.max(1, spike))
  end
  c:box(WALL[4], 0, 28, wide, 2)
  c:box(INK, 0, 30, wide, 2)
end

function IceFloor.draw()
  local rows = IceFloor.ROWS
  return Picture.draw(#rows[1] * CELL, (#rows + IceFloor.TOP) * CELL, function(c)
    wall(c, #rows[1] * CELL)
    for y = IceFloor.TOP, IceFloor.TOP + #rows - 1 do
      for x = 0, #rows[1] - 1 do
        local letter = IceFloor.letter(x, y)
        if isIce(letter) then
          ice(c, x, y)
          banks(c, x, y)
        else
          snow(c, x, y)
        end
        if letter == "R" then boulder(c, x, y) end
      end
    end
  end)
end

-- What each cell does: rows for `solid` in src/Furniture.lua.
local function solids()
  local out = { "", "" }
  for _, row in ipairs(IceFloor.ROWS) do out[#out + 1] = (row:gsub("[RT]", "#")) end
  return out
end

-- A little fir tree full of snow, in its pot, a cell wide.
local FIR = {
  ".......##.......", "......#WW#......", "......#Ww#......", ".....#WWgG#.....", ".....#WgGG#.....",
  "....#WWwGGG#....",
  "....#gWgGGd#....", "...#WWWwgGGd#...", "...#gWgGgGdd#...", "..#WWWWwGGGdd#..", "..#wWgWgGgGGd#..",
  ".#WWWWWwgGGGdd#.",
  ".#gWWgWgGGgGGd#.", "#WWWWWWwGGGGGdd#", "#gWwgWgGgGGdGdd#", ".##############.", "......#tT#......",
  "....########....",
  "....#pppPPP#....", "....#ppPPPq#....", ".....#pPPq#.....", ".....######.....",
}

local function fir()
  return Picture.draw(16, 32, function(c)
    c:stamp(FIR, { ["#"] = INK, W = SNOW[1], w = SNOW[3], g = { 115, 206, 156 }, G = { 66, 156, 123 },
      d = { 41, 107, 99 }, t = { 148, 107, 74 }, T = { 107, 74, 57 }, p = ROCK[1], P = ROCK[2], q = ROCK[3] }, 0, 9)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function IceFloor.add(pieces)
  pieces.iceRoom = { draw = IceFloor.draw, high = #IceFloor.ROWS + IceFloor.TOP, flat = true, solid = solids() }
  pieces.snowFir = { draw = fir, high = 2, solid = { ".", "#" } }
  return pieces
end

return IceFloor
