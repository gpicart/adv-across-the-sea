-- What stands on Johto's roads, as src/MapThings.lua has it, in the colours of
-- the towns (src/HouseParts.lua): the railway that goes over them.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local RoadThings = {}

local INK, WHITE = Parts.INK, Parts.WHITE
local CELL = 16
local STEEL = { { 222, 230, 239 }, { 173, 189, 206 }, { 123, 132, 156 }, { 82, 82, 115 }, { 57, 57, 82 } }
local WALL, JOINT = 13, 64 -- pixels: the side towards us, and from one seam to the next

-- The railway of the MAGNET TRAIN, on its way over a whole road.
local function railBridge()
  local w, h = 32 * CELL, 3 * CELL
  return Picture.draw(w, h, function(c)
    c:box(INK, 0, 1, w, h - 2)
    c:box(STEEL[1], 0, 2, w, 3)
    c:box(STEEL[3], 0, 5, w, 2)
    c:box(STEEL[4], 0, 7, w, h - WALL - 9)
    for x = 2, w - 1, 8 do c:box(STEEL[5], x, 9, 4, h - WALL - 13) end
    for _, y in ipairs({ 13, 25 }) do
      c:box(INK, 0, y + 3, w, 1)
      c:box(STEEL[1], 0, y, w, 1)
      c:box(STEEL[2], 0, y + 1, w, 2)
    end
    local side = h - WALL - 2
    c:box(INK, 0, side, w, 1)
    c:box(STEEL[1], 0, side + 1, w, 5)
    c:box(STEEL[2], 0, side + 6, w, WALL - 6)
    for x = 24, w - 1, JOINT do
      c:box(STEEL[3], x, side + 1, 1, WALL - 1)
      c:box(WHITE, x + 1, side + 1, 1, WALL - 1)
    end
  end)
end

-- What holds it up, in the water.
local function pillar()
  return Picture.draw(2 * CELL, 2 * CELL, function(c)
    c:box({ 66, 107, 189 }, 2, 26, 28, 5)
    c:box(INK, 5, 0, 22, 28)
    c:box(STEEL[2], 6, 0, 20, 27)
    c:box(STEEL[1], 6, 0, 5, 27)
    c:box(STEEL[3], 21, 0, 5, 27)
    c:box(STEEL[4], 6, 0, 20, 5)
    c:box(WHITE, 3, 28, 26, 1)
  end)
end

local THINGS = {
  railBridge = { cells = { 32, 0 }, high = 3, draw = railBridge },
  pillar = { cells = { 2, 1 }, high = 2, draw = pillar },
}

-- `all`: the things of the towns.
function RoadThings.add(all)
  for name, thing in pairs(THINGS) do all[name] = thing end
  return all
end

return RoadThings
