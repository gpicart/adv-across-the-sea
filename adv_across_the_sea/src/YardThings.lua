-- The pieces of a house's yard (docs/dev/house-plan.md): the beds, the pen
-- and what is in it, the mat at the back door, and the houses that stand
-- between the yard and the street (src/RowHomes.lua).
local folder = (...):gsub("[^.]+$", "")
local HarbourHomes = require(folder .. "HarbourHomes")
local HoneyTree = require(folder .. "HoneyTree")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local INK, WHITE = Parts.INK, Parts.WHITE
local SOIL = { { 206, 156, 107 }, { 173, 115, 74 }, { 140, 90, 57 }, { 107, 66, 49 } }
local WOOD = { { 247, 214, 156 }, { 222, 173, 107 }, { 173, 123, 74 }, { 115, 74, 57 } }
local Yard = {}

-- A bed of earth: a round heap in a darker ring, with furrows.
local function bed()
  return Picture.draw(16, 16, function(c)
    c:box(SOIL[4], 2, 2, 12, 13) c:box(SOIL[4], 1, 3, 14, 11)
    c:box(SOIL[2], 2, 3, 12, 11)
    for line = 4, 12, 3 do c:box(SOIL[1], 3, line, 10, 1) c:box(SOIL[3], 3, line + 1, 10, 1) end
    c:box(SOIL[3], 2, 13, 12, 1)
  end)
end

local function post(c, x, y, h)
  c:box(INK, x, y, 6, h) c:box(WOOD[2], x + 1, y + 1, 4, h - 2)
  c:box(WOOD[1], x + 1, y + 1, 4, 3) c:box(WOOD[3], x + 4, y + 4, 1, h - 5)
end
local function rail(c, x, y, w)
  c:box(INK, x, y, w, 4) c:box(WOOD[1], x, y + 1, w, 1) c:box(WOOD[3], x, y + 2, w, 1)
end
local function across(left, right)
  return function()
    return Picture.draw(16, 16, function(c)
      local from, to = left and 0 or 5, right and 16 or 11
      rail(c, from, 4, to - from) rail(c, from, 9, to - from)
      post(c, 5, 1, 14)
    end)
  end
end
local function side()
  return Picture.draw(16, 16, function(c)
    c:box(INK, 6, 0, 4, 16) c:box(WOOD[1], 7, 0, 1, 16) c:box(WOOD[3], 8, 0, 1, 16)
    post(c, 5, 1, 13)
  end)
end
local function board()
  return Picture.draw(16, 16, function(c)
    c:box(INK, 6, 10, 4, 6) c:box(WOOD[3], 7, 10, 2, 5)
    c:box(INK, 1, 1, 14, 10) c:box(WOOD[2], 2, 2, 12, 8) c:box(WOOD[1], 2, 2, 12, 2)
    c:box(WOOD[4], 4, 5, 8, 1) c:box(WOOD[4], 4, 7, 6, 1)
  end)
end
-- At the back door, which the roof hides: as wide as the path, and up in its
-- cell, for the roof covers the lower part.
function Yard.mat()
  return Picture.draw(32, 16, function(c)
    c:box(INK, 1, 0, 30, 11) c:box({ 90, 148, 206 }, 2, 1, 28, 9) c:box({ 148, 198, 239 }, 3, 2, 26, 7)
    c:box({ 90, 148, 206 }, 4, 3, 24, 5)
    for i = 0, 3 do c:box(WHITE, 12 + i, 4 + i, 8 - i * 2, 1) end
  end)
end
-- What of the house is over the edge of Route 40's map, on the next one's.
local function roofTop()
  local house = HarbourHomes.nest()
  local over, pixels = house.height - 64, {}
  for y = 0, over - 1 do
    for x = 0, house.width - 1 do pixels[(16 - over + y) * house.width + x] = house.pixels[y * house.width + x] end
  end
  return { width = house.width, height = 16, pixels = pixels }
end
function Yard.add(all)
  all.beachHouse = { cells = { 4, 4 }, high = 5, draw = HarbourHomes.nest }
  all.beachHouseTop = { cells = { 4, 0 }, high = 1, draw = roofTop }
  all.nest = { cells = { 4, 5 }, high = 5, draw = HarbourHomes.nest }
  all.backMat = { cells = { 2, 1 }, high = 1, flat = true, draw = Yard.mat }
  all.bed = { cells = { 1, 1 }, high = 1, flat = true, draw = bed }
  all.rail = { cells = { 1, 1 }, high = 1, draw = across(true, true) }
  all.railLeft = { cells = { 1, 1 }, high = 1, draw = across(false, true) }
  all.railRight = { cells = { 1, 1 }, high = 1, draw = across(true, false) }
  all.railSide = { cells = { 1, 1 }, high = 1, draw = side }
  all.honeyTree = { cells = { 2, 1 }, high = 3, draw = HoneyTree.draw }
  all.penSign = { cells = { 1, 1 }, high = 1, draw = board }
  return require(folder .. "RowHomes").add(all)
end
return Yard
