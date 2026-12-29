-- Celadon City's row houses, as they are seen from the yard of the one to buy
-- (docs/dev/house-plan.md): a flat roof and two floors in green tiles.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local INK, GRAY = Parts.INK, Parts.GRAY
local ROOF = { { 222, 222, 165 }, { 181, 189, 132 }, { 148, 156, 99 }, { 123, 132, 82 } }
local WALL = { { 173, 222, 189 }, { 140, 198, 165 }, { 107, 165, 140 }, { 82, 132, 115 } }
local WOOD = { { 222, 173, 107 }, { 181, 132, 82 }, { 140, 99, 66 } }
local RowHomes = {}

local WIDE, HIGH, EAVES = 64, 72, 34 -- the line its wall begins at

local function roof(c)
  c:box(INK, 0, 0, WIDE, EAVES)
  c:box(ROOF[1], 1, 1, WIDE - 2, EAVES - 3)
  c:box(GRAY, 5, 5, 54, 24)
  c:box(ROOF[2], 6, 6, 52, 22)
  for x = 13, 50, 9 do c:box(ROOF[3], x, 6, 1, 22) end
  for y = 13, 21, 8 do c:box(ROOF[3], 6, y, 52, 1) end
  c:box(ROOF[4], 6, 6, 52, 1)
  c:box(ROOF[4], 6, 6, 1, 22)
end

-- The hut the stairs come out of, and the dark way into it.
local function hut(c, x)
  c:box(INK, x, 2, 20, 21)
  c:box(ROOF[1], x + 1, 3, 18, 14)
  c:box(ROOF[4], x + 1, 17, 18, 5)
  c:box(ROOF[2], x + 1, 17, 18, 1)
  c:box(INK, x + 4, 5, 12, 11)
  c:box({ 90, 99, 132 }, x + 5, 6, 10, 9)
  c:box({ 49, 57, 90 }, x + 6, 9, 8, 6)
end

local function wall(c)
  c:box(INK, 0, EAVES, WIDE, HIGH - EAVES)
  c:box(WALL[2], 1, EAVES + 1, WIDE - 2, HIGH - EAVES - 2)
  c:box(WALL[4], 1, EAVES + 1, WIDE - 2, 1)
  for y = EAVES + 4, HIGH - 8, 2 do
    for x = 5, WIDE - 6, 2 do c:dot(WALL[3], x, y) end
  end
  c:box(WALL[1], 1, EAVES + 2, 2, HIGH - EAVES - 3)
  c:box(WALL[3], WIDE - 3, EAVES + 2, 2, HIGH - EAVES - 3)
  c:box(WALL[3], 1, HIGH - 5, WIDE - 2, 4)
  c:box(WALL[4], 1, HIGH - 5, WIDE - 2, 1)
end

-- Its door is on the second cell.
local function entrance(c)
  c:box(WALL[4], 13, 51, 22, 20)
  c:box(WALL[1], 14, 52, 20, 19)
  c:box(WALL[2], 15, 54, 18, 17)
  Parts.door(c, WOOD, 16, 55, 17)
end

local function draw(isHome)
  return function()
    return Picture.draw(WIDE, HIGH, function(c)
      roof(c)
      if not isHome then hut(c, 40) end
      wall(c)
      for _, x in ipairs({ 8, 43 }) do
        Parts.window(c, x, 38, 1, 9, 9)
        if not (isHome and x == 8) then Parts.window(c, x, 54, 1, 9, 9) end
      end
      if isHome then entrance(c) end
    end)
  end
end

function RowHomes.add(all)
  all.rowHome = { cells = { 4, 4 }, high = 5, draw = draw(true) }
  all.rowHouse = { cells = { 4, 4 }, high = 5, draw = draw(false) }
  return all
end

return RowHomes
