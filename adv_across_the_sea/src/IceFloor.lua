-- The room of Mahogany Town's GYM: a frozen lake, with snow at the door.  On
-- the ice the player slides until a rock or some snow stops them.  With the
-- trainers of src/PlaceMahoganyGym.lua where they are there is always a way on
-- (adv_across_the_sea/tests/ice_floor_test.lua).
--
--   .  snow   i  ice   R  a rock   T  snow under a fir   W  a wall
--   S  a bank of snow, up to the water that is not frozen: o   K  ice at the
--   sides of the room
local folder = (...):gsub("[^.]+$", "")
local GymRoom = require(folder .. "GymRoom")
local HoleFloor = require(folder .. "HoleFloor")
local IceWall = require(folder .. "IceWall")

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

local INK, EDGE = { 49, 82, 148 }, { 123, 173, 222 }
local WATER = { { 99, 148, 222 }, { 74, 123, 198 }, { 57, 99, 173 } }
local ICE = { { 206, 247, 255 }, { 173, 231, 247 }, { 140, 206, 231 } }
local SNOW = { { 255, 255, 255 }, { 231, 239, 255 }, { 206, 222, 247 } }
local GLINT, DIM, FISH = { 239, 255, 255 }, { 123, 181, 214 }, { 132, 189, 222 }

function IceFloor.letter(x, y) return IceFloor.FLOOR:letter(x, y) end

local function water(x, y)
  local column, line = (x + math.floor(y / CELL) % 2 * 8) % CELL, y % CELL
  local isCrest = line == 4 and column > 1 and column < 7 or line == 5 and (column == 1 or column == 7)
    or line == 11 and column > 8 and column < 13
  return WATER[isCrest and 1 or 2]
end

local function ice(x, y)
  local across = (x % CELL + y % CELL) % CELL
  if across == 4 or across == 5 or across == 7 then return ICE[1] end
  return (x % CELL == 0 or y % CELL == 0) and ICE[3] or ICE[2]
end

local DENTS = { ["3,4"] = true, ["4,5"] = true, ["5,5"] = true, ["6,4"] = true, ["10,11"] = true, ["11,12"] = true,
  ["12,12"] = true, ["13,11"] = true }

local function snow(x, y) return SNOW[DENTS[x % CELL .. "," .. y % CELL] and 2 or 1] end

-- The sides of a cell: the next one, its shade and its line.
local SIDES = { { 0, -1, { 0, 0, 16, 2 }, { 0, 0, 16, 1 } }, { 0, 1, { 0, 13, 16, 3 }, { 0, 15, 16, 1 } },
  { -1, 0, { 0, 0, 2, 16 }, { 0, 0, 1, 16 } }, { 1, 0, { 14, 0, 2, 16 }, { 15, 0, 1, 16 } } }

local function box(c, rgb, left, top, at) c:box(rgb, left + at[1], top + at[2], at[3], at[4]) end

-- The snow ends on the ice with a soft edge and round corners.
local function snowEdge(c, x, y, left, top)
  for _, side in ipairs(SIDES) do
    if c:is("iR", x + side[1], y + side[2]) then
      box(c, SNOW[3], left, top, side[3])
      box(c, EDGE, left, top, side[4])
    end
  end
end

local function snowCorners(c, x, y, left, top)
  for right = 0, 1 do
    for low = 0, 1 do
      if c:is("iR", x + right * 2 - 1, y) and c:is("iR", x, y + low * 2 - 1) then
        for i = 0, 3 do
          for j = 0, 3 - i do
            c:dot(i + j < 3 and ICE[2] or EDGE, left + (right == 1 and 15 - i or i), top + (low == 1 and 15 - j or j))
          end
        end
      end
    end
  end
end

local function bank(c, x, y, left, top)
  local isLeft = c:is("o", x - 1, y)
  c:box({ 99, 132, 189 }, isLeft and left or left + 15, top, 1, CELL)
  c:box(SNOW[3], isLeft and left + 1 or left + 12, top, 3, CELL)
  c:box(WATER[3], isLeft and left - 5 or left + CELL, top, 5, CELL)
end

local ROCK = { "......kkkk......", "....kkWWWWkk....", "...kWWWWWWWWk...", "..kWWWWwWWWWwk..", ".kWWWWWWWWwwwsk.",
  ".kWWwWWWWwwwssk.", "kwWWaWWwwawsaack", "kwaaaaawaaaabbck", "kaaaaaaaaabbbcck", "kaabaaabbbbbbcck",
  "kaabbaabbbbbcccc", ".kabbbbbbbccccd.", ".kbbbbbcccccddk.", "..kcccccccdddk..", "...kkddddddkk...",
  ".....kkkkkk....." }
local ROCKS = { k = INK, W = SNOW[1], w = SNOW[2], s = SNOW[3], a = { 148, 206, 239 }, b = { 107, 165, 222 },
  c = { 82, 132, 198 }, d = { 66, 107, 173 } }

local function ground(c)
  c:tiles("oWK", water)
  c:tiles("iR", ice)
  c:tiles(".TS", snow)
  c:cells(".TS", function(x, y, left, top) snowEdge(c, x, y, left, top) end)
  c:cells("S", function(x, y, left, top) bank(c, x, y, left, top) end)
  c:cells("R", function(_, _, left, top) c:stamp(ROCK, ROCKS, left, top) end)
  c:cells("S", function(x, y, left, top)
    if y % 3 == 1 then IceWall.crystals(c, left + 2, top + 1, x > 13) end
  end)
end

-- Only on the ice: `c` for what is under it.
local function under(c)
  return { dot = function(_, rgb, x, y)
    if c:is("i", math.floor(x / CELL), math.floor(y / CELL)) then c:dot(rgb, x, y) end
  end }
end

local SHAPE = { "....##....#..", "..#######.##.", ".###########.", "############.", ".###########.",
  "..#######.##.", "....##....#.." }

local function fish(c, x, y, isTurned)
  for line, row in ipairs(SHAPE) do
    row = isTurned and row:reverse() or row
    for i = 0, #row * 2 - 1 do
      local at = math.floor(i / 2) + 1
      if row:sub(at, at) == "#" then under(c):dot(FISH, x + i, y + line - 1) end
    end
  end
end

local CRACKS = { { { 146, 84 }, { 154, 92 }, { 152, 100 }, { 166, 112 }, { 178, 110 } }, { { 154, 92 }, { 166, 90 } },
  { { 240, 150 }, { 228, 160 }, { 232, 172 }, { 218, 184 }, { 204, 180 } }, { { 232, 172 }, { 246, 178 } },
  { { 150, 226 }, { 164, 220 }, { 172, 230 }, { 188, 226 } }, { { 262, 84 }, { 254, 92 }, { 258, 102 } } }

local function cracks(c)
  for _, points in ipairs(CRACKS) do
    for i = 2, #points do
      local from, to = points[i - 1], points[i]
      c.line(under(c), DIM, from[1], from[2] + 1, to[1], to[2] + 1)
      c.line(under(c), SNOW[1], from[1], from[2], to[1], to[2])
    end
  end
end

local BUBBLES = { { 168, 72 }, { 232, 120 }, { 200, 200 }, { 150, 170 }, { 262, 126 }, { 244, 206 }, { 180, 92 } }
local PRINTS = { { 196, 284 }, { 200, 277 }, { 196, 270 }, { 202, 263 }, { 236, 276 }, { 232, 270 } }

local function marks(c)
  c:cells(".TS", function(x, y, left, top)
    snowCorners(c, x, y, left, top)
    if GymRoom.pick(x, y, 5) == 0 then
      c:box(SNOW[3], left + 5, top + 6, 5, 1)
      c:box(SNOW[3], left + 8, top + 8, 3, 1)
    end
  end)
  fish(c, 184, 152)
  fish(c, 150, 202, true)
  fish(c, 216, 120, true)
  cracks(c)
  for _, one in ipairs(BUBBLES) do
    c:boxes({ { GLINT, 0, 0, 2, 1 }, { DIM, 1, 1, 1, 1 }, { GLINT, 4, 3, 1, 1 } }, one[1], one[2])
  end
  for _, one in ipairs(PRINTS) do c:box(SNOW[3], one[1], one[2], 2, 2) end
end

-- Ice that floats: its middle, and half its width and height.
local FLOES = { { 40, 80, 16, 8 }, { 76, 140, 13, 7 }, { 34, 196, 15, 8 }, { 80, 250, 16, 8 }, { 44, 286, 12, 6 },
  { 376, 76, 14, 7 }, { 332, 128, 15, 8 }, { 382, 186, 13, 7 }, { 340, 236, 16, 8 }, { 384, 280, 13, 6 } }
local SEAL = { "...kkkk...", "..kwwbbk..", ".kwbbbbbk.", ".kbkbbkbk.", ".kbbkkbbk.", "kkbwwwwbkk", "WWWWWWWWWW" }

local function lake(c)
  for _, one in ipairs(FLOES) do
    local x, y, wide, high = unpack(one)
    c:oval(WATER[3], x, y + 4, wide + 1, high)
    c:oval(EDGE, x, y + 2, wide, high)
    c:oval(SNOW[3], x, y + 1, wide - 1, high - 1)
    c:oval(SNOW[1], x, y - 1, wide - 1, high - 1.5)
    c:box(SNOW[3], x - 3, y, 6, 1)
  end
  for i, one in ipairs({ { 58, 108 }, { 352, 204 }, { 24, 238 } }) do
    c:placed(SEAL, { k = { 57, 74, 115 }, w = { 239, 247, 255 }, b = { 189, 206, 231 }, W = { 165, 206, 247 } },
      one[1], one[2], i > 1)
  end
end

local function draw(c)
  ground(c)
  marks(c)
  IceWall.draw(c)
  lake(c)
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
  pieces.iceRoom = GymRoom.piece(IceFloor.FLOOR, draw)
  pieces.iceRoom.solid = solids()
  return pieces
end

return IceFloor
