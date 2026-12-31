-- What we draw for the hideout of TEAM ROCKET: a desk, a
-- plate, and its machine (src/Transmitter.lua).
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local Transmitter = require(folder .. "Transmitter")

local RocketMachine = {}

local INK, WHITE = { 41, 41, 66 }, { 247, 247, 255 }
local STEEL = { { 222, 222, 239 }, { 181, 181, 206 }, { 140, 140, 173 }, { 99, 99, 132 }, { 74, 74, 107 } }
local RED = { { 255, 148, 132 }, { 222, 66, 74 }, { 148, 33, 57 } }
local NOTE = { 115, 206, 255 }
local CELL = 16

-- A desk two cells wide, with papers on it.
local function paperDesk()
  return Picture.draw(CELL * 2, CELL * 2, function(c)
    c:box(INK, 0, 9, 32, 22)
    c:box(WHITE, 1, 10, 30, 12)
    c:box(STEEL[1], 1, 13, 30, 9)
    c:box(STEEL[2], 1, 21, 30, 1)
    c:box(INK, 1, 22, 30, 1)
    c:box(STEEL[3], 1, 23, 30, 7)
    c:box(STEEL[4], 1, 28, 30, 2)
    for _, x in ipairs({ 3, 18 }) do
      c:box(INK, x, 24, 11, 5)
      c:box(STEEL[2], x + 1, 25, 9, 3)
      c:box(INK, x + 4, 26, 3, 1)
    end
    c:box(STEEL[4], 3, 12, 9, 8)
    c:box(WHITE, 3, 11, 8, 8)
    for y = 13, 17, 2 do c:box(STEEL[3], 4, y, 6, 1) end
    c:box(STEEL[4], 16, 13, 10, 7)
    c:box(NOTE, 15, 12, 10, 7)
    c:box(WHITE, 17, 14, 6, 1)
    c:box(RED[2], 27, 14, 3, 4)
  end)
end

-- A plate that sends who steps on it somewhere else.
local function warpPlate()
  return Picture.draw(CELL, CELL, function(c)
    c:box(INK, 1, 1, 14, 14)
    c:box(STEEL[2], 2, 2, 12, 12)
    c:box(STEEL[1], 2, 2, 12, 1)
    c:box(STEEL[4], 4, 4, 8, 8)
    c:box(RED[2], 5, 5, 6, 6)
    c:box(RED[1], 5, 5, 6, 1)
    c:box(WHITE, 7, 7, 2, 2)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function RocketMachine.add(pieces)
  Transmitter.add(pieces)
  pieces.paperDesk = { draw = paperDesk, high = 2, solid = { "..", "##" } }
  pieces.warpPlate = { draw = warpPlate, high = 1, flat = true }
  return pieces
end

return RocketMachine
