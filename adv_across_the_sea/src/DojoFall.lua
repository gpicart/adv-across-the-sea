-- The waterfall of Cianwood City's GYM (src/DojoFloor.lua), and what is
-- before it: a rope with papers, boulders with stone lamps, and two banners.

local DojoFall = {}

local INK, WHITE = { 74, 57, 74 }, { 255, 255, 255 }
local WATER = { { 206, 239, 255 }, { 123, 189, 247 }, { 90, 165, 231 }, { 66, 132, 206 } }
local FALL = { x = 80, w = 256, h = 112 }
DojoFall.LEFT, DojoFall.WIDE, DojoFall.BOTTOM = FALL.x, FALL.w, FALL.h
local PHASE = { 0, 5, 2, 9, 4, 12, 7, 1, 10, 3, 14, 6, 11, 8, 13, 15 } -- of each column of its tile
local LIT = { [3] = true, [6] = true, [11] = true, [14] = true }
local FOAM = { "....##....##..", "..######..######", "################", "wwwwwwwwwwwwwwww", "################",
  ".##..####..##.##" }
local FOAM_AT, SPLASH = 108, { 222, 239, 255 }
DojoFall.CELLS = 8 -- rows from the top of the room
DojoFall.FRAMES = 8 -- its pictures, one after another and again
local DROP = 2 -- pixels it comes down from one to the next
local TOSS = { 0, 5, 11, 6 } -- how far aside the foam is, two pictures each

local function falling(c, frame)
  for y = 0, FALL.h - 1 do
    for x = FALL.x, FALL.x + FALL.w - 1 do
      local column = x % 16
      local down = (y - frame * DROP + PHASE[column + 1]) % 16
      local isWhite, isDark = (column == 2 or column == 10) and down < 11, column == 0 or column == 8
      c:dot(WATER[isWhite and 1 or (LIT[column] or down < 3) and 2 or isDark and 4 or 3], x, y)
    end
  end
end

local function foam(c, frame)
  local aside = TOSS[math.floor(frame / 2) % #TOSS + 1]
  for x = FALL.x, FALL.x + FALL.w - 1 do
    local at = (x + aside) % 16 + 1
    for line, row in ipairs(FOAM) do
      local letter = row:sub(at, at)
      if letter == "#" then c:box(WHITE, x, FOAM_AT + (line - 1) * 2, 1, 2) end
      if letter == "w" then c:box(SPLASH, x, FOAM_AT + (line - 1) * 2, 1, 2) end
    end
  end
end

-- `frame`: which of its pictures, from 0.
function DojoFall.water(c, frame)
  falling(c, frame or 0)
  foam(c, frame or 0)
end

local ROCK = { { 214, 181, 148 }, { 189, 148, 123 }, { 156, 115, 99 }, { 107, 74, 74 } }

local function boulder(c, x, y, wide, high)
  c:oval({ 222, 239, 255 }, x, y + high * 0.45, wide + 3, high * 0.7)
  c:oval(INK, x, y, wide + 1, high + 1)
  c:oval(ROCK[3], x, y, wide, high)
  c:oval(ROCK[2], x - 1, y - 1.5, wide - 2, high - 2.5)
  c:oval(ROCK[1], x - wide * 0.25, y - high * 0.35, wide * 0.55, high * 0.42)
  c:oval({ 99, 156, 82 }, x + wide * 0.2, y - high * 0.62, wide * 0.35, high * 0.2)
  c:dot(ROCK[4], x + wide * 0.3, y + high * 0.2)
  c:box(ROCK[3], math.floor(x - wide * 0.2), math.floor(y + high * 0.3), 4, 1)
end

local LAMP = { "....k....", "..kkgkk..", ".kgggggk.", "kGGGGGGGk", ".kkyykkk.", "..kyygk..", "..kyygk..", ".kGGGGGk.",
  "...kgk...", "...kgk...", "..kgggk..", ".kkkkkkk." }

local function lamps(c)
  for _, x in ipairs({ 58, 350 }) do
    c:stamp(LAMP, { k = INK, g = { 206, 206, 214 }, G = { 148, 148, 173 }, y = { 255, 222, 115 } }, x, 108)
  end
end

local ROPE = { { 255, 222, 148 }, { 231, 189, 115 }, { 198, 148, 82 }, { 99, 66, 49 } }
local PAPER = { "wwww.", "wwws.", ".wwww", ".swww", "wwww.", "wwws.", ".www." }

-- How low the rope hangs at a column.
local function hang(x)
  local y = 52 + 14 * (1 - ((x - 208) / 140) ^ 2)
  return math.floor(y)
end

local function rope(c)
  for x = FALL.x - 8, FALL.x + FALL.w + 7 do
    local y = hang(x)
    c:box(ROPE[4], x, y - 1, 1, 7)
    for line = 0, 4 do
      local twist = (x + line) % 6
      c:dot(ROPE[twist < 2 and 1 or twist == 5 and 3 or 2], x, y + line)
    end
  end
  for _, x in ipairs({ 108, 156, 206, 256, 304 }) do
    local y = hang(x)
    c:box(ROPE[3], x + 1, y + 4, 2, 3)
    c:stamp(PAPER, { w = WHITE, s = { 189, 198, 222 } }, x, y + 7)
    c:box({ 148, 165, 198 }, x, y + 14, 5, 1)
  end
end

local WORDS = { "..k..", "kkkkk", "..k..", ".k.k.", "k...k", ".....", "kkkkk", "..k..", ".kkk.", "..k.k", "kkk..",
  ".....", "..k..", "kkkkk", ".k.k.", "k...k" }

-- What CHUCK thinks, on a banner.
local function banner(c, x)
  c:boxes({ { INK, 0, 0, 14, 34 }, { { 148, 66, 57 }, 1, 1, 12, 32 }, { { 255, 247, 231 }, 3, 3, 8, 28 } }, x, 112)
  c:stamp(WORDS, { k = { 57, 49, 66 } }, x + 5, 120)
end

-- The middle of each, and half its width and height.
local BOULDERS = { { 62, 132, 17, 13 }, { 92, 120, 12, 9 }, { 354, 132, 17, 13 }, { 324, 120, 12, 9 },
  { 44, 150, 10, 7 },
  { 372, 150, 10, 7 } }

function DojoFall.things(c)
  for _, one in ipairs(BOULDERS) do boulder(c, unpack(one)) end
  lamps(c)
  rope(c)
  banner(c, 118)
  banner(c, 284)
end

return DojoFall
