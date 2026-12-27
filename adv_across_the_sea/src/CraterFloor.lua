-- What we draw for the two floors of Blackthorn City's GYM at the level one
-- walks: slabs of dark stone over a crater, whose lava is far below
-- (src/CraterDeep.lua).  Above there are holes where boulders are pushed
-- down, and each is then a step to cross.
--
--   .  floor   B  a block of stone   h  a hole one falls down by
--   E  the face of a higher floor    o  nothing below     W  a wall   R  rock
local folder = (...):gsub("[^.]+$", "")
local HoleFloor = require(folder .. "HoleFloor")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local CraterFloor = {}

local CELL = 16
CraterFloor.BELOW = HoleFloor.new({
  "WWWWWWWWWWWWWWWWWWWWWWWWWW",
  "WWWWWWWWWWWWWWWWWWWWWWWWWW",
  "WWWWWWWWWWWWWWWWWWWWWWWWWW",
  "Roooooooooo.....o.oooooooR",
  "Roooooooooo.....o.oooooooR",
  "Roooooooooo.....o.oooooooR",
  "RooooooooooEEEEEo.oooooooR",
  "Rooooooo....oo..o.oooooooR",
  "Rooooooo....oo..o.oooooooR",
  "Rooooooo....o...o.oooooooR",
  "Rooooooo..EEo...EEoooooooR",
  "Rooooooo..ooo...oooooooooR",
  "Rooooooo..oooEEEoooooooooR",
  "Rooooooo..oo......oooooooR",
  "Rooooooo..oo......oooooooR",
  "Rooooooo..........oooooooR",
  "Rooooooo..........oooooooR",
  "Rooooooo..........oooooooR",
  "Rooooooo..........oooooooR",
  "WWWWWWWWWWWWWWWWWWWWWWWWWW",
}, ".", "all")
CraterFloor.ABOVE = HoleFloor.new({
  "WWWWWWWWWWWWWWWWWWWWWWWWWW",
  "WWWWWWWWWWWWWWWWWWWWWWWWWW",
  "WWWWWWWWWWWWWWWWWWWWWWWWWW",
  "Rooooooo..........oooooooR",
  "RoooooooBB..B.B...oooooooR",
  "Rooooooo....B.B.h.oooooooR",
  "Rooooooo....B.BBBBoooooooR",
  "Rooooooo..h.B.....oooooooR",
  "Rooooooo....B.BB..oooooooR",
  "Rooooooo....B...h.oooooooR",
  "Rooooooo..BBB...B.oooooooR",
  "Rooooooo....B...B.oooooooR",
  "Rooooooo..B.BB.B..oooooooR",
  "Rooooooo..B....B..oooooooR",
  "Rooooooo..B.BB...BoooooooR",
  "Rooooooo..B......BoooooooR",
  "Rooooooo..B....B.BoooooooR",
  "Rooooooo..B....B.BoooooooR",
  "Rooooooo..B..B...BoooooooR",
  "Rooooooo..B..B...BoooooooR",
  "WWWWWWWWWWWWWWWWWWWWWWWWWW",
}, ".h", "all")

local INK = { 33, 24, 41 }
local SLAB = { { 156, 156, 189 }, { 123, 123, 156 }, { 99, 99, 132 }, { 66, 66, 99 } }
local WALL = { { 123, 123, 165 }, { 90, 82, 123 }, { 66, 57, 90 }, { 41, 33, 57 } }
local BLOCK = { { 198, 189, 206 }, { 156, 148, 173 }, { 123, 115, 148 }, { 82, 74, 107 } }
local ROCK = { { 132, 99, 107 }, { 99, 74, 90 }, { 74, 49, 66 }, { 49, 33, 49 } }
local LAVA = { { 198, 57, 41 }, { 231, 90, 41 }, { 247, 132, 49 }, { 255, 189, 74 }, { 255, 239, 156 } }
local GOLD = { { 255, 231, 132 }, { 231, 173, 57 }, { 156, 99, 49 } }
local BLUE = { { 90, 148, 222 }, { 57, 107, 189 }, { 41, 74, 148 }, { 33, 49, 107 } }
local THICK = 14 -- how many lines of the edge of a floor are seen

local function isFloor(letter) return letter == "." or letter == "B" or letter == "h" end

-- Square flagstones with their corners cut, and a stud of gold where four of
-- them meet.
local function slab(c, x, y)
  local left, top = x * CELL, y * CELL
  local which = Pixels.chance(x, y, 7)
  local tone = which < 0.3 and SLAB[3] or SLAB[2]
  c:box(tone, left, top, CELL, CELL)
  c:box(SLAB[1], left, top, CELL, 1)
  c:box(SLAB[1], left, top, 1, CELL)
  c:box(SLAB[4], left, top + 15, CELL, 1)
  c:box(SLAB[4], left + 15, top, 1, CELL)
  for i = 0, 2 do
    c:box(SLAB[4], left + 12 + i, top + 14 - i, 3 - i, 1)
    c:box(SLAB[4], left, top + 12 + i, i + 1, 1)
    c:box(SLAB[4], left + 12 + i, top, 1, i + 1)
    c:box(SLAB[4], left, top + i, 3 - i, 1)
  end
  if which > 0.8 then
    for i = 0, 5 do c:dot(SLAB[4], left + 4 + i + math.floor(i / 3), top + 5 + math.floor(i * 0.8)) end
  elseif which > 0.6 then
    c:box(SLAB[1], left + 4, top + 4, 4, 1)
    c:box(SLAB[1], left + 4, top + 5, 1, 2)
  end
  if (x + y) % 2 == 0 then
    c:box(GOLD[3], left, top, 2, 2)
    c:dot(GOLD[1], left, top)
  end
end

-- The edge of a floor towards us, lit by the lava from below.
local function edge(c, x, y)
  local left, top = x * CELL, (y + 1) * CELL
  c:box(INK, left, top - 1, CELL, 1)
  c:box(WALL[1], left, top, CELL, 1)
  c:box(WALL[2], left, top + 1, CELL, 4)
  c:box(WALL[3], left, top + 5, CELL, 4)
  for column = 0, CELL - 1 do
    local hang = 9 + math.floor(Pixels.chance(math.floor((left + column) / 3), y, 4) * 4)
    c:box(ROCK[3], left + column, top + 9, 1, hang - 9)
    c:dot(LAVA[2], left + column, top + hang)
    c:dot(INK, left + column, top + hang + 1)
  end
  c:box(INK, left + 7 + x % 2 * 5, top + 1, 1, 7)
  c:box(GOLD[2], left, top + 2, CELL, 1)
end

-- Its other sides.
local function rim(c, x, y, at)
  local left, top = x * CELL, y * CELL
  local high = at(x, y + 1) == "o" and CELL + THICK - 5 or CELL
  if at(x - 1, y) == "o" then
    c:box(INK, left, top, 1, high)
    c:box(GOLD[3], left + 1, top, 1, CELL)
  end
  if at(x + 1, y) == "o" then
    c:box(INK, left + 15, top, 1, high)
    c:box(GOLD[3], left + 14, top, 1, CELL)
  end
  if at(x, y - 1) == "o" then
    c:box(INK, left, top, CELL, 1)
    c:box(GOLD[3], left, top + 1, CELL, 1)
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
  for line = 5, 14 do
    for column = 0, 15 do
      local row = math.floor((line - 5) / 3)
      local across, down = (column + row % 2 * 4) % 8, (line - 5) % 3
      local isEdge = down == 2 and across > 1 and across < 6 or down < 2 and (across == 0 or across == 7)
      c:dot(isEdge and WALL[4] or across == 2 and down == 0 and WALL[1] or WALL[math.min(3, 2 + math.floor(row / 2))],
        left + column, top + line)
    end
  end
  if at(x, y + 1) == "o" then
    c:box(LAVA[1], left, top + 13, CELL, 1)
    c:box(LAVA[3], left, top + 14, CELL, 1)
  end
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
    c:box(GOLD[3], left + 1, top + 11, 14, 2)
    c:box(GOLD[2], left + 1, top + 11, 12, 1)
  end
end

-- Broken through the floor, down to where the lava is seen.
local function hole(c, x, y)
  local left, top = x * CELL, y * CELL
  for line = 0, 15 do
    for column = 0, 15 do
      local far = math.max(math.abs(column - 7.5), math.abs(line - 7.5)) + math.abs(column - 7.5) * 0.12
        + math.abs(line - 7.5) * 0.12 + Pixels.chance(math.floor(column / 2), math.floor(line / 2), 4) * 0.9
      local tone = far < 6.6 and HoleFloor.RGB or far < 7.5 and INK or far < 8.3 and WALL[3]
      if tone and tone == HoleFloor.RGB and line < 6 then tone = line < 5 and WALL[4] or LAVA[1] end
      if tone then c:dot(tone, left + column, top + line) end
    end
  end
end

-- The rim of the crater, at the sides.
local function rock(c, x, y)
  local isLeft = x == 0
  for line = 0, CELL - 1 do
    local rough = math.floor(Pixels.rough(y * CELL + line, x + 3, 22) * 3 + 0.5)
    for column = 0, CELL - 1 do
      local deep = (isLeft and CELL - 1 - column or column) + rough
      local grain = Pixels.chance(math.floor(column / 3), math.floor((y * CELL + line) / 4), 8)
      local tone = deep < 1 and INK or deep < 3 and ROCK[1] or ROCK[grain < 0.3 and 2 or grain < 0.75 and 3 or 4]
      c:dot(tone, x * CELL + column, y * CELL + line)
    end
  end
end

-- A wall of dark stone with a frieze of gold.
local function wall(c, wide)
  for y = 0, 47 do
    for x = 0, wide - 1 do
      local row = math.floor(y / 8)
      local at, line = (x + row % 2 * 8) % 16, y % 8
      c:dot((line == 7 or at == 15) and WALL[4] or (line == 0 or at == 0) and WALL[2] or WALL[3], x, y)
    end
  end
  for _, y in ipairs({ 0, 38 }) do
    c:box(INK, 0, y, wide, 7)
    c:box(GOLD[1], 0, y + 1, wide, 1)
    c:box(GOLD[2], 0, y + 2, wide, 2)
    c:box(GOLD[3], 0, y + 4, wide, 2)
    for x = 4, wide - 1, 12 do c:box(INK, x, y + 3, 4, 1) end
  end
  c:box(WALL[4], 0, 45, wide, 2)
  c:box(LAVA[1], 0, 47, wide, 1)
end

local BANNER = {
  "GGGGGGGGGGGG", "gRRRRRRRRRRg", ".RRRRRYYRRR.", ".RRYYYYYYRR.", ".RRRRYRYYRR.", ".RRRRRRYYRR.", ".RRRRYYYRRR.",
  ".RRRYYYRRRR.", ".RRRYYRRYRR.", ".RRRYYYYYRR.", ".RRRRYYYRRR.", ".RRRRRRRRRR.", ".RRRYYYYRRR.", ".RRRRYYRRRR.",
  ".RRRRRRRRRR.", ".RrrrrrrrrR.", ".rrrrrrrrrr.", "..rrr..rrr..", "...r....r...",
}

-- Heads of dragons on the wall, that pour lava down into the crater: the
-- middle of each, and its left half.
CraterFloor.HEADS = { 72, 344 }
local HEAD = {
  "#.............", "##............", "#G#.......##..", "#GG#.....#AA#.", ".#GG#...#AAAA#", ".#gGG#.#AAhAAA",
  "..#gGG#AAhAAAh", "..#ggGAAAhAAhh", "...#ggAaAAAAhA", "...##aaAAAAAAA", ".##AAaaaAAAAAh", "#AAAA###aAAAhh",
  "#aAA#YYY#aAAhA", ".#aa#YRYY#AAAA", "..#aa#YYY#AAAA", ".#AAaa###aAAAh", "#AAAAAaaaaAAhA", "#aaAAAAAAAAAAA",
  ".##aaAAAAAAA#A", "..#aaaAAAAA##A", "...#aaaaAAAAAA", "...#a#########", "...#a#wLwLLLLL", "...#a#LLLLLLLL",
  "....##LLLLLLLL", ".....#LLLLLLLL",
}

local function heads(c)
  local inks = { ["#"] = INK, A = WALL[1], a = WALL[2], h = SLAB[1], G = GOLD[1], g = GOLD[2], Y = LAVA[4],
    R = LAVA[1], w = BLOCK[1], L = LAVA[4] }
  for _, x in ipairs(CraterFloor.HEADS) do
    for i, tone in ipairs({ INK, GOLD[2], GOLD[3], WALL[4] }) do
      c:box(tone, x - 21 + i, 6 + i, 42 - i * 2, 34 - i * 2)
    end
    for line, row in ipairs(HEAD) do
      for column = 1, #row do
        local tone = inks[row:sub(column, column)]
        if tone then
          c:dot(tone, x - 15 + column, 10 + line)
          c:dot(tone, x + 14 - column, 10 + line)
        end
      end
    end
    c:box(LAVA[3], x - 5, 36, 10, 12)
    c:box(LAVA[4], x - 3, 36, 6, 12)
    c:box(LAVA[5], x - 1, 36, 2, 12)
  end
end

local BODY = 74 -- how long the dragon of the relief is, from its head to its tail

local SNOUT = {
  "...G...G....", "....G.gG....", "....GGG.....", "..GGGGGGg...", ".GGGGGGGGg..", "GGG#GGGGGGg.", "GGGGGGGGGgg.",
  "gGGGGGGGgg..", ".##ggGGgg...", "gGGGgggg....", ".ggg..g.....", "g....g......",
}
local TALON = { ".GG", ".Gg", "GgG", "g.g" }

-- The bends of its body, thinner towards the tail, with scales and spikes.
local function body(c, left, top)
  for step = 0, BODY * 4 - 8 do
    local share = step / (BODY * 4)
    local x, y = left + 6 + step / 4, top + 14 + math.sin(share * 14 + 0.6) * (7 - share * 2)
    local half = math.max(0.6, 3.6 * (1 - share) ^ 0.7)
    for line = -math.ceil(half) - 1, math.ceil(half) + 1 do
      local isScale = (math.floor(x) + line) % 4 == 0
      local tone = math.abs(line) > half and GOLD[3] or line < -half * 0.3 and GOLD[1] or GOLD[isScale and 3 or 2]
      if step % 24 < 6 and line < -half and line > -half - 2.5 then tone = GOLD[1] end
      c:dot(tone, x, y + line)
    end
  end
end

-- A long dragon of gold carved on the wall, over CLAIR's place.
local function relief(c, left, top)
  local inks = { G = GOLD[1], g = GOLD[2], ["#"] = INK }
  for i, tone in ipairs({ INK, GOLD[3], BLUE[4], BLUE[3] }) do
    c:box(tone, left - 5 + i, top - 1 + i, BODY + 18 - i * 2, 30 - i * 2)
  end
  body(c, left, top)
  for _, at in ipairs({ { 17, 17 }, { 27, 13 }, { 49, 14 }, { 58, 12 } }) do
    c:stamp(TALON, inks, left + at[1], top + at[2])
  end
  c:stamp(SNOUT, inks, left, top + 9)
end

local function banners(c, columns)
  for _, x in ipairs(columns) do
    c:stamp(BANNER, { G = GOLD[1], g = GOLD[3], R = BLUE[2], r = BLUE[4], Y = GOLD[1] }, x, 12)
  end
end

-- The wall before us, from above.
local function front(c, wide, high)
  c:box(INK, 0, high - CELL, wide, CELL)
  c:box(GOLD[2], 0, high - CELL + 1, wide, 1)
  c:box(WALL[2], 0, high - CELL + 2, wide, 6)
  c:box(WALL[3], 0, high - CELL + 8, wide, 4)
end

local function base(c, floor, middle)
  local function at(x, y) return floor:letter(x, y) end
  wall(c, floor.wide)
  banners(c, { middle - 82, middle + 70 })
  relief(c, middle - 41, 8)
  heads(c)
  floor:cells(function(x, y, letter)
    if letter == "R" then return rock(c, x, y) end
    if letter == "E" then return face(c, x, y, at) end
    if not isFloor(letter) then return end
    slab(c, x, y)
    if at(x, y - 1):find("[BE]") then c:box(SLAB[4], x * CELL, y * CELL, CELL, 3) end
    if at(x, y + 1) == "o" then edge(c, x, y) end
    rim(c, x, y, at)
    if letter == "B" then block(c, x, y, at) elseif letter == "h" then hole(c, x, y) end
  end)
end

-- Of blue cloth with scales, from the door on.
local function carpet(c, x, y, w, h)
  c:box(INK, x, y, w, h)
  c:box(GOLD[2], x + 1, y + 1, w - 2, h - 1)
  c:box(BLUE[2], x + 3, y + 3, w - 6, h - 3)
  for line = y + 3, y + h - 1 do
    for column = x + 3, x + w - 4 do
      local row = math.floor((line - y) / 4)
      local across, down = (column - x + row % 2 * 4) % 8, (line - y) % 4
      local isEdge = down == 3 and across > 1 and across < 6 or down < 3 and (across == 0 or across == 7)
      if isEdge then c:dot(BLUE[3], column, line) elseif across == 3 and down == 0 then c:dot(BLUE[1], column, line) end
    end
  end
end

local CLAW = { "...#....", "..##..#.", ".###.##.", ".######.", "#######.", "###.####", ".##..###", "..#...#." }

-- The round stone where CLAIR stands.
local function seal(c, x, y)
  for line = -21, 21 do
    for i = -30, 30 do
      local far = math.sqrt((i * 0.72) ^ 2 + line * line)
      local tone = far <= 21 and (far > 20 and INK or far > 18 and GOLD[i + line < 0 and 1 or 2] or far > 17 and INK
        or far > 12 and BLUE[3] or far > 11 and GOLD[3] or BLUE[2])
      if tone then c:dot(tone, x + i, y + line) end
    end
  end
  c:stamp(CLAW, { ["#"] = GOLD[1] }, x - 4, y - 4)
end

local function below(c)
  local floor = CraterFloor.BELOW
  base(c, floor, 216)
  front(c, floor.wide, floor.high)
  seal(c, 216, 71)
  carpet(c, 192, 240, 32, 64)
end

local function above(c)
  base(c, CraterFloor.ABOVE, 208)
  front(c, CraterFloor.ABOVE.wide, CraterFloor.ABOVE.high)
end

-- A boulder that has come down on a pillar, its top as flat as a step.
local STEP = {
  "...##########...", ".##hhhhhhhhhH##.", "#hhhhhhhhhhhhHH#", "#hhhhhhhhhhhhHH#", "#hhhhhhhhhhhHHH#",
  "#hhhhhhhhhhHHHH#", "#hhhhhhhhhHHHHH#", "#hhhhhhhhhHHHHH#", "#HhhhhhhhHHHHHx#", "#HHHhhhHHHHHHxx#",
  "#HHHHHHHHHHHxxx#", "#xHHHHHHHHxxxxx#", "#xxxHHHHxxxxxxx#", ".##xxxxxxxxxx##.", "..O##xxxxxx##O..",
  "....OO####OO....",
}

local function steps()
  return Picture.draw(CELL, CELL * 2, function(c)
    c:box(HoleFloor.RGB, 0, 0, CELL, CELL * 2)
    for i = 0, 1 do
      c:stamp(STEP, { ["#"] = { 74, 49, 49 }, h = { 206, 189, 123 }, H = { 165, 148, 82 }, x = { 115, 99, 57 },
        O = LAVA[2] }, 0, i * CELL)
    end
  end)
end

-- `pieces`: those of src/Furniture.lua.
function CraterFloor.add(pieces)
  pieces.craterBelow = CraterFloor.BELOW:piece(below)
  pieces.craterAbove = CraterFloor.ABOVE:piece(above)
  pieces.craterSteps = { draw = steps, high = 2, flat = true, solid = { "=", "=" } }
  return pieces
end

return CraterFloor
