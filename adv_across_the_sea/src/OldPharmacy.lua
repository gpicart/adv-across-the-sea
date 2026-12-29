-- The stand of Cianwood's PHARMACY: a long counter of small drawers, with an
-- arm at its left, and on it what the medicines are weighed and ground with.
-- Who sells is behind it, and is seen from the waist up.
local folder = (...):gsub("[^.]+$", "")
local Joinery = require(folder .. "Joinery")
local Picture = require(folder .. "Picture")

local OldPharmacy = {}

local INK, CHEST, PAPER, IRON = Joinery.INK, Joinery.CHEST, Joinery.PAPER, Joinery.IRON
local INDIGO, GOLD, LEAF, CHINA = Joinery.INDIGO, Joinery.GOLD, Joinery.LEAF, Joinery.CHINA
local WIDTH, HEIGHT = 80, 64 -- five cells by four: the last one is only shade
local TOP, DEEP = 29, 8 -- the line where the board of the long side starts, and its lines
local FRONT = TOP + DEEP + 1
local FOOT = 50

-- What is on the board, a letter for each pixel.
local COLORS = { k = INK, w = PAPER[1], v = PAPER[2], u = PAPER[3], y = GOLD[1], g = GOLD[2], G = GOLD[3],
  l = LEAF[1], h = LEAF[2], H = LEAF[3], r = Joinery.RED[2], R = Joinery.RED[1], a = CHINA[1], b = CHINA[2],
  c = CHINA[3], s = Joinery.STONE[1], S = Joinery.STONE[2], d = Joinery.STONE[3], n = CHEST[1], N = CHEST[3],
  p = Joinery.PLUM[2], P = Joinery.PLUM[1] }

local SCALES = {
  "......kk......", ".....kyGk.....", ".kkkkkygkkkkk.", "kygggggggggGGk", ".kkkkkygkkkkk.", ".k.k.kyGk.k.k.",
  ".k.k.kyGk.k.k.", "k...kkyGkk...k", "kkkkkkyGkkkkkk", "kyggGkyGkyggGk", ".kkkkkyGkkkkk.", "....kyggGk....",
  "...kyggggGk...", "...kkkkkkkk...",
}
local MORTAR = {
  "........kk.", ".......knNk", "......knNk.", ".kkkkknNkk.", "kshlhhNhhdk", "kskkkkkkkdk", "ksSSSSSSddk",
  ".ksSSSSddk.", "..ksSSddk..", ".ksSSSSddk.", ".kkkkkkkkk.",
}
local JAR = { "..kkkk..", ".knnnNk.", "..kkkk..", ".kaabbk.", "kaabbbck", "karrrrck", "karrrrck", "kabbbbck",
  ".kbbcck.", "..kkkk.." }
local FLASK = { "..kk..", "..nN..", ".kkkk.", "..Pp..", ".kPpk.", "kPPppk", "kPpppk", "kPpppk", ".kkkk." }
local PACKETS = { ".kkkkkkkk..", "kwwwrwwwuk.", "kvvvrvvvuk.", "kkkkkkkkkkk", "kwwwwrwwwwk", "kvvvvrvvvuk",
  "kuuuuruuuuk", ".kkkkkkkkk." }
local HERBS = { ".l.h..l.h", "lhlhhlhlh", "hHlhHhlhH", ".HhHhHhH.", "..kyygk..", "...hHh...", "..h.H.h.." }

-- The mark of the house, the gourd where medicines were carried, on the cloth that hangs in the middle.
local GOURD = { "....vv..", "..wwww..", "..wwwv..", "...RR...", "..wwww..", ".wwwwww.", ".wwwwwv.", ".wwwwvv.",
  "..wvvv.." }

local function board(c, x, y, w, h)
  c:box(INK, x, y, w, h)
  c:box(CHEST[2], x + 1, y + 1, w - 2, h - 2)
  c:box(CHEST[1], x + 1, y + 1, w - 2, 1)
  c:box(CHEST[1], x + 1, y + 1, 1, h - 2)
  c:box(CHEST[3], x + w - 2, y + 2, 1, h - 3)
end

-- The arm, that goes up to the shelves behind.
local function arm(c)
  c:box(Joinery.SHADOW, 15, 4, 3, TOP - 4)
  board(c, 1, 0, 14, TOP + 2)
end

local function drawers(c, x, columns)
  for row = 0, 1 do
    for column = 0, columns - 1 do
      local left, top = x + column * 7, FRONT + 1 + row * 5
      c:box(CHEST[4], left, top, 7, 5)
      c:box(CHEST[2], left, top, 6, 4)
      c:box(CHEST[1], left, top, 6, 1)
      c:box(IRON[3], left + 2, top + 2, 2, 1)
    end
  end
end

local function cloth(c, x)
  c:box(INK, x - 1, TOP + 1, 18, FOOT - TOP - 2)
  c:box(INDIGO[2], x, TOP + 1, 16, DEEP)
  c:box(INDIGO[1], x, TOP + 1, 16, 1)
  c:box(INDIGO[3], x, FRONT, 16, FOOT - FRONT - 2)
  c:box(INDIGO[2], x + 1, FRONT, 14, FOOT - FRONT - 3)
  c:stamp(GOURD, COLORS, x + 4, FRONT)
end

local function long(c)
  c:box(Joinery.SHADOW, 2, FOOT, WIDTH - 2, 3)
  board(c, 0, TOP, WIDTH, DEEP + 2)
  c:box(INK, 1, FRONT, WIDTH - 2, FOOT - FRONT)
  c:box(CHEST[4], 2, FRONT, WIDTH - 4, FOOT - FRONT - 1)
  drawers(c, 3, 4)
  drawers(c, 50, 4)
  cloth(c, 32)
end

function OldPharmacy.stand()
  return Picture.draw(WIDTH, HEIGHT, function(c)
    arm(c)
    long(c)
    c:stamp(HERBS, COLORS, 4, 3)
    c:stamp(JAR, COLORS, 4, 12)
    c:stamp(SCALES, COLORS, 14, TOP - 6)
    c:stamp(MORTAR, COLORS, 50, TOP - 4)
    c:stamp(FLASK, COLORS, 62, TOP - 3)
    c:stamp(PACKETS, COLORS, 68, TOP - 1)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function OldPharmacy.add(pieces)
  pieces.medicineStand = { draw = OldPharmacy.stand, high = 4, solid = { "#....", "#....", "ccccc", "....." } }
  return pieces
end

return OldPharmacy
