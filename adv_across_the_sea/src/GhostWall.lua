-- The wall of Ecruteak's GYM (src/GhostFloor.lua): lacquered pillars with
-- paper windows between them, and a curtain with the seal of the GYM behind
-- MORTY.
local folder = (...):gsub("[^.]+$", "")
local GymRoom = require(folder .. "GymRoom")

local GhostWall = {}

local INK, GOLD = { 41, 24, 57 }, GymRoom.GOLD
local WOOD = { { 148, 107, 148 }, { 123, 82, 123 }, { 90, 57, 99 } }
local PAPER = { { 231, 222, 255 }, { 206, 198, 239 }, { 123, 99, 156 } }
local LACQUER = { { 148, 82, 123 }, { 115, 57, 99 }, { 82, 41, 82 } }
local CLOTH = { { 222, 82, 115 }, { 181, 57, 99 }, { 123, 41, 82 } }
local CURTAIN = { x = 160, w = 96, h = 46 }

local function window(c, x)
  c:boxes({ { INK, 0, 10, 21, 28 }, { PAPER[2], 1, 11, 19, 26 }, { PAPER[1], 1, 11, 19, 5 }, { PAPER[3], 7, 11, 1, 26 },
    { PAPER[3], 13, 11, 1, 26 }, { PAPER[3], 1, 17, 19, 1 }, { PAPER[3], 1, 24, 19, 1 },
    { PAPER[3], 1, 31, 19, 1 } }, x)
end

local function pillar(c, x)
  c:boxes({ { INK, 0, 0, 13, 48 }, { LACQUER[2], 1, 0, 11, 48 }, { LACQUER[1], 2, 0, 3, 48 },
    { LACQUER[3], 9, 0, 3, 48 } }, x)
  for _, y in ipairs({ 0, 40 }) do
    c:boxes({ { INK, -1, 0, 15, 8 }, { GOLD[2], 0, 1, 13, 6 }, { GOLD[1], 1, 1, 4, 5 },
      { GOLD[3], 0, 6, 13, 1 } }, x, y)
  end
end

-- How wide a half of the curtain is at a line: it is tied back in its middle.
local function reach(y)
  if y >= 30 then return y > 34 and 19 or 16 end
  return math.max(12, math.floor(40 - 24 * (y / 30) ^ 2))
end

local function curtain(c)
  local left, right = CURTAIN.x, CURTAIN.x + CURTAIN.w - 1
  c:box({ 57, 24, 66 }, left, 0, CURTAIN.w, 48)
  for y = 0, CURTAIN.h - 1 do
    local wide = reach(y)
    for i = 0, wide - 1 do
      local fold = i % 8
      local tone = (fold == 1 or fold == 2) and CLOTH[1] or fold > 5 and CLOTH[3] or CLOTH[2]
      if i == wide - 1 or y == CURTAIN.h - 1 then tone = INK end
      c:dot(tone, left + i, y)
      c:dot(tone, right - i, y)
    end
  end
  for _, x in ipairs({ left, right - 19 }) do c:boxes({ { GOLD[3], x, 33, 20, 1 }, { GOLD[2], x, 30, 20, 3 } }) end
  c:boxes({ { INK, 0, 0, CURTAIN.w, 1 }, { CLOTH[2], 0, 1, CURTAIN.w, 6 }, { CLOTH[1], 0, 1, CURTAIN.w, 2 } }, left)
  for x = left, right, 8 do
    c:box(GOLD[2], x + 2, 7, 4, 2)
    c:dot(GOLD[3], x + 3, 9)
  end
end

local GHOST = { ".....k....", "....kk....", "...kkk..k.", "..kkkkk.kk", "k.kkkkkkkk", "kkkkkkkkkk", "kk..kk..kk",
  "kk..kk..kk", ".kkkkkkkk.", "..kkkkkk.." }

local function seal(c, x, y)
  c:rings(x, y, 18, 18, { { INK, 1 }, { GOLD[2], 0.95 }, { GOLD[3], 0.82 }, { { 255, 239, 206 }, 0.76 } })
  c:stamp(GHOST, { k = { 99, 41, 90 } }, x - 5, y - 5)
end

-- The step before us, at the foot of the room.
local function front(c)
  local top = c.height - 18
  c:boxes({ { GymRoom.BLACK, 0, 2, c.width, 16 }, { INK, 0, 0, c.width, 2 }, { LACQUER[2], 0, 2, c.width, 6 },
    { LACQUER[1], 0, 2, c.width, 1 }, { INK, 0, 8, c.width, 1 } }, 0, top)
end

function GhostWall.draw(c)
  c:boxes({ { WOOD[3], 0, 0, c.width, 48 }, { WOOD[2], 0, 1, c.width, 3 }, { INK, 0, 7, c.width, 1 },
    { WOOD[2], 0, 40, c.width, 6 }, { WOOD[1], 0, 40, c.width, 1 }, { INK, 0, 47, c.width, 1 } })
  for x = 0, c.width - 1, 64 do
    window(c, x + 9)
    window(c, x + 34)
  end
  for x = 0, c.width, 64 do pillar(c, x == 0 and 0 or x - 6) end
  curtain(c)
  seal(c, CURTAIN.x + CURTAIN.w / 2, 25)
  c:shade(7 * 16, 48, 12 * 16, 4, { 0.64, 0.64, 0.72 })
  front(c)
end

return GhostWall
