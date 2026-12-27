-- What we draw for Goldenrod City's GYM and for others: boxes of flowers and
-- leaves, and the mat before a door.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local GymPieces = {}

local CELL = 16
local INK = Parts.INK
local BRICK = { { 239, 181, 132 }, { 214, 140, 99 }, { 165, 99, 82 } }
local LEAF = { { 173, 239, 123 }, { 107, 198, 90 }, { 58, 148, 74 }, { 33, 99, 66 } }

local FLOWERS = { { 247, 90, 107 }, { 255, 247, 247 } }

-- `kind`: 1 is only leaves, the others have flowers.
local function planter(kind)
  return function()
    return Picture.draw(CELL, CELL * 2, function(c)
      c:box(INK, 0, 19, 16, 13)
      c:box(BRICK[1], 1, 20, 14, 2)
      c:box(BRICK[2], 1, 22, 14, 8)
      c:box(BRICK[3], 1, 25, 14, 1)
      c:box(BRICK[3], 7, 22, 1, 3)
      c:box(BRICK[3], 3, 26, 1, 4)
      c:box(BRICK[3], 11, 26, 1, 4)
      c:box(BRICK[3], 1, 30, 14, 1)
      for i, box in ipairs({ { 0, 12, 16, 9 }, { 1, 10, 14, 12 }, { 3, 9, 10, 1 } }) do
        c:box(LEAF[4], box[1], box[2], box[3], box[4])
        if i < 3 then c:box(LEAF[3], box[1] + 1, box[2] + 1, box[3] - 2, box[4] - 2) end
      end
      for i = 0, 15 do
        local x, y = 2 + (i * 5 + kind) % 12, 11 + (i * 7 + kind * 2) % 9
        c:box(LEAF[2], x, y, 2, 1)
        c:dot(LEAF[1], x, y - 1)
      end
      for i = 0, kind > 1 and 4 or -1 do
        local x, y = 2 + (i * 5 + kind) % 11, 11 + i % 3 * 3
        c:box(FLOWERS[(i + kind) % 2 + 1], x, y, 3, 3)
        c:dot(Parts.GOLD or { 255, 214, 90 }, x + 1, y + 1)
      end
    end)
  end
end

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
  for kind = 1, 3 do pieces["planter" .. kind] = { draw = planter(kind), high = 2, solid = { ".", "#" } } end
  return pieces
end

return GymPieces
