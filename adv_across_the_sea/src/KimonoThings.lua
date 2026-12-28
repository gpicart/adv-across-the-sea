-- The workshop of Ecruteak where the KIMONO GIRLS are dressed: a kimono spread
-- on its stand for each of the five, the tubs where the cloth is dyed, and the
-- rolls that wait on their shelf.
local folder = (...):gsub("[^.]+$", "")
local Joinery = require(folder .. "Joinery")
local OldShelves = require(folder .. "OldShelves")
local Picture = require(folder .. "Picture")

local KimonoThings = {}

local INK, BEAM, CHEST, CHINA, GOLD = Joinery.INK, Joinery.BEAM, Joinery.CHEST, Joinery.CHINA, Joinery.GOLD

-- Each with what it says of who wears it: its cloth from the light to the
-- shade, what is painted low on it, and the colours of that by its letters.
local ROBES = {
  flame = { cloth = { { 247, 148, 107 }, { 214, 90, 74 }, { 156, 58, 66 } }, collar = GOLD[1],
    inks = { a = GOLD[1], b = GOLD[2], c = { 255, 206, 148 } },
    low = { "...a........a...", "..aa...a...ab...", ".abba.aa..abba.a", "abcbbabbaabcbbab", "bccccbbcbbccccbb" } },
  dawn = { cloth = { { 239, 206, 239 }, { 214, 165, 214 }, { 165, 115, 173 } }, collar = Joinery.RED[2],
    inks = { a = GOLD[1], b = { 239, 123, 107 }, c = CHINA[1] },
    low = { "......bbbb......", ".cc..bbaabb.....", "ccccbbaaaabbccc.", "...bbbaaaabbbccc", "cccccbbbbbbccc.." } },
  moon = { cloth = { { 115, 115, 156 }, { 74, 74, 115 }, { 49, 49, 82 } }, collar = GOLD[2],
    inks = { a = GOLD[1], b = GOLD[2], c = { 148, 148, 189 } },
    low = { ".a....aaaa....c.", ".....ab..ba.....", "..c..a....a..a..", ".....ab..ba.....", ".a....aaaa....c." } },
  wave = { cloth = { { 156, 206, 239 }, { 99, 156, 214 }, { 66, 107, 173 } }, collar = CHINA[1],
    inks = { a = CHINA[1], b = { 189, 222, 247 }, c = Joinery.INDIGO[3] },
    low = { "..aaa.....aaa...", ".ab.aa...ab.aa..", "ab...a..ab...a..", "bb..bbaabb..bbaa", "cbbbbccbbbbbccbb" } },
  spark = { cloth = { { 255, 239, 148 }, { 239, 206, 90 }, { 198, 148, 66 } }, collar = Joinery.INDIGO[2],
    inks = { a = CHINA[1], b = Joinery.INDIGO[2], c = Joinery.RED[2] },
    low = { "...bb.......bb..", "..bb.......bb...", ".bbbb.....bbbb..", "...bb..a....bb..", "..bb..a.a..bb..." } },
}

-- Two posts on their feet, and the rod the sleeves hang from.
local function stand(c)
  c:box(Joinery.SHADOW, 4, 42, 27, 2)
  for _, x in ipairs({ 3, 27 }) do
    c:box(INK, x - 1, 6, 4, 36)
    c:box(BEAM[1], x, 7, 1, 34)
    c:box(BEAM[2], x + 1, 7, 1, 34)
    c:box(INK, x - 2, 40, 6, 3)
    c:box(BEAM[2], x - 1, 41, 4, 1)
  end
  c:box(INK, 0, 7, 32, 4)
  c:box(BEAM[1], 1, 8, 30, 1)
  c:box(BEAM[3], 1, 9, 30, 1)
end

-- A sleeve, with its fold and the hem in the colour of the collar.
local function sleeve(c, robe, x, isLit)
  local cloth = robe.cloth
  c:box(INK, x, 9, 9, 21)
  c:box(cloth[2], x + 1, 10, 7, 19)
  c:box(cloth[1], x + 1, 10, isLit and 2 or 1, 17)
  c:box(cloth[3], x + 7, 11, 1, 17)
  c:box(robe.collar, x + 1, 27, 7, 1)
  c:box(cloth[3], x + 1, 28, 7, 1)
  c:box(robe.inks.a, x + 3, 21, 2, 1)
  c:box(robe.inks.a, x + 4, 23, 2, 1)
end

-- Its back, wider at the foot, with the sash that will tie it.
local function back(c, robe)
  local cloth = robe.cloth
  c:box(INK, 7, 8, 18, 31)
  c:box(cloth[2], 8, 9, 16, 29)
  c:box(cloth[1], 8, 9, 2, 28)
  c:box(cloth[1], 14, 14, 1, 16)
  c:box(cloth[3], 16, 14, 1, 22)
  c:box(cloth[3], 22, 10, 2, 28)
  c:stamp(robe.low, robe.inks, 8, 31)
  c:box(cloth[3], 8, 36, 16, 1)
  c:box(robe.collar, 8, 37, 16, 1)
  c:box(INK, 12, 8, 8, 4)
  c:box(robe.collar, 13, 8, 6, 3)
  c:box(cloth[3], 14, 8, 4, 2)
end

local function kimono(robe)
  return function()
    return Picture.draw(32, 48, function(c)
      stand(c)
      sleeve(c, robe, 0, true)
      sleeve(c, robe, 23, false)
      back(c, robe)
    end)
  end
end

local DYES = { Joinery.INDIGO, Joinery.RED, GOLD }

-- A tub with the cloth half in, half out over its edge.
local function tub(c, x, y, dye)
  c:box(Joinery.SHADOW, x + 3, y + 17, 15, 2)
  c:box(INK, x, y + 4, 16, 13)
  c:box(CHEST[2], x + 1, y + 5, 14, 11)
  c:box(CHEST[1], x + 2, y + 6, 1, 10)
  for at = 4, 12, 3 do c:box(CHEST[3], x + at, y + 7, 1, 9) end
  c:box(CHEST[4], x + 13, y + 6, 2, 10)
  c:box(GOLD[3], x + 1, y + 12, 14, 1)
  Joinery.disc(c, { CHEST[1] }, x + 8, y + 4, 7, 4, INK)
  Joinery.disc(c, { dye[2] }, x + 8, y + 4, 5, 2, INK)
  c:box(dye[1], x + 5, y + 3, 4, 1)
  c:box(INK, x + 9, y + 4, 5, 9)
  c:box(dye[1], x + 10, y + 3, 3, 9)
  c:box(dye[3], x + 12, y + 5, 1, 7)
end

function KimonoThings.tubs()
  return Picture.draw(48, 32, function(c)
    for i, dye in ipairs(DYES) do tub(c, (i - 1) * 16, i == 2 and 10 or 8, dye) end
  end)
end

local ROLLS = { Joinery.RED, Joinery.INDIGO, GOLD, Joinery.PLUM, Joinery.LEAF, Joinery.CLAY }

-- The end of a roll, and the cloth around it.
local function roll(c, x, y, tones)
  c:stamp({ ".kkkkk.", "kaaabbk", "kabbbck", "kabkbck", "kbbbcck", ".kkkkk." },
    { k = INK, a = tones[1], b = tones[2], c = tones[3] }, x, y)
end

-- Three boards of them.
function KimonoThings.rolls()
  return Picture.draw(32, 48, function(c)
    Joinery.crate(c, CHEST, 1, 3, 30, 8, 28)
    Joinery.shadow(c, 1, 37, 30, 4)
    for row = 0, 2 do
      local y = 13 + row * 9
      c:box(OldShelves.HOLLOW[2], 3, y, 26, 8)
      c:box(CHEST[1], 2, y + 8, 28, 1)
      for i = 0, 3 do
        if row ~= 1 or i ~= 2 then roll(c, 3 + i * 6, y + 2, ROLLS[(row * 5 + i * 2) % #ROLLS + 1]) end
      end
    end
    c:box(INK, 1, 41, 30, 1)
    roll(c, 6, 3, Joinery.PLUM)
    roll(c, 12, 3, GOLD)
    roll(c, 9, 0, Joinery.RED)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function KimonoThings.add(pieces)
  for name, robe in pairs(ROBES) do
    pieces[name .. "Kimono"] = { draw = kimono(robe), high = 3, flat = true }
  end
  pieces.dyeTubs = { draw = KimonoThings.tubs, high = 2, flat = true, solid = { "...", "###" } }
  pieces.clothRolls = { draw = KimonoThings.rolls, high = 3, flat = true }
  return pieces
end

return KimonoThings
