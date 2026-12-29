-- The tree in the pen of a house's yard (src/YardThings.lua): a wide crown in
-- blossom over a hollow trunk full of honey, which runs down to the roots.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")
local HoneyTree = {}

local WIDE, HIGH, MIDDLE = 32, 48, 16
-- Lightest first, but for the last, which is the outline.
local LEAF = { { 206, 239, 123 }, { 140, 206, 90 }, { 82, 165, 82 }, { 49, 123, 74 }, { 24, 66, 57 } }
local BARK = { { 214, 156, 99 }, { 165, 107, 66 }, { 115, 74, 57 }, { 66, 41, 49 } }
local HONEY = { { 255, 247, 181 }, { 255, 206, 66 }, { 231, 148, 33 } }
local SHADE = { 74, 156, 115 }

-- The crown's great balls, { x, y, radius }, which say how light a tuft is.
local BALLS = { { 15.5, 9, 8.4 }, { 7.5, 14, 6.8 }, { 23.5, 14, 6.8 },
  { 10, 20, 6.5 }, { 21, 20, 6.5 }, { 15.5, 17, 8.5 } }
-- One tuft of leaves: "1" is lit, "2" its body, "3" what is under it.
local TUFT = {
  ".1112.",
  "111223",
  "122233",
  "322333",
  ".33.3.",
}

local function inCrown(x, y, less)
  for _, ball in ipairs(BALLS) do
    local r = ball[3] - less
    if (x - ball[1]) ^ 2 + (y - ball[2]) ^ 2 <= r * r then return true end
  end
  return false
end

-- 0 in the light, at the upper left, and 1 deep in the shade.
local function depthAt(x, y)
  return math.max(0, math.min(1, (x - 2) / 29 * 0.45 + (y - 1) / 26 * 0.75 - 0.08))
end

local function tuft(c, left, top)
  local step = math.floor(depthAt(left + 3, top + 2) * 2.6)
  for line, row in ipairs(TUFT) do
    for column = 1, #row do
      local tone = tonumber(row:sub(column, column))
      local x, y = left + column - 1, top + line - 1
      if tone and inCrown(x, y, 0.5) then c:dot(LEAF[math.min(4, tone + step)], x, y) end
    end
  end
end

-- Its outline and its shade first, then rows of tufts, the upper ones last.
local function crown(c)
  for y = 0, 28 do
    for x = 0, WIDE - 1 do
      if inCrown(x, y, -0.6) then c:dot(LEAF[5], x, y) end
      if inCrown(x, y, 0.5) then c:dot(LEAF[4], x, y) end
    end
  end
  for row = 7, 0, -1 do
    for column = -1, 6 do
      local shift = math.floor(Pixels.chance(column, row, 5) * 3)
      tuft(c, column * 5 + row % 2 * 3 + shift, row * 4 - shift % 2)
    end
  end
end

-- Half the width of the trunk at a line: it opens under the leaves and at the roots.
local function halfAt(y)
  local low, high = math.max(0, y - 39), math.max(0, 29 - y)
  return math.floor(6.5 + low * low * 0.1 + high * 0.6)
end

local function trunk(c)
  for y = 24, 44 do
    local half = halfAt(y)
    for x = -half, half - 1 do
      local share = (x + half) / (half * 2)
      local tone = share < 0.22 and 1 or share < 0.62 and 2 or 3
      local isFurrow = (x * 5 + math.floor(y / 5) * 3) % 13 == 0
      if isFurrow then tone = math.min(4, tone + 1) end
      c:dot((x == -half or x == half - 1) and BARK[4] or BARK[tone], MIDDLE + x, y)
    end
  end
end

-- Its foot: three roots, with grass between them, over their own shade.
local FOOT = {
  "kaabbkkbbbbkkbbcck",
  "kaabk.kabbck.kbcck",
  ".kkks.skkkkss.kkkss",
}

-- The hole, with a lighter lip at its left, and what runs out of it.
local HOLLOW = {
  "..akkkk..",
  ".akddddk.",
  "akddddddk",
  "akdhhhhdk",
  "akhYYYYhk",
  "akYWYYYok",
  ".hYWYYYYo",
  ".oYYYoYYo",
  "..YYo.oYo",
  "..WYo..Yo",
  "..YYo..o.",
  "..YYo....",
  "..oYo....",
  "...o.....",
}
local BLOSSOM = { ".Y.", "YWY", ".o." }
local BUD = { "WY", "Yo" }
local OPEN, SHUT = { { 9, 5 }, { 24, 12 }, { 11, 18 } }, { { 19, 5 }, { 3, 14 }, { 16, 11 }, { 21, 21 }, { 7, 23 } }
local DROP = { "Y", "Y", "W", "o" }

function HoneyTree.draw()
  return Picture.draw(WIDE, HIGH, function(c)
    local inks = { a = BARK[1], b = BARK[2], c = BARK[3], d = BARK[4], k = BARK[4], s = SHADE, W = HONEY[1],
      Y = HONEY[2], h = HONEY[3], o = HONEY[3] }
    trunk(c)
    c:stamp(FOOT, inks, MIDDLE - 9, 45)
    c:box(BARK[4], MIDDLE - 7, 25, 14, 4)
    crown(c)
    c:stamp(HOLLOW, inks, MIDDLE - 5, 30)
    for _, at in ipairs(OPEN) do c:stamp(BLOSSOM, inks, at[1], at[2]) end
    for _, at in ipairs(SHUT) do c:stamp(BUD, inks, at[1], at[2]) end
    c:stamp(DROP, inks, 7, 26)
    c:stamp(DROP, inks, 24, 26)
  end)
end

return HoneyTree
