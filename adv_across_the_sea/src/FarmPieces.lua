-- What we draw for the insides of the MOOMOO FARM and of Cianwood City's GYM:
-- straw, a trough, bags of straw to hit, and the waterfall CHUCK stands under.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local FarmPieces = {}

local INK, WHITE = Parts.INK, Parts.WHITE
local STRAW = { { 255, 239, 156 }, { 247, 214, 107 }, { 222, 173, 66 }, { 173, 123, 49 } }
local WOOD = { { 231, 181, 115 }, { 198, 140, 82 }, { 148, 99, 66 }, { 107, 66, 58 } }
local WATER = { { 231, 247, 255 }, { 165, 222, 255 }, { 107, 181, 239 }, { 66, 132, 206 } }
local ROCK = { { 198, 189, 181 }, { 156, 148, 148 }, { 115, 107, 123 }, { 74, 66, 90 } }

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

local function stone(c, x, y, w, h)
  c:box(INK, x + 1, y, w - 2, h)
  c:box(INK, x, y + 1, w, h - 2)
  c:box(ROCK[2], x + 1, y + 1, w - 2, h - 2)
  c:box(ROCK[1], x + 2, y + 1, math.floor(w * 0.5), 2)
  c:box(ROCK[3], x + 2, y + h - 3, w - 3, 2)
end

local function pool(c, w)
  for y = 40, 78 do
    for x = 5, w - 6 do
      local far = math.sqrt(((x - w / 2) / (w / 2 - 5)) ^ 2 + ((y - 58) / 21) ^ 2)
      if far < 1 then
        local ring = (math.sqrt((x - w / 2) ^ 2 + ((y - 44) * 1.8) ^ 2)) % 11
        c:dot(ring < 2 and WATER[2] or ring < 3 and WATER[4] or WATER[3], x, y)
      end
    end
  end
end

-- Water that comes down the middle of the wall, into a pool of stones; five
-- cells wide and five high.
local function waterfall()
  return Picture.draw(80, 80, function(c)
    pool(c, 80)
    for i, at in ipairs({ { 2, 46 }, { 0, 56 }, { 5, 65 }, { 16, 71 }, { 29, 74 }, { 42, 74 }, { 55, 71 }, { 66, 65 },
      { 70, 56 }, { 68, 46 } }) do stone(c, at[1], at[2], 10 + i % 3, 7 + i % 2) end
    for _, x in ipairs({ 12, 56 }) do
      for i = 0, 4 do stone(c, x + i % 2 * 2, i * 9, 12, 10) end
    end
    for x = 23, 56 do
      local tone = 1 + math.floor(Pixels.chance(math.floor(x / 2), 1, 9) * 3)
      for y = 0, 45 do
        local speck = (y * 2 + math.floor(Pixels.chance(x, 2, 9) * 17)) % 17 < 5
        c:dot(speck and WATER[math.max(1, tone - 1)] or WATER[tone], x, y)
      end
    end
    for x = 19, 60 do
      local high = 3 + math.floor(Pixels.chance(math.floor(x / 3), 3, 9) * 5)
      c:box(WHITE, x, 47 - high, 1, high + 2)
      c:dot(WATER[2], x, 49)
    end
  end)
end

-- `pieces`: those of src/Furniture.lua.
function FarmPieces.add(pieces)
  pieces.straw = { draw = strawPile, high = 3, solid = { "....", "####", "####" } }
  pieces.trough = { draw = trough, high = 2, solid = { "...", "###" } }
  pieces.strawBag = { draw = strawBag, high = 2, solid = { ".", "#" } }
  pieces.waterfall = { draw = waterfall, high = 5, flat = true, solid = { "", "", "#####", "#####", "#####" } }
  return pieces
end

return FarmPieces
