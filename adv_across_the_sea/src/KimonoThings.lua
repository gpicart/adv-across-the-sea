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
-- shade, its collar and what shows `under` it (white if it doesn't say), and
-- what is painted low on its two sleeves and on it, with the colours by letter.
local ROBES = {
  flame = { cloth = { { 247, 148, 107 }, { 214, 90, 74 }, { 156, 58, 66 } }, collar = GOLD[2],
    inks = { a = GOLD[1], b = GOLD[2] },
    sleeve = { { "b..b", "bb.b", "abab" },
      { "b..b", "b.bb", "baba" } },
    low = { ".b...b..", ".b...bb.", "bbb.bab.", "babbbaab", "baabaaab", "aaaaaaaa" } },
  dawn = { cloth = { { 239, 206, 239 }, { 214, 165, 214 }, { 165, 115, 173 } }, collar = Joinery.RED[2],
    inks = { a = GOLD[1], b = { 239, 123, 107 }, c = CHINA[1], d = { 189, 140, 198 } },
    sleeve = { { ".cc.", "cccc", "dccd" },
      { ".cc.", "cccc", "dccd" } },
    low = { "..bbbb..", ".bbaabb.", ".baaaab.", "cbaaaabc", "cccaaccc", "dccccccd" } },
  moon = { cloth = { { 115, 115, 156 }, { 74, 74, 115 }, { 49, 49, 82 } }, collar = GOLD[2],
    inks = { a = GOLD[1], b = GOLD[2], c = { 181, 181, 222 } },
    sleeve = { { ".c..", "...a", ".a.." },
      { "..c.", "a...", "..a." } },
    low = { "..aaa..c", ".aa.ab..", ".a...b..", ".a...b..", ".ab.bb..", "c.bbb..c", "........" } },
  wave = { cloth = { { 156, 206, 239 }, { 99, 156, 214 }, { 66, 107, 173 } }, collar = CHINA[1],
    under = Joinery.INDIGO[1],
    inks = { a = CHINA[1], b = { 189, 222, 247 }, c = Joinery.INDIGO[3] },
    sleeve = { { ".aa.", "a.ca", "cccc" },
      { ".aa.", "ac.a", "cccc" } },
    low = { "..aaa...", ".aa.aa..", ".ac..a..", "aacc..aa", "acccccac", "cccbbccc" } },
  spark = { cloth = { { 255, 239, 148 }, { 239, 206, 90 }, { 198, 148, 66 } }, collar = Joinery.INDIGO[2],
    inks = { b = Joinery.INDIGO[2] },
    sleeve = { { "..b.", ".bb.", "..b." },
      { ".b..", ".bb.", ".b.." } },
    low = { "....bb..", "...bb...", "..bbbb..", "....bb..", "...bb...", "...b....", "........" } },
}

-- As big as the sisters: LEFT to RIGHT are the sleeves, TOP the shoulders and
-- FOOT the hem.
local LEFT, RIGHT, TOP, FOOT = 6, 25, 14, 34

-- The stand: one post on its foot, and the rod that goes through the sleeves.
local function stand(c)
  c:box(Joinery.SHADOW, 12, 39, 10, 1)
  c:box(INK, 14, 33, 4, 4)
  c:box(BEAM[1], 15, 33, 1, 3)
  c:box(BEAM[2], 16, 33, 1, 3)
  c:box(INK, 11, 36, 10, 3)
  c:box(BEAM[1], 12, 37, 8, 1)
  c:box(INK, 3, 15, 26, 3)
  c:box(BEAM[1], 4, 16, 24, 1)
end

-- Sleeves and body in one piece of cloth, as a T; under the arms the sleeves
-- hang loose.
local function cloth(c, robe)
  local tones = robe.cloth
  c:box(INK, LEFT + 1, TOP - 1, 18, 1)
  c:box(INK, LEFT, TOP, 20, 11)
  c:box(INK, LEFT + 1, TOP + 11, 18, 1)
  c:box(tones[2], LEFT + 1, TOP, 18, 11)
  c:box(INK, 11, TOP + 6, 10, FOOT - TOP - 5)
  c:box(tones[2], 12, TOP + 6, 8, FOOT - TOP - 6)
end

-- The light along the shoulders and on the left of each fold; the shade
-- where the sleeves are sewn on.
local function folds(c, robe)
  local tones = robe.cloth
  c:box(tones[1], LEFT + 1, TOP, 18, 1)
  c:box(tones[1], LEFT + 1, TOP, 1, 10)
  c:box(tones[1], 12, TOP + 6, 1, 8)
  c:box(tones[3], 11, TOP + 2, 1, 4)
  c:box(tones[3], 20, TOP + 2, 1, 4)
  c:box(tones[3], RIGHT - 1, TOP + 1, 1, 10)
  c:box(tones[3], 19, TOP + 6, 1, FOOT - TOP - 6)
end

-- What is painted on it: low on both sleeves, and climbing from the hem.
local function painting(c, robe)
  c:stamp(robe.sleeve[1], robe.inks, LEFT + 1, 21)
  c:stamp(robe.sleeve[2], robe.inks, 21, 21)
  c:stamp(robe.low, robe.inks, 12, FOOT - 1 - #robe.low)
  c:box(robe.collar, LEFT + 1, TOP + 10, 4, 1)
  c:box(robe.collar, 21, TOP + 10, 4, 1)
  c:box(robe.collar, 12, FOOT - 1, 8, 1)
end

-- The left side lies over the right one, as it is worn: a "y".  `w` is the
-- white of the robe below, `r` the collar, `s` the lining at the neck.
local COLLAR = { "rwssssrk", "rrwssrrk", ".rrwrrk.", "..rrrk..", "..rrk...", "..rk...." }

local function collar(c, robe)
  c:stamp(COLLAR, { k = robe.cloth[3], r = robe.collar, w = robe.under or CHINA[1], s = robe.cloth[3] }, 12, TOP)
end

local function kimono(robe)
  return function()
    return Picture.draw(32, 48, function(c)
      stand(c)
      cloth(c, robe)
      folds(c, robe)
      painting(c, robe)
      collar(c, robe)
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
