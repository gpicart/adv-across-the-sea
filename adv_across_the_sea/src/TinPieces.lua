-- What only the TIN TOWER has: gaps between its boards with a kerb to hop
-- from, the shaft in the middle, the plates that lead from one place of it to
-- another, the folding screen before its stairs, and the edge of a floor over the dark.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local TinPieces = {}

local INK, CELL = Parts.INK, 16
local WOOD = { { 255, 231, 173 }, { 239, 189, 115 }, { 206, 140, 74 }, { 148, 90, 57 } }
local GOLD = { { 255, 247, 189 }, { 247, 214, 99 }, { 206, 148, 49 }, { 132, 82, 41 } }
local RED = { { 255, 148, 123 }, { 222, 66, 57 }, { 165, 33, 49 }, { 107, 24, 41 } }
local BAMBOO = { { 82, 132, 90 }, { 49, 90, 66 } }
local DARK = { { 24, 16, 33 }, { 49, 41, 57 }, { 90, 66, 66 } }

-- The dark, with the beams of the floor below.
local function slats(c)
  c:box(DARK[1], 0, 0, CELL, CELL)
  for y = 2, CELL - 1, 5 do
    c:box(DARK[3], 0, y, CELL, 1)
    c:box(DARK[2], 0, y + 1, CELL, 1)
  end
  c:box(DARK[2], 7, 0, 2, CELL)
end

-- The front of the boards above, as thick as they are.
local function lip(c)
  c:box(WOOD[3], 0, 0, CELL, 3)
  c:box(WOOD[4], 0, 3, CELL, 2)
  c:box(INK, 0, 5, CELL, 1)
  for x = 3, CELL - 1, 8 do c:box(WOOD[4], x, 0, 1, 3) end
end

local function under()
  return Picture.draw(CELL, CELL, function(c)
    slats(c)
    lip(c)
  end)
end

-- A gap to hop over to a side; `x`: where its kerb is.
local function across(x)
  return function()
    return Picture.draw(CELL, CELL, function(c)
      slats(c)
      c:box(INK, x, 0, 7, CELL - 1)
      c:box(GOLD[2], x + 1, 0, 5, 10)
      c:box(GOLD[1], x + 1, 0, 2, 10)
      c:box(GOLD[3], x + 5, 0, 1, 10)
      c:box(WOOD[3], x + 1, 10, 5, 4)
      c:box(WOOD[4], x + 1, 13, 5, 1)
    end)
  end
end

-- And one to hop down from.
local function down()
  return Picture.draw(CELL, CELL, function(c)
    slats(c)
    c:box(GOLD[1], 0, 0, CELL, 2)
    c:box(GOLD[2], 0, 2, CELL, 2)
    c:box(GOLD[3], 0, 4, CELL, 1)
    c:box(WOOD[3], 0, 5, CELL, 3)
    c:box(WOOD[4], 0, 8, CELL, 2)
    c:box(INK, 0, 10, CELL, 1)
  end)
end

-- Two cells wide and three deep: its far side is lit.
local function shaft()
  return Picture.draw(CELL * 2, CELL * 3, function(c)
    c:box(INK, 0, 0, 32, 48)
    c:box(GOLD[2], 1, 1, 30, 46)
    c:box(GOLD[1], 1, 1, 30, 1)
    c:box(GOLD[1], 1, 1, 1, 46)
    c:box(GOLD[3], 30, 2, 1, 45)
    c:box(GOLD[4], 2, 46, 29, 1)
    c:box(INK, 4, 4, 24, 40)
    c:box(WOOD[4], 5, 5, 22, 15)
    for x = 5, 26, 6 do
      c:box(WOOD[3], x, 5, 4, 13)
      c:box(WOOD[2], x, 5, 1, 9)
    end
    c:box(DARK[3], 5, 18, 22, 2)
    c:box(DARK[2], 5, 20, 22, 6)
    c:box(DARK[1], 5, 24, 22, 19)
    for _, corner in ipairs({ { 1, 1 }, { 28, 1 }, { 1, 44 }, { 28, 44 } }) do
      c:box(RED[2], corner[1], corner[2], 3, 3)
      c:box(RED[1], corner[1], corner[2], 2, 1)
    end
  end)
end

-- A plate of red lacquer with a golden rhombus on it.
local function pad()
  return Picture.draw(CELL, CELL, function(c)
    c:box(INK, 0, 0, CELL, CELL)
    c:box(GOLD[2], 1, 1, 14, 14)
    c:box(GOLD[1], 1, 1, 14, 1)
    c:box(GOLD[1], 1, 1, 1, 14)
    c:box(GOLD[3], 14, 2, 1, 13)
    c:box(RED[3], 3, 3, 10, 10)
    c:box(RED[2], 3, 3, 9, 9)
    c:box(RED[1], 3, 3, 9, 1)
    for line = -3, 3 do
      local half = 3 - math.abs(line)
      c:box(GOLD[line < 0 and 1 or 2], 7 - half, 7 + line, half * 2 + 1, 1)
    end
    c:box(RED[2], 7, 6, 1, 3)
    c:box(RED[2], 6, 7, 3, 1)
  end)
end

-- Boards that go away from us, along the back of the sixth floor.
local function boards()
  return Picture.draw(CELL, CELL, function(c)
    for x = 0, CELL - 1, 8 do
      c:box(WOOD[2], x, 0, 8, CELL)
      c:box(WOOD[1], x, 0, 1, CELL)
      c:box(WOOD[3], x + 5, 0, 2, CELL)
      c:box(WOOD[4], x + 7, 0, 1, CELL)
    end
    c:box(WOOD[4], 0, 6, 8, 1)
    c:box(WOOD[4], 8, 12, 8, 1)
  end)
end

-- A leaf of the folding screen: golden paper in a red frame, a bamboo on it.
local function leaf(c, x, y, high, paper)
  c:box(INK, x, y, 9, high)
  c:box(RED[2], x + 1, y + 1, 7, high - 2)
  c:box(RED[1], x + 1, y + 1, 7, 1)
  c:box(INK, x + 2, y + 3, 5, high - 7)
  c:box(paper, x + 3, y + 4, 3, high - 9)
  c:box(RED[2], x + 3, y + 7, 2, 2)
  c:box(BAMBOO[1], x + 3, y + high - 12, 3, 4)
  c:box(BAMBOO[2], x + 4, y + high - 10, 2, 3)
end

local function screen()
  return Picture.draw(CELL, CELL * 2, function(c)
    leaf(c, 0, 3, 26, GOLD[1])
    leaf(c, 7, 5, 24, GOLD[2])
    c:box(WOOD[3], 0, 29, CELL, 1)
  end)
end

local function flat(draw, solid) return { draw = draw, high = 1, flat = true, solid = solid } end

local PIECES = {
  slatsUnder = flat(under, { "#" }),
  gapLeft = flat(across(9), { "<" }), gapRight = flat(across(0), { ">" }), gapDown = flat(down, { "v" }),
  shaft = { draw = shaft, high = 3, flat = true, solid = { "##", "##", "##" } },
  redPad = flat(pad), boards = flat(boards),
  foldingScreen = { draw = screen, high = 2, flat = true, solid = { "#", "#" } },
}

function TinPieces.add(pieces)
  for name, piece in pairs(PIECES) do pieces[name] = piece end
  return pieces
end

return TinPieces
