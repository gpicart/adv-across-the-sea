-- The newer things in Johto's old houses, each on wood of its own: a
-- television, an icebox, a desk with a computer, and what is hung or kept by
-- the wall one cell wide.
local folder = (...):gsub("[^.]+$", "")
local Joinery = require(folder .. "Joinery")
local Picture = require(folder .. "Picture")

local OldHomeThings = {}

local INK, CHEST, BEAM, PAPER, IRON = Joinery.INK, Joinery.CHEST, Joinery.BEAM, Joinery.PAPER, Joinery.IRON
local STONE, LEAF, CHINA = Joinery.STONE, Joinery.LEAF, Joinery.CHINA
local GLASS = { { 214, 239, 247 }, { 132, 189, 222 }, { 82, 132, 181 } }
local HOLLOW = { 74, 49, 66 }
local FOOT = 41 -- the line where they stand

local function body(c, x, top, w, deep)
  Joinery.crate(c, CHEST, x, top, w, deep, FOOT - top - deep - 3)
  c:box(INK, x, FOOT - 1, w, 1)
  Joinery.shadow(c, x, FOOT - 4, w, 4)
end

-- A set with its two knobs; `x` and `y` are its corner.
local function set(c, x, y)
  c:box(INK, x, y, 14, 14)
  c:box(CHEST[1], x + 1, y + 1, 12, 2)
  c:box(CHEST[3], x + 1, y + 3, 12, 10)
  c:box(INK, x + 2, y + 4, 8, 8)
  c:box(GLASS[2], x + 3, y + 5, 6, 6)
  c:box(GLASS[1], x + 3, y + 5, 3, 2)
  c:box(GLASS[3], x + 3, y + 10, 6, 1)
  c:box(Joinery.GOLD[1], x + 11, y + 5, 1, 1)
  c:box(Joinery.GOLD[1], x + 11, y + 8, 1, 1)
  for i = 1, 4 do
    c:dot(IRON[2], x + 7 - i, y - i)
    c:dot(IRON[2], x + 7 + i, y - i)
  end
end

function OldHomeThings.television()
  return Picture.draw(16, 48, function(c)
    body(c, 0, 24, 16, 4)
    Joinery.drawer(c, CHEST, 2, 31, 12, 8)
    set(c, 1, 13)
  end)
end

-- The same on a low stand, with the game that is played on it.
function OldHomeThings.game()
  return Picture.draw(16, 48, function(c)
    c:box(Joinery.SHADOW, 1, 31, 16, 2)
    c:box(INK, 0, 24, 16, 7)
    c:box(CHEST[1], 1, 25, 14, 2)
    c:box(CHEST[3], 1, 27, 14, 3)
    set(c, 1, 12)
    c:box(INK, 6, 31, 1, 5)
    c:box(INK, 2, 35, 12, 8)
    c:box(CHINA[2], 3, 36, 10, 3)
    c:box(IRON[1], 3, 39, 10, 3)
    c:box(Joinery.RED[2], 4, 39, 2, 1)
    c:box(IRON[3], 8, 37, 4, 1)
  end)
end

function OldHomeThings.icebox()
  local coat = { { 231, 247, 239 }, { 189, 222, 214 }, { 140, 181, 181 } }
  return Picture.draw(16, 48, function(c)
    c:box(INK, 1, 6, 14, FOOT - 6)
    c:box(INK, 0, 8, 16, FOOT - 9)
    c:box(coat[1], 1, 8, 14, 5)
    Joinery.face(c, coat, 1, 13, 14, 26)
    c:box(coat[3], 1, 22, 14, 1)
    c:box(coat[1], 1, 23, 13, 1)
    c:box(IRON[1], 3, 17, 1, 4)
    c:box(IRON[1], 3, 26, 1, 6)
    c:box(PAPER[1], 7, 26, 5, 6)
    c:box(Joinery.RED[2], 9, 26, 1, 1)
    c:box(PAPER[3], 8, 29, 3, 1)
    c:box(coat[3], 1, 37, 14, 2)
    Joinery.shadow(c, 0, 37, 16, 4)
  end)
end

function OldHomeThings.drawers()
  return Picture.draw(16, 48, function(c)
    body(c, 0, 10, 16, 6)
    for row = 0, 1 do Joinery.drawer(c, CHEST, 2, 19 + row * 10, 12, 9) end
    c:stamp({ ".r.r.", "rrgrr", ".kgk.", "kaabk", "kabbk", ".kkk." },
      { r = Joinery.PLUM[1], g = LEAF[2], k = INK, a = CHINA[1], b = CHINA[2] }, 5, 7)
  end)
end

local JARS = { Joinery.CLAY, Joinery.INDIGO, LEAF, Joinery.RED, Joinery.GOLD, CHINA }

-- Jars on three boards.
function OldHomeThings.shelf()
  return Picture.draw(16, 48, function(c)
    body(c, 0, 4, 16, 5)
    for row = 0, 2 do
      local y = 12 + row * 9
      c:box(HOLLOW, 2, y, 12, 8)
      c:box(CHEST[1], 1, y + 8, 14, 1)
      for i = 0, 1 do
        local tones, x = JARS[(row * 2 + i) % #JARS + 1], 3 + i * 6
        c:box(tones[2], x, y + 3, 4, 5)
        c:box(tones[1], x, y + 3, 1, 4)
        c:box(tones[3], x + 3, y + 3, 1, 5)
        c:box(PAPER[2], x + 1, y + 1, 2, 2)
      end
    end
  end)
end

-- A stone basin in a bench of wood, and the bamboo the water comes by.
function OldHomeThings.sink()
  return Picture.draw(32, 48, function(c)
    body(c, 1, 14, 30, 10)
    c:box(INK, 4, 15, 19, 8)
    c:box(STONE[1], 5, 16, 17, 6)
    c:box(STONE[3], 5, 16, 17, 2)
    c:box(GLASS[2], 7, 18, 13, 4)
    c:box(GLASS[1], 8, 19, 4, 1)
    c:box(INK, 11, 6, 5, 9)
    c:box(LEAF[2], 12, 6, 3, 8)
    c:box(LEAF[1], 12, 6, 1, 8)
    c:box(INK, 10, 10, 7, 3)
    c:box(LEAF[1], 11, 11, 5, 1)
    c:box(GLASS[1], 13, 13, 1, 6)
    c:stamp({ "kkkkk", "kabbk", "kabbk", ".kkk." }, { k = INK, a = CHINA[1], b = CHINA[2] }, 24, 14)
    c:box(HOLLOW, 3, 27, 26, 11)
    c:box(CHEST[1], 15, 27, 1, 11)
    Joinery.disc(c, Joinery.CLAY, 8, 34, 4, 4, INK)
    c:box(LEAF[2], 19, 31, 3, 7)
    c:box(LEAF[1], 23, 30, 3, 8)
  end)
end

-- A desk with a computer, and papers by its side.
function OldHomeThings.desk()
  return Picture.draw(32, 48, function(c)
    body(c, 1, 17, 30, 9)
    c:box(HOLLOW, 3, 29, 15, 10)
    Joinery.drawer(c, CHEST, 18, 29, 11, 10)
    c:box(INK, 3, 5, 14, 14)
    c:box(CHINA[1], 4, 6, 12, 2)
    c:box(CHINA[2], 4, 8, 12, 10)
    c:box(INK, 5, 8, 9, 8)
    c:box(GLASS[2], 6, 9, 7, 6)
    c:box(GLASS[1], 6, 9, 3, 2)
    c:box(INK, 3, 20, 14, 4)
    c:box(CHINA[1], 4, 21, 12, 2)
    c:box(PAPER[1], 20, 19, 7, 5)
    c:box(PAPER[3], 21, 21, 5, 1)
    c:box(Joinery.RED[2], 22, 16, 1, 5)
    Joinery.disc(c, Joinery.INDIGO, 10, 37, 5, 3, INK)
  end)
end

local COAST = { "..............ggg.....", "...ggg.....ggggggg....", "..gggggg.gggrggggggg..", ".gggrggggggggggggrggg.",
  ".ggggg.ggggggggggggg..", "..ggg...ggrggggggg....", "..........gggggg......", "....gg......ggrgg.....",
  "....g........ggg......" }

-- A map of JOHTO in a frame.
function OldHomeThings.map()
  return Picture.draw(32, 32, function(c)
    c:box(PAPER[3], 30, 11, 2, 12)
    c:box(INK, 1, 8, 29, 16)
    c:box(BEAM[1], 2, 9, 27, 14)
    c:box(BEAM[2], 3, 22, 26, 1)
    c:box(GLASS[2], 4, 10, 23, 11)
    c:stamp(COAST, { g = LEAF[1], r = Joinery.RED[2] }, 4, 11)
  end)
end

-- A leaf of paper with a pin.
function OldHomeThings.note()
  return Picture.draw(16, 32, function(c)
    c:box(INK, 2, 10, 11, 12)
    c:box(PAPER[1], 3, 11, 9, 10)
    for i = 0, 2 do c:box(PAPER[3], 4, 14 + i * 2, 7 - i, 1) end
    c:box(Joinery.RED[2], 7, 10, 2, 2)
  end)
end

local function photo(tones, shape)
  return function()
    return Picture.draw(16, 32, function(c)
      c:box(PAPER[3], 15, 12, 1, 11)
      c:box(INK, 0, 9, 15, 14)
      c:box(BEAM[1], 1, 10, 13, 12)
      c:box(PAPER[2], 2, 11, 11, 10)
      c:box(tones[1], 3, 12, 9, 8)
      c:box(tones[2], 3, 17, 9, 3)
      c:stamp(shape, { k = INK, s = Joinery.CLAY[1], r = Joinery.RED[2], b = Joinery.INDIGO[2], w = PAPER[1],
        o = CHEST[2] }, 3, 12)
    end)
  end
end

local SHAPES = {
  fish = { ".........", "...kkk...", "...ksk...", "r..bbb..r", ".r.bbb.r.", "r..bbb..r", ".r.k.k.r.", "........." },
  ride = { "...kk....", "...ss....", "...rr....", ".kooooook", ".sooooook", "..ooooo..", "..o...o..", "........." },
  fall = { "..wwwww..", "..wwwww..", "..wkkww..", "..wssww..", ".sssssss.", "..sssss..", "..wbbww..", "..b..b..." },
}

-- `pieces`: those of src/Furniture.lua.
function OldHomeThings.add(pieces)
  for name, high in pairs({ television = 3, icebox = 3, drawers = 3, shelf = 3, sink = 3, desk = 3, map = 2,
    note = 2 }) do
    pieces["old" .. name:sub(1, 1):upper() .. name:sub(2)] = { draw = OldHomeThings[name], high = high, flat = true }
  end
  pieces.gameSet = { draw = OldHomeThings.game, high = 3, solid = { ".", "#", "#" } }
  pieces.fishPhoto = { draw = photo(GLASS, SHAPES.fish), high = 2, flat = true }
  pieces.ridePhoto = { draw = photo({ GLASS[1], LEAF[1] }, SHAPES.ride), high = 2, flat = true }
  pieces.fallPhoto = { draw = photo({ GLASS[2], GLASS[3] }, SHAPES.fall), high = 2, flat = true }
  return pieces
end

return OldHomeThings
