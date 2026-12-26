-- What a flower shop has, drawn anew: a stand with two shelves of flowers, and
-- a bucket of them for the floor.
local Picture = require((...):gsub("[^.]+$", "") .. "Picture")

local FlowerStand = {}

local INK = { 66, 74, 107 }
local WOOD = { { 247, 222, 173 }, { 206, 156, 99 }, { 156, 107, 66 } }
local LEAF = { { 132, 214, 99 }, { 66, 165, 82 }, { 33, 107, 74 } }
local TIN = { { 222, 231, 247 }, { 165, 181, 214 }, { 115, 132, 173 } }
local KINDS = {
  { { 255, 165, 148 }, { 231, 66, 66 }, { 165, 33, 58 } }, -- red
  { { 255, 247, 173 }, { 255, 206, 49 }, { 214, 140, 33 } }, -- yellow
  { { 255, 214, 231 }, { 247, 132, 181 }, { 189, 74, 132 } }, -- pink
  { { 206, 222, 255 }, { 107, 148, 239 }, { 66, 82, 181 } }, -- blue
  { { 255, 255, 255 }, { 231, 231, 247 }, { 173, 173, 206 } }, -- white
}
local HEART = { 247, 189, 41 }

-- A flower five pixels wide, with its light on the left.
local function flower(c, tones, x, y)
  c:box(tones[3], x + 1, y, 3, 5)
  c:box(tones[3], x, y + 1, 5, 3)
  c:box(tones[2], x + 1, y, 2, 4)
  c:box(tones[2], x, y + 1, 4, 2)
  c:box(tones[1], x + 1, y, 1, 1)
  c:box(tones[1], x, y + 1, 1, 1)
  c:box(HEART, x + 2, y + 2, 1, 1)
end

-- Three of a kind over their leaves, ten pixels wide.
local function bunch(c, tones, x, y)
  c:box(LEAF[3], x, y + 5, 11, 5)
  c:box(LEAF[2], x + 1, y + 4, 9, 5)
  c:box(LEAF[1], x + 1, y + 5, 2, 2)
  c:box(LEAF[1], x + 7, y + 6, 2, 1)
  flower(c, tones, x + 6, y + 2)
  flower(c, tones, x, y + 2)
  flower(c, tones, x + 3, y)
end

local function pot(c, x, y)
  c:box(INK, x, y, 9, 7)
  c:box(TIN[2], x + 1, y, 7, 6)
  c:box(TIN[1], x + 1, y, 2, 6)
  c:box(TIN[3], x + 7, y, 1, 6)
end

local function shelf(c, y, w)
  c:box(INK, 0, y, w, 6)
  c:box(WOOD[1], 1, y + 1, w - 2, 1)
  c:box(WOOD[2], 1, y + 2, w - 2, 2)
  c:box(WOOD[3], 1, y + 4, w - 2, 1)
end

function FlowerStand.stand()
  return Picture.draw(48, 48, function(c)
    c:box(INK, 1, 14, 46, 32)
    c:box(WOOD[3], 2, 14, 44, 31)
    for row, first in ipairs({ 0, 2 }) do
      local y = row * 19 - 12
      for i = 0, 3 do
        pot(c, 2 + i * 11 + 1, y + 10)
        bunch(c, KINDS[(first + i) % #KINDS + 1], 2 + i * 11, y + 1)
      end
      shelf(c, y + 16, 48)
    end
    c:box(INK, 1, 46, 4, 2)
    c:box(INK, 43, 46, 4, 2)
  end)
end

local function bucket(kind)
  return Picture.draw(16, 32, function(c)
    c:box(INK, 2, 20, 12, 11)
    c:box(TIN[2], 3, 20, 10, 10)
    c:box(TIN[1], 3, 20, 3, 10)
    c:box(TIN[3], 11, 20, 2, 10)
    c:box(TIN[3], 3, 25, 10, 1)
    bunch(c, KINDS[kind], 0, 13)
    bunch(c, KINDS[kind], 5, 13)
    bunch(c, KINDS[kind], 3, 9)
  end)
end

function FlowerStand.red() return bucket(1) end
function FlowerStand.yellow() return bucket(2) end
function FlowerStand.blue() return bucket(4) end

return FlowerStand
