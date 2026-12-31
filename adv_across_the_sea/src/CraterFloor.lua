-- The two floors of Blackthorn City's GYM: slabs of stone over a crater full
-- of lava.  Above there are holes where boulders are pushed down, and each is
-- then a step to cross.
--
--   .  floor   B  a block of stone   h  a hole one falls down by
--   E  the face of a higher floor    o  lava     W  a wall   R  rock
local folder = (...):gsub("[^.]+$", "")
local CraterWall = require(folder .. "CraterWall")
local GymRoom = require(folder .. "GymRoom")
local HoleFloor = require(folder .. "HoleFloor")
local Picture = require(folder .. "Picture")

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

local INK, GOLD = { 49, 41, 66 }, GymRoom.GOLD
local SLAB = { { 173, 173, 206 }, { 148, 148, 181 }, { 123, 123, 156 }, { 90, 90, 123 } }
local BLOCK = { { 222, 222, 239 }, { 198, 198, 222 }, SLAB[1] }
local GAP, SCRATCH = { { 115, 115, 148 }, { 90, 90, 123 } }, { 115, 115, 148 }
local BLUE = { { 99, 148, 222 }, { 66, 115, 198 }, { 49, 90, 165 } }
local FRONT = { { SLAB[4], 0, 10 }, { SLAB[3], 1, 3 }, { { 132, 74, 82 }, 7, 3 }, { INK, 0, 1 }, { INK, 10, 1 },
  { INK, 4, 6, 7, 1 } }

-- The tones of the lava: by itself, its waves, what shines, what is dark; and
-- those of its bubbles, two, and of its shores.
local LAVA = { { 222, 99, 66 }, { 239, 140, 74 }, { 255, 198, 107 }, { 198, 82, 66 },
  bright = { 255, 198, 107 }, spark = { 255, 247, 189 }, shore = { 148, 57, 57 } }
local FAR = { { 148, 57, 66 }, { 173, 74, 66 }, { 206, 107, 74 }, { 123, 49, 66 },
  bright = { 206, 107, 74 }, spark = { 231, 148, 90 }, shore = { 99, 41, 57 } } -- seen from the floor above

local WAVES = {
  "..........####..................", "......####....###...............", ".....#...........##.............",
  "....#..............#............", "....#..............#......####..", ".....##..........##......#....##",
  ".......###....###.......#.......", "..........####..........#.......", "........................##......",
  "..........................##....", "...~~~~~....................####", "..~~~~~~~.......................",
  "...~~~~.........................", "................~~~~~...........", "...............~~~~~~~..........",
  "................~~~~............",
}
local WAVE = { ["."] = 1, ["#"] = 2, ["~"] = 4 }

local function lava(c, tones)
  c:tiles("oR.EWhB", function(x, y)
    local column, row = math.floor(x / CELL), math.floor(y / CELL)
    local at = (x % CELL + column % 2 * 16 + row % 2 * 8) % 32
    return tones[WAVE[WAVES[y % CELL + 1]:sub(at + 1, at + 1)]]
  end)
end

local function slabs(x, y)
  local column, line = x % CELL, y % CELL
  if column == 0 or line == 0 or column + line > 28 then return SLAB[3] end
  return (column == 1 or line == 1) and SLAB[1] or SLAB[2]
end

-- A dark stone where four slabs meet, and scratches.
local function studs(c, isBare)
  c:cells(".", function(x, y, left, top)
    if isBare(x, y) then return end
    local isMiddle = c:is(".", x - 1, y) and c:is(".", x, y - 1) and c:is(".", x - 1, y - 1)
    if (x + y) % 2 == 0 and isMiddle then
      for line = -4, 3 do
        local wide = 4 - math.floor(math.abs(line + 0.5))
        c:box(GAP[2], left - wide, top + line, wide * 2, 1)
        c:box(GAP[1], left - wide + 1, top + line, wide * 2 - 2, 1)
      end
    end
    if GymRoom.pick(x, y, 9) == 0 then
      c:line(SCRATCH, left + 6, top + 9, left + 11, top + 6)
      c:dot(SLAB[1], left + 7, top + 10)
    end
  end)
end

-- The face of a higher floor, of two rows of bricks.
local function faces(c)
  c:cells("E", function(x, y, left, top)
    c:boxes({ { SLAB[4], 0, 0, 16, 16 }, { SLAB[1], 0, 0, 16, 2 }, { SLAB[3], 0, 2, 16, 5 }, { INK, 0, 8, 16, 1 },
      { SLAB[3], 0, 9, 16, 5 }, { INK, 0, 15, 16, 1 }, { INK, 7, 2, 1, 6 }, { INK, 15, 9, 1, 6 } }, left, top)
    if not c:is(".E", x - 1, y) then c:box(INK, left, top, 1, CELL) end
    if not c:is(".E", x + 1, y) then c:box(INK, left + 15, top, 1, CELL) end
  end)
end

-- Gold where a floor ends.
local function borders(c)
  c:cells(".", function(x, y, left, top)
    if not c:is("oE", x, y + 1) then return end
    c:box(GOLD[2], left, top + 13, CELL, 2)
    c:box(GOLD[3], left, top + 15, CELL, 1)
  end)
end

local STONE = { "...kkkkk...", ".kkaaaabkk.", "kaaabbabbbk", "kabbbbbbcck", "lkkbccckkkl", ".lllllllll." }
local BUBBLE = { ".hhh.", "hwhhh", "hhhhh", ".hhh." }

local function floating(c, tones)
  local colors = { k = { 66, 33, 49 }, a = { 132, 82, 90 }, b = { 107, 66, 82 }, c = { 82, 49, 66 }, l = tones.bright }
  c:cells("o", function(x, y, left, top)
    local kind = GymRoom.pick(x, y, 17)
    if not (c:is("o", x + 1, y) and c:is("oR", x, y - 1) and c:is("o", x, y + 1)) then return end
    if kind == 0 then c:stamp(STONE, colors, left + 4, top + 5) end
    if kind == 5 or kind == 9 then c:stamp(BUBBLE, { h = tones.bright, w = tones.spark }, left + 6, top + 6) end
  end)
end

-- The carpet from the door, with scales, and the ring where CLAIR waits.
local function carpet(c)
  for y = 16 * CELL, 19 * CELL - 1 do
    for x = 0, 31 do
      local column, line = (x + math.floor(y / 4) % 2 * 4) % 8, y % 4
      local isScale = math.abs(column - 3.5) == line + 0.5
      local tone = isScale and 3 or line == 2 and (column == 3 or column == 4) and 1 or 2
      c:dot((x < 2 or x > 29) and GOLD[2] or BLUE[tone], 192 + x, y)
    end
  end
  for _, ring in ipairs({ { INK, 24, 15 }, { GOLD[2], 23, 14 }, { BLUE[2], 20, 12 }, { BLUE[1], 17, 9 },
    { BLUE[2], 15, 8 } }) do c:oval(ring[1], 216, 70, ring[2], ring[3]) end
end

local function holes(c)
  c:cells("h", function(_, _, left, top)
    for line = 0, 15 do
      for column = 0, 15 do
        local toSide, toEnd = math.min(column, 15 - column), math.min(line, 15 - line)
        local tone = (toSide == 0 or toEnd == 0 or toSide + toEnd < 3) and INK or line < 5 and { 82, 49, 66 }
          or (column + line * 3) % 11 == 0 and FAR[3] or FAR[2]
        c:dot(tone, left + column, top + line)
      end
    end
  end)
end

-- A block, its top and its face; those together are one.  It stays in its own
-- cell: drawn over the one behind, who stands there would seem to be on it.
local function block(c, x, y, left, top)
  local isLeft, isRight = c:is("B", x - 1, y), c:is("B", x + 1, y)
  c:box(BLOCK[2], left, top, CELL, CELL)
  if not c:is("B", x, y - 1) then c:boxes({ { INK, 0, 0, CELL, 1 }, { BLOCK[1], 0, 1, CELL, 1 } }, left, top) end
  c:box(BLOCK[3], left + 4, top + 4, 7, 1)
  if c:is("B", x, y + 1) then
    c:box(BLOCK[3], left + 4, top + 12, 7, 1)
  else
    c:boxes({ { INK, 0, 8, CELL, 1 }, { SLAB[3], 0, 9, CELL, 6 }, { SLAB[4], 0, 13, CELL, 2 }, { INK, 0, 15, CELL, 1 },
      { INK, 7, 9, 1, 6 } }, left, top)
  end
  if not isLeft then c:box(INK, left, top, 1, CELL) end
  if not isRight then
    c:box(INK, left + 15, top, 1, CELL)
    c:shade(left + CELL, top + 2, 3, CELL - 2)
  end
end

local function ground(c, tones, isBare)
  lava(c, tones)
  c:tiles(".", slabs)
  c:rims(".EB", INK, SLAB[1], c:front(FRONT, INK, 11, 5, { 0.8, 0.72, 0.72 }))
  faces(c)
  studs(c, isBare)
  borders(c)
  floating(c, tones)
end

local function below(c)
  ground(c, LAVA, function(x, y) return y < 6 and x < 16 or y >= 16 and x >= 12 and x <= 14 end)
  carpet(c)
  CraterWall.draw(c, LAVA)
end

local function above(c)
  ground(c, FAR, function() return false end)
  CraterWall.draw(c, FAR)
  holes(c)
  c:cells("B", function(x, y, left, top) block(c, x, y, left, top) end)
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
        O = LAVA.bright }, 0, i * CELL)
    end
  end)
end

-- `pieces`: those of src/Furniture.lua.
function CraterFloor.add(pieces)
  pieces.craterBelow = GymRoom.piece(CraterFloor.BELOW, below)
  pieces.craterAbove = GymRoom.piece(CraterFloor.ABOVE, above)
  pieces.craterSteps = { draw = steps, high = 2, flat = true, solid = { "=", "=" } }
  return pieces
end

return CraterFloor
