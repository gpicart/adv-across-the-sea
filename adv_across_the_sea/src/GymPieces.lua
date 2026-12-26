-- What we draw for the GYMS of Violet City and Goldenrod City: a floor high in
-- the sky, the machines that make its wind, and boxes of flowers and leaves.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local GymPieces = {}

local CELL = 16
local INK, WHITE = Parts.INK, Parts.WHITE
local SKY = { { 206, 239, 255 }, { 165, 222, 255 }, { 132, 198, 247 }, { 107, 173, 239 } }
local BOARD = { { 214, 181, 115 }, { 173, 132, 82 }, { 123, 90, 66 } }
local STEEL = { { 239, 239, 247 }, { 206, 206, 222 }, { 156, 156, 181 }, { 107, 107, 140 } }
local BRICK = { { 239, 181, 132 }, { 214, 140, 99 }, { 165, 99, 82 } }
local LEAF = { { 173, 239, 123 }, { 107, 198, 90 }, { 58, 148, 74 }, { 33, 99, 66 } }

-- `o` is the sky; anything else is the room's own floor.
GymPieces.VIOLET = {
  "..........", "..........", "..........", "..........", "oooo..oooo", "oo......oo", "oo..oooooo", "oo......oo",
  "oooooo..oo", "oo......oo", "oooo..oooo",
}

local CLOUD = {
  "......WWWW..........", "....WWWWWWWW.WWW....", "..WWWWWWWWWWWWWWWW..", ".WWWWWWWWWWWWWWWWWW.",
  "wWWWWWWWWWWWWWWWWWWw", ".wwwwwwwwwwwwwwwwww.",
}

-- The sky from above, with its clouds far below.
local function sky(c, wide, high)
  for y = 0, high - 1 do
    for x = 0, wide - 1 do c:dot(Pixels.tone(SKY, y / high * 0.7 + 0.15, x, y, 0.5), x, y) end
  end
  for i = 0, 8 do
    local x, y = (i * 67) % wide - 8, 6 + math.floor(i * high / 9)
    c:stamp(CLOUD, { W = WHITE, w = SKY[1] }, x, y)
  end
end

-- What holds the floor above a cell of sky.
local function edge(c, x, y)
  c:box(INK, x, y, CELL, 1)
  c:box(BOARD[1], x, y + 1, CELL, 2)
  c:box(BOARD[2], x, y + 3, CELL, 5)
  for at = 3, CELL - 1, 8 do c:box(BOARD[3], x + at, y + 1, 1, 7) end
  c:box(INK, x, y + 8, CELL, 1)
end

function GymPieces.sky()
  local rows = GymPieces.VIOLET
  local wide, high = #rows[1] * CELL, #rows * CELL
  return { width = wide, pixels = GymPieces.cut(Picture.draw(wide, high, function(c)
    sky(c, wide, high)
    for line = 2, #rows do
      for x = 0, #rows[1] - 1 do
        if rows[line - 1]:sub(x + 1, x + 1) == "." then edge(c, x * CELL, (line - 1) * CELL) end
      end
    end
  end), rows) }
end

-- Only what is on the cells of the sky.
function GymPieces.cut(picture, rows)
  local out = {}
  for at, color in pairs(picture.pixels) do
    local x, y = at % picture.width, math.floor(at / picture.width)
    local column = math.floor(x / CELL) + 1
    if rows[math.floor(y / CELL) + 1]:sub(column, column) == "o" then out[at] = color end
  end
  return out
end

-- A cell wide, with its blades behind a grille.
local BLADES = {
  "...#####...", "..#aab##...", ".#.aab..#..", "#..ab...cc#", "#bb.b.ccaa#", "#aabbdbbaa#", "#aacc.b.bb#",
  "#cc...ba..#", "..#..baa.#.", "...##baa#..", "...#####...",
}

function GymPieces.windMachine()
  return Picture.draw(CELL, CELL * 2, function(c)
    c:box(INK, 0, 11, 16, 21)
    c:box(STEEL[1], 1, 12, 14, 3)
    c:box(STEEL[2], 1, 15, 14, 14)
    c:box(STEEL[3], 1, 29, 14, 2)
    c:box(STEEL[4], 2, 16, 12, 13)
    c:stamp(BLADES, { ["#"] = INK, a = STEEL[1], b = STEEL[2], c = STEEL[3], d = INK, ["."] = STEEL[4] }, 2, 17)
  end)
end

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

local function solids(rows)
  local out = {}
  for i, row in ipairs(rows) do out[i] = (row:gsub("o", "#")) end
  return out
end

-- `pieces`: those of src/Furniture.lua.
function GymPieces.add(pieces)
  pieces.skyFloor = { draw = GymPieces.sky, high = #GymPieces.VIOLET, flat = true, solid = solids(GymPieces.VIOLET) }
  pieces.gymMat = { draw = GymPieces.mat, high = 2, flat = true }
  pieces.windMachine = { draw = GymPieces.windMachine, high = 2, solid = { ".", "#" } }
  for kind = 1, 3 do pieces["planter" .. kind] = { draw = planter(kind), high = 2, solid = { ".", "#" } } end
  return pieces
end

return GymPieces
