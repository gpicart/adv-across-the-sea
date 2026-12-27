-- The room of Mahogany Town's GYM: a frozen lake, with snow at the door.  On
-- the ice, which is see-through (src/LakeDeep.lua has what is under it), the
-- player slides until a rock or some snow stops them.  With the
-- trainers of src/PlaceMahoganyGym.lua where they are there is always a way on
-- (adv_across_the_sea/tests/ice_floor_test.lua).
--
--   .  snow   i  ice   R  a rock   T  snow under a fir   W  a wall
--   S  a bank of snow, up to the water that is not frozen: o   K  rock
local folder = (...):gsub("[^.]+$", "")
local FrostPieces = require(folder .. "FrostPieces")
local HoleFloor = require(folder .. "HoleFloor")
local IceWall = require(folder .. "IceWall")
local Pixels = require(folder .. "Pixels")

local IceFloor = {}

local CELL = 16
IceFloor.TOP = 3 -- the first row, below the wall
IceFloor.FLOOR = HoleFloor.new({
  "WWWWWWWWWWWWWWWWWWWWWWWWWW",
  "WWWWWWWWWWWWWWWWWWWWWWWWWW",
  "WWWWWWWWWWWWWWWWWWWWWWWWWW",
  "KooooooS.iiiii.iRiSooooooK",
  "KooooooSiiiiiiiiRiSooooooK",
  "KooooooSiRi.i.iiiiSooooooK",
  "KooooooSiRiiii.iiiSooooooK",
  "KooooooSiRiiiiiiiiSooooooK",
  "KooooooSiRii.iiii.SooooooK",
  "KooooooS.iiiiiiiRiSooooooK",
  "KooooooSiiiiiiiiRiSooooooK",
  "KooooooSiR.ii.iii.SooooooK",
  "KooooooSiRiiiii.iiSooooooK",
  "KooooooSiRiiiiiiRiSooooooK",
  "KooooooSiRi.ii.iRiSooooooK",
  "KooooooSiR.T..T.RiSooooooK",
  "KooooooSiR.T..T.RiSooooooK",
  "KooooooS.i......i.SooooooK",
  "KooooooSii......iiSooooooK",
  "WWWWWWWWWWWWWWWWWWWWWWWWWW",
}, ".i", "all")

local INK = { 49, 82, 132 }
local SNOW = { { 255, 255, 255 }, { 231, 239, 255 }, { 206, 222, 247 }, { 165, 189, 231 } }
local ROCK = { { 206, 239, 255 }, { 132, 189, 231 }, { 90, 148, 206 }, { 66, 107, 173 } }
local EDGE = { 74, 132, 198 } -- of the ice, where snow lies on it

function IceFloor.letter(x, y) return IceFloor.FLOOR:letter(x, y) end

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

local INSET = 5 -- the snow of a cell is as round as if it grew from this far inside it

local SOFT = 0.5 -- the less, the rounder where two banks meet

-- How far a pixel is from the snow nearest to it.
local function toSnow(px, py)
  local cx, cy, near = math.floor(px / CELL), math.floor(py / CELL), 0
  for y = cy - 1, cy + 1 do
    for x = cx - 1, cx + 1 do
      local letter = IceFloor.letter(x, y)
      if letter ~= "" and not letter:find("[iRo]") then
        local dx = math.max(x * CELL + INSET - px, 0, px - x * CELL - CELL + 1 + INSET)
        local dy = math.max(y * CELL + INSET - py, 0, py - y * CELL - CELL + 1 + INSET)
        near = near + math.exp(-SOFT * math.sqrt(dx * dx + dy * dy))
      end
    end
  end
  return near > 0 and -math.log(near) / SOFT or CELL
end

-- The snow of a cell goes on a little over the ice beside it.
local function banks(c, x, y)
  for py = y * CELL, y * CELL + CELL - 1 do
    for px = x * CELL, x * CELL + CELL - 1 do
      local reach = INSET + 2.6 + Pixels.rough(px + py * 0.6, 3, 8) * 1.5 + Pixels.rough(px * 0.5 - py, 4, 8) * 1.2
      local over = toSnow(px, py) - reach
      c:dot(over < -1 and SNOW[2] or over < 0 and SNOW[4] or over < 1 and EDGE or nil, px, py)
    end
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

-- The rock of the cave with snow on it, at the sides.
local function rock(c, x, y)
  for line = 0, CELL - 1 do
    local rough = math.floor(Pixels.rough(y * CELL + line, x + 3, 22) * 3 + 0.5)
    for column = 0, CELL - 1 do
      local deep = (x == 0 and CELL - 1 - column or column) + rough
      local grain = Pixels.chance(math.floor(column / 3), math.floor((y * CELL + line) / 4), 8)
      local tone = deep < 1 and INK or deep < 4 and SNOW[1] or deep < 5 and SNOW[4] or ROCK[grain < 0.4 and 3 or 4]
      c:dot(tone, x * CELL + column, y * CELL + line)
    end
  end
end

-- The wall before us, from above.
local function front(c, wide, high)
  c:box(SNOW[1], 0, high - CELL, wide, 5)
  c:box(SNOW[3], 0, high - CELL + 5, wide, 1)
  c:box(ROCK[2], 0, high - CELL + 6, wide, 3)
  c:box(ROCK[3], 0, high - CELL + 9, wide, 3)
  c:box(INK, 0, high - CELL + 12, wide, 4)
end

local function cell(c, x, y, letter)
  if letter == "i" or letter == "R" or letter == "o" then banks(c, x, y) end
  if letter == "R" then
    boulder(c, x, y)
  elseif letter == "K" then
    rock(c, x, y)
  elseif letter:find("[.TS]") then
    snow(c, x, y)
  end
end

local MIDDLE = 216 -- of the waterfall, behind PRYCE

-- Crystals on the banks, between the lake and the water: where their foot is,
-- and which cluster.
local CRYSTALS = { { 119, 86, 1 }, { 122, 134, 3 }, { 118, 182, 2 }, { 121, 238, 1 }, { 118, 284, 3 },
  { 297, 74, 3 }, { 295, 120, 2 }, { 298, 170, 1 }, { 294, 214, 3 }, { 296, 262, 2 } }

local function draw(c)
  local floor = IceFloor.FLOOR
  floor:cells(function(x, y, letter) cell(c, x, y, letter) end)
  IceWall.draw(c, floor.wide, MIDDLE)
  front(c, floor.wide, floor.high)
  for _, one in ipairs(CRYSTALS) do FrostPieces.crystals(c, one[1], one[2], one[3]) end
end

-- What each cell does: rows for `solid` in src/Furniture.lua.
local function solids()
  local out = {}
  IceFloor.FLOOR:cells(function(_, y, letter)
    out[y + 1] = (out[y + 1] or "") .. (letter:find("[.i]") and letter or "#")
  end)
  return out
end

-- `pieces`: those of src/Furniture.lua.
function IceFloor.add(pieces)
  pieces.iceRoom = IceFloor.FLOOR:piece(draw)
  pieces.iceRoom.solid = solids()
  return pieces
end

return IceFloor
