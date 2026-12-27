-- What we draw for the GYMs of several cities: the mat before a door.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local GymPieces = {}

local CELL = 16
local INK = Parts.INK

-- What lies before a door two cells wide, half of it out of the room.
function GymPieces.mat()
  return Picture.draw(CELL * 2, CELL * 2, function(c)
    c:box(INK, 2, 7, 28, 17)
    c:box({ 255, 173, 148 }, 3, 8, 26, 15)
    c:box({ 206, 66, 74 }, 5, 10, 22, 11)
    c:box({ 239, 99, 90 }, 5, 10, 22, 9)
    c:box({ 247, 140, 115 }, 6, 11, 20, 1)
    c:box(INK, 2, 7, 1, 1)
    c:box({ 181, 107, 99 }, 3, 22, 26, 1)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function GymPieces.add(pieces)
  pieces.gymMat = { draw = GymPieces.mat, high = 2, flat = true }
  return pieces
end

return GymPieces
