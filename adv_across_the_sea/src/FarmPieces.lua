-- What we draw for the insides of the MOOMOO FARM and of Cianwood City's GYM:
-- straw, a trough, and bags of straw to hit.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local FarmPieces = {}

local INK = Parts.INK
local STRAW = { { 255, 239, 156 }, { 247, 214, 107 }, { 222, 173, 66 }, { 173, 123, 49 } }
local WOOD = { { 231, 181, 115 }, { 198, 140, 82 }, { 148, 99, 66 }, { 107, 66, 58 } }

local function straw(c, x, y, w, h)
  c:box(INK, x, y, w, h)
  for line = 1, h - 2 do
    for column = 1, w - 2 do
      local share = line / h + (Pixels.chance(math.floor(column / 3), line, 7) - 0.5) * 0.7
      c:dot(STRAW[share < 0.3 and 1 or share < 0.65 and 2 or 3], x + column, y + line)
    end
  end
end

local function bale(c, x, y)
  straw(c, x, y, 30, 15)
  for _, column in ipairs({ 8, 20 }) do c:box(STRAW[4], x + column, y + 1, 1, 13) end
end

local function strawPile()
  return Picture.draw(64, 46, function(c)
    bale(c, 1, 30)
    bale(c, 32, 30)
    bale(c, 16, 16)
    c:box(INK, 3, 45, 58, 1)
  end)
end

local function trough()
  return Picture.draw(48, 24, function(c)
    c:box(INK, 1, 6, 46, 16)
    c:box(WOOD[1], 2, 7, 44, 2)
    straw(c, 4, 4, 40, 9)
    c:box(WOOD[2], 2, 13, 44, 4)
    c:box(WOOD[3], 2, 17, 44, 3)
    for x = 12, 36, 12 do c:box(WOOD[4], x, 13, 1, 7) end
    c:box(INK, 4, 22, 4, 2)
    c:box(INK, 40, 22, 4, 2)
  end)
end

-- A bag of straw on its end, tied with ropes.
local function strawBag()
  return Picture.draw(16, 30, function(c)
    straw(c, 1, 2, 14, 27)
    for _, y in ipairs({ 7, 15, 23 }) do
      c:box(WOOD[4], 1, y, 14, 1)
      c:box(WOOD[1], 2, y + 1, 12, 1)
      c:box(WOOD[3], 2, y + 2, 12, 1)
    end
    c:box(STRAW[1], 3, 3, 3, 3)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function FarmPieces.add(pieces)
  pieces.straw = { draw = strawPile, high = 3, solid = { "....", "####", "####" } }
  pieces.trough = { draw = trough, high = 2, solid = { "...", "###" } }
  pieces.strawBag = { draw = strawBag, high = 2, solid = { ".", "#" } }
  return pieces
end

return FarmPieces
