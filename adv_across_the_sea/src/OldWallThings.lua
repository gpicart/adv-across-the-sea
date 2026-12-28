-- What is on the walls of Johto's old houses: windows of paper, doors with a
-- landscape, scrolls, and the alcove where the best of the house is shown.
local folder = (...):gsub("[^.]+$", "")
local Joinery = require(folder .. "Joinery")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local OldWallThings = {}

local INK, BEAM, PAPER, LEAF, GOLD = Joinery.INK, Joinery.BEAM, Joinery.PAPER, Joinery.LEAF, Joinery.GOLD
local GLOW = { { 255, 255, 247 }, { 247, 247, 214 } }

local function lattice(c, x, y, w, h, across, down)
  c:box(INK, x, y, w, h)
  c:box(BEAM[1], x + 1, y + 1, w - 2, h - 2)
  c:box(BEAM[3], x + 2, y + 2, w - 4, h - 4)
  c:box(GLOW[1], x + 3, y + 3, w - 5, h - 5)
  c:box(PAPER[2], x + 3, y + 3, w - 5, 1)
  for i = x + 3 + across, x + w - 4, across + 1 do c:box(BEAM[1], i, y + 3, 1, h - 5) end
  for i = y + 3 + down, y + h - 4, down + 1 do c:box(BEAM[1], x + 3, i, w - 5, 1) end
end

function OldWallThings.window()
  return Picture.draw(32, 32, function(c)
    lattice(c, 1, 8, 30, 16, 4, 3)
    c:box(BEAM[2], 15, 9, 2, 14)
    c:box(INK, 17, 10, 1, 13)
    c:box(INK, 0, 23, 32, 3)
    c:box(BEAM[1], 1, 24, 30, 1)
  end)
end

-- Round, with the shade of bamboo on its paper.
function OldWallThings.roundWindow()
  return Picture.draw(32, 32, function(c)
    Joinery.disc(c, { BEAM[1], BEAM[2], BEAM[3] }, 15, 15, 11, 10, INK)
    Joinery.disc(c, { GLOW[1] }, 15, 15, 8, 7, INK)
    for _, x in ipairs({ 11, 18 }) do
      for y = 8, 22 do
        if (x - 15) ^ 2 / 64 + (y - 15) ^ 2 / 49 < 0.86 then c:dot(y % 5 == 0 and LEAF[2] or LEAF[1], x, y) end
      end
    end
    for _, leaf in ipairs({ { 12, 11 }, { 13, 12 }, { 14, 12 }, { 17, 14 }, { 16, 15 }, { 19, 10 }, { 20, 11 },
      { 10, 16 }, { 9, 17 }, { 19, 18 }, { 20, 18 }, { 12, 18 }, { 13, 19 } }) do
      c:dot(LEAF[2], leaf[1], leaf[2])
    end
  end)
end

local SCROLLS = {
  tower = { "....m....", "...mmm...", "....k....", "..mmmmm..", "...k.k...", ".mmmmmmm.", "...k.k...", "...k.k...",
    "ggggggggg" },
  bird = { "......y..", ".....yy..", "rr..rry..", ".rrrrr...", "..rrrrr..", "...oo.rr.", "..oo....r", ".oo......",
    "o........" },
  town = { "......r..", ".....rrr.", "..r..www.", ".rrr.wkw.", ".www.gggg", "gwkwggggg", "ggggggcgg", "gggggccgg",
    "gggcccggg" },
  eyes = { "..ppppp..", ".ppppppp.", "ppppppppp", "pwwpppwwp", "pwkpppkwp", "ppppppppp", ".pppkppp.", "..ppppp..",
    "...ppp..." },
  wave = { ".........", "..bbb....", ".bw.wb...", "bb...b...", "b...bb...", "b..bb..b.", "bbbb..bbb", "wbbbbbbwb",
    "bbwbbwbbb" },
}
local SCROLL_INKS = { m = Joinery.PLUM[2], k = INK, g = LEAF[2], r = Joinery.RED[2], o = GOLD[2], y = GOLD[3],
  b = Joinery.INDIGO[2], w = PAPER[1],
  c = GOLD[1], p = Joinery.PLUM[2] }

-- It hangs from its rod, a little off the wall.
local function scroll(c, x, y, picture, cloth)
  c:box(Joinery.SOFT, x + 5, y - 2, 3, 1)
  c:box(INK, x, y - 1, 13, 1)
  c:box(INK, x, y, 13, 18)
  Joinery.face(c, cloth, x + 1, y, 11, 17)
  c:box(PAPER[1], x + 2, y + 2, 9, 12)
  c:stamp(SCROLLS[picture], SCROLL_INKS, x + 2, y + 4)
  c:box(INK, x - 1, y + 17, 15, 3)
  c:box(BEAM[1], x, y + 18, 13, 1)
end

local function hanging(picture, cloth)
  return function()
    return Picture.draw(16, 32, function(c)
      c:box(Joinery.PAPER[3], 14, 11, 2, 17)
      scroll(c, 1, 9, picture, cloth)
    end)
  end
end

local function pine(c, x, y)
  c:box(BEAM[3], x + 3, y + 3, 1, 7)
  for _, tuft in ipairs({ { 0, 3 }, { 3, 0 }, { 5, 4 } }) do
    c:box(LEAF[3], x + tuft[1], y + tuft[2] + 1, 5, 2)
    c:box(LEAF[2], x + tuft[1] + 1, y + tuft[2], 3, 2)
  end
end

-- What is painted over four doors, by its pixel: hills, gold clouds and water.
local function landscape(x, y)
  local hill = 13 - 6 * math.sin((x + 4) / 11) ^ 2 - 2 * math.sin(x / 5)
  if (x - 45) ^ 2 + (y - 5) ^ 2 < 12 then return Joinery.RED[2] end
  if y > 18 then return (x + y * 3) % 11 < 4 and Joinery.CHINA[1] or Joinery.INDIGO[1] end
  if y > 15 + math.sin(x / 7) then return LEAF[1] end
  if y > hill and y < hill + 2 then return Joinery.CHINA[1] end
  if y > hill then return Pixels.tone({ LEAF[2], LEAF[1] }, (y - hill) / 9, x, y) end
  local cloud = Pixels.rough(x, 84, 15) * 4 + 4
  return y < cloud and GOLD[1] or PAPER[1]
end

-- Four doors that slide, two before the others.
function OldWallThings.doors()
  return Picture.draw(64, 48, function(c)
    c:box(INK, 0, 7, 64, 27)
    c:box(BEAM[1], 1, 7, 62, 1)
    for i = 0, 3 do
      local x, isNear = 1 + i * 16 - (i > 1 and 1 or 0), i == 1 or i == 2
      c:box(INK, x, 9, 16, 24)
      c:box(BEAM[isNear and 3 or 4], x + 1, 9, 14, 23)
      for py = 0, 21 do
        for px = 0, 12 do
          local tone = landscape(i * 14 + px, py)
          c:dot((px > 10 and not isNear) and Joinery.shade(tone, 0.85) or tone, x + 1 + px, 10 + py)
        end
      end
      Joinery.disc(c, { GOLD[2] }, x + (i % 2 == 0 and 11 or 3), 22, 1, 1, GOLD[3])
    end
    pine(c, 4, 17)
    c:box(BEAM[1], 1, 33, 62, 1)
    c:box(INK, 0, 34, 64, 1)
  end)
end

local PLUM_BRANCH = { ".....r...", "..r.kr...", ".rrk.....", "..k..rr..", "..kk.kr..", "...kk....", "...k....." }

local function vase(c, x, y)
  c:stamp(PLUM_BRANCH, { k = BEAM[4], r = { 247, 140, 165 } }, x - 1, y - 6)
  c:stamp({ "..kkk..", "..kak..", ".kabck.", "kaabbck", "kaabbck", "kabbcck", ".kkkkk." },
    { k = INK, a = Joinery.CHINA[1], b = Joinery.CHINA[2], c = Joinery.CHINA[3] }, x, y)
end

-- A step up from the room and deeper than its wall, with a post of a tree
-- that was left as it grew.
function OldWallThings.alcove()
  return Picture.draw(48, 48, function(c)
    local back = { { 173, 181, 132 }, { 148, 156, 115 }, { 115, 123, 99 } }
    c:box(INK, 0, 5, 48, 36)
    c:box(BEAM[1], 1, 6, 46, 1)
    c:box(BEAM[2], 1, 7, 46, 2)
    c:box(back[2], 5, 10, 38, 17)
    c:box(back[3], 5, 10, 38, 3)
    c:box(back[3], 5, 10, 4, 17)
    c:box(back[1], 30, 14, 12, 13)
    scroll(c, 17, 10, "bird", Joinery.INDIGO)
    c:box(Joinery.CHEST[1], 5, 28, 38, 5)
    c:box(Joinery.CHEST[2], 5, 27, 38, 2)
    c:box(INK, 1, 33, 46, 1)
    c:box(Joinery.CHEST[3], 1, 34, 46, 5)
    c:box(Joinery.CHEST[2], 1, 34, 46, 1)
    vase(c, 34, 23)
    OldWallThings.rack(c, 7, 24)
    for y = 9, 38 do
      local bend = y > 14 and y < 25 and 1 or 0
      c:box(BEAM[1], 1 + bend, y, 1, 1)
      c:box(BEAM[2], 2 + bend, y, 2, 1)
      c:dot(INK, 4 + bend, y)
      c:box(BEAM[2], 44, y, 1, 1)
      c:box(BEAM[3], 45, y, 2, 1)
      c:dot(INK, 43, y)
    end
    c:box(Joinery.SHADOW, 1, 41, 47, 2)
  end)
end

-- A bowl for incense, on its three feet.
function OldWallThings.rack(c, x, y)
  c:stamp({ ".kkkkkk.", "kaabbcck", "kabbbcck", ".kkkkkk.", ".k.kk.k." },
    { k = INK, a = GOLD[1], b = GOLD[2], c = GOLD[3] }, x, y)
  c:box(PAPER[2], x + 3, y - 4, 1, 3)
end

-- `pieces`: those of src/Furniture.lua.
function OldWallThings.add(pieces)
  pieces.paperWindow = { draw = OldWallThings.window, high = 2, flat = true }
  pieces.roundWindow = { draw = OldWallThings.roundWindow, high = 2, flat = true }
  pieces.paperDoors = { draw = OldWallThings.doors, high = 3, flat = true }
  pieces.alcove = { draw = OldWallThings.alcove, high = 3, flat = true, solid = { "###", "###", "###" } }
  pieces.towerScroll = { draw = hanging("tower", LEAF), high = 2, flat = true }
  pieces.birdScroll = { draw = hanging("bird", Joinery.PLUM), high = 2, flat = true }
  pieces.townScroll = { draw = hanging("town", LEAF), high = 2, flat = true }
  pieces.eyesScroll = { draw = hanging("eyes", Joinery.INDIGO), high = 2, flat = true }
  pieces.waveScroll = { draw = hanging("wave", GOLD), high = 2, flat = true }
  return pieces
end

return OldWallThings
