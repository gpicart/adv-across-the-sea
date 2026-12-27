-- What is walked in Olivine City's GYM: walks of steel around the great gear
-- of a foundry (src/FoundryDeep.lua), and the platform where JASMINE waits.
--
--   p  her platform    F  its front    s  its steps    g  a grating
--   .  plates    W  the wall (src/FoundryWall.lua)    R  pipes beside the room
--   o  nothing below
local folder = (...):gsub("[^.]+$", "")
local FoundryWall = require(folder .. "FoundryWall")
local HoleFloor = require(folder .. "HoleFloor")
local Pixels = require(folder .. "Pixels")

local FoundryFloor = {}

local CELL = 16
FoundryFloor.FLOOR = HoleFloor.new({
  "WWWWWWWWWWWWWWWWWWWWWWWWWWW",
  "WWWWWWWWWWWWWWWWWWWWWWWWWWW",
  "WWWWWWWWWWWWWWWWWWWWWWWWWWW",
  "WWWWWWWWWWWWWWWWWWWWWWWWWWW",
  "WWWWWWWWWWWWWWWWWWWWWWWWWWW",
  "WWWWWWWWWWWWWWWWWWWWWWWWWWW",
  "RRooooooooPPPPPPPooooooooRR",
  "RRooooooooPPPPPPPooooooooRR",
  "RRooooooooPPPPPPPooooooooRR",
  "RRooooooooFFsssFFooooooooRR",
  "RRoooooogggggggggggooooooRR",
  "RRooooooggoooooooggooooooRR",
  "RRooooooggoooooooggooooooRR",
  "RRooooooggoooooooggooooooRR",
  "RRooooooggoooooooggooooooRR",
  "RRooooooggoooooooggooooooRR",
  "RRoooooo...........ooooooRR",
  "RRoooooo...........ooooooRR",
  "RRoooooo...........ooooooRR",
  "RRooooooooo.....oooooooooRR",
  "RRooooooooo.....oooooooooRR",
}, "Psg.", "all")

-- Lamps on the corners of the walks: the middle of each, and its foot.
FoundryFloor.LAMPS = { { 132, 256 }, { 300, 256 }, { 132, 166 }, { 300, 166 }, { 164, 104 }, { 268, 104 } }

local INK = { 41, 41, 66 }
local STEEL = { { 247, 255, 255 }, { 214, 222, 239 }, { 181, 189, 214 }, { 140, 148, 181 }, { 99, 107, 140 },
  { 66, 74, 107 } }
local MINT = { { 214, 255, 239 }, { 132, 231, 198 }, { 74, 181, 156 }, { 41, 123, 115 } }
local AMBER = { { 255, 239, 173 }, { 255, 198, 74 }, { 214, 140, 41 } }

local function at(x, y) return FoundryFloor.FLOOR:letter(x, y) end
local function isEmpty(x, y) return at(x, y) == "o" end

local function bolt(c, x, y)
  c:box(STEEL[5], x, y, 2, 2)
  c:dot(STEEL[1], x, y)
end

-- Bars with gaps, by which one sees the gears.
local function grating(c, x, y)
  local left, top = x * CELL, y * CELL
  for line = 0, CELL - 1 do
    for column = 0, CELL - 1 do
      local isGap = column % 4 > 1 and line % 8 > 1
      local tone = line % 8 == 0 and 2 or line % 8 == 1 and 4 or column % 4 == 0 and 3 or 5
      if not isGap then c:dot(STEEL[tone], left + column, top + line) end
    end
  end
end

-- Plates of two cells, with the raised strokes that keep one from slipping.
local function plate(c, x, y)
  local left, top = x * CELL, y * CELL
  local isWarm = Pixels.chance(math.floor(x / 2), math.floor(y / 2), 4) < 0.35
  c:box(STEEL[isWarm and 4 or 3], left, top, CELL, CELL)
  for i = 0, 3 do
    for _, spot in ipairs({ { 2, 5, 1 }, { 10, 13, 1 }, { 10, 2, -1 }, { 2, 10, -1 } }) do
      local dx, dy = left + spot[1] + i, top + spot[2] - i * spot[3]
      c:dot(STEEL[isWarm and 3 or 2], dx, dy)
      c:dot(STEEL[isWarm and 5 or 4], dx, dy + 1)
    end
  end
  if x % 2 == 0 then c:box(STEEL[2], left, top, 1, CELL) else c:box(STEEL[5], left + 15, top, 1, CELL) end
  if y % 2 == 0 then c:box(STEEL[2], left, top, CELL, 1) else c:box(STEEL[5], left, top + 15, CELL, 1) end
end

local BEAM = 11 -- lines of the side of a walk that are seen

-- The side of a walk towards us: a beam with rivets and a line of warning.
local function beam(c, x, y)
  local left, top = x * CELL, (y + 1) * CELL
  c:box(STEEL[1], left, top - 1, CELL, 1)
  c:box(STEEL[5], left, top, CELL, BEAM)
  for line = 0, 3 do
    for column = 0, CELL - 1 do
      c:dot((column + line) % 8 < 4 and AMBER[line == 0 and 1 or 2] or INK, left + column, top + 1 + line)
    end
  end
  c:box(STEEL[4], left, top + 6, CELL, 1)
  c:box(INK, left, top + BEAM - 1, CELL, 1)
  bolt(c, left + 3, top + 7)
  bolt(c, left + 11, top + 7)
end

-- The borders at the other sides, with a rail.
local function rims(c, x, y)
  local left, top = x * CELL, y * CELL
  if isEmpty(x - 1, y) then
    c:box(INK, left - 1, top, 1, CELL)
    c:box(STEEL[1], left, top, 1, CELL)
    c:box(STEEL[3], left + 1, top, 1, CELL)
    c:box(STEEL[5], left + 2, top, 1, CELL)
  end
  if isEmpty(x + 1, y) then
    c:box(INK, left + CELL, top, 1, CELL)
    c:box(STEEL[2], left + 13, top, 1, CELL)
    c:box(STEEL[4], left + 14, top, 1, CELL)
    c:box(STEEL[5], left + 15, top, 1, CELL)
  end
  if isEmpty(x, y - 1) then
    c:box(INK, left, top - 1, CELL, 1)
    c:box(STEEL[1], left, top, CELL, 1)
    c:box(STEEL[4], left, top + 1, CELL, 1)
  end
end

-- The way with lights, from the door to the walks.
local function arrows(c)
  for _, y in ipairs({ 262, 278, 294, 310 }) do
    for i = 0, 4 do
      c:box(MINT[3], 215 - i * 2, y + i + 1, 2, 2)
      c:box(MINT[3], 215 + i * 2, y + i + 1, 2, 2)
      c:box(MINT[1], 215 - i * 2, y + i, 2, 1)
      c:box(MINT[1], 215 + i * 2, y + i, 2, 1)
    end
  end
end

local EDGE = { x = 160, y = 96, w = 112, h = 48 } -- her platform

-- How far a point is inside the crest: an octagon, as the MINERALBADGE.
local function octagon(dx, dy)
  dx, dy = math.abs(dx), math.abs(dy)
  return math.max(dx, dy, (dx + dy) * 0.72)
end

local function crest(c, x, y)
  for dy = -20, 20 do
    for dx = -20, 20 do
      local far = octagon(dx, dy)
      local isLit = dx + dy < 0
      local tone
      if far <= 19 then tone = MINT[4] end
      if far <= 18 then tone = isLit and MINT[1] or MINT[3] end
      if far <= 15 then tone = MINT[2] end
      if far <= 11 then tone = isLit and STEEL[4] or STEEL[1] end
      if far <= 9.5 then tone = dx < dy and STEEL[2] or STEEL[1] end
      c:dot(tone, x + dx, y + dy)
    end
  end
end

-- Polished steel that shines, with lines of light and the crest.
local function platform(c)
  local x, y, w, h = EDGE.x, EDGE.y, EDGE.w, EDGE.h
  for line = 0, h - 1 do
    for column = 0, w - 1 do
      local shine = (column + line) % 58
      c:dot(STEEL[(shine < 9 or shine > 12 and shine < 15) and 1 or 2], x + column, y + line)
    end
  end
  c:box(INK, x - 1, y, 1, h + CELL)
  c:box(INK, x + w, y, 1, h + CELL)
  for _, rim in ipairs({ { 0, 0, w, 2 }, { 0, 0, 2, h }, { w - 2, 0, 2, h } }) do
    c:box(STEEL[4], x + rim[1], y + rim[2], rim[3], rim[4])
  end
  for _, light in ipairs({ { 5, 4, w - 10, 2 }, { 5, h - 6, w - 10, 2 }, { 5, 4, 2, h - 8 },
    { w - 7, 4, 2, h - 8 } }) do
    c:box(MINT[2], x + light[1], y + light[2], light[3], light[4])
  end
  for _, spot in ipairs({ { 9, 9 }, { w - 11, 9 }, { 9, h - 11 }, { w - 11, h - 11 } }) do
    bolt(c, x + spot[1], y + spot[2])
  end
  crest(c, x + w / 2, y + 23)
end

-- The front of the platform, a cell high, and its three steps.
local function front(c)
  local x, y, w = EDGE.x, EDGE.y + EDGE.h, EDGE.w
  c:box(STEEL[1], x, y, w, 1)
  c:box(STEEL[4], x, y + 1, w, 14)
  c:box(STEEL[3], x, y + 2, w, 3)
  c:box(MINT[2], x, y + 7, w, 2)
  c:box(MINT[4], x, y + 9, w, 1)
  c:box(INK, x, y + 15, w, 1)
  for column = x + 6, x + w - 6, 14 do bolt(c, column, y + 11) end
  for i = 0, 3 do
    local top = y + i * 4
    c:box(STEEL[1], x + 32, top, 48, 1)
    c:box(STEEL[2], x + 32, top + 1, 48, 1)
    c:box(STEEL[3], x + 32, top + 2, 48, 1)
    c:box(STEEL[5], x + 32, top + 3, 48, 1)
  end
  for _, side in ipairs({ x + 30, x + 80 }) do
    c:box(INK, side, y, 2, 16)
    c:box(STEEL[2], side, y, 1, 15)
  end
end

local LAMP = {
  "..####..",
  ".#yYYy#.",
  "#yYWWYy#",
  "#yYWWYy#",
  "#yyYYyy#",
  "#dyyyyd#",
  ".######.",
  "..#ls#..",
  "..#ls#..",
  "..#ls#..",
  ".######.",
  "#lllsss#",
  "########",
}

local function lamps(c)
  local colors = { ["#"] = INK, y = AMBER[2], Y = AMBER[1], W = { 255, 255, 239 }, d = AMBER[3], l = STEEL[2],
    s = STEEL[4] }
  for _, one in ipairs(FoundryFloor.LAMPS) do c:stamp(LAMP, colors, one[1] - 4, one[2] - 12) end
end

local PAINT = { g = grating, ["."] = plate }

local function draw(c)
  local floor = FoundryFloor.FLOOR
  floor:cells(function(x, y, letter)
    local paint = PAINT[letter]
    if not paint then return end
    paint(c, x, y)
    rims(c, x, y)
    if isEmpty(x, y + 1) then beam(c, x, y) end
  end)
  arrows(c)
  FoundryWall.draw(c, floor.wide, floor.high)
  platform(c)
  front(c)
  lamps(c)
end

-- `pieces`: those of src/Furniture.lua.
function FoundryFloor.add(pieces)
  pieces.foundry = FoundryFloor.FLOOR:piece(draw)
  return pieces
end

return FoundryFloor
