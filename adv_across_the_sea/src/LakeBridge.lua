-- The wooden bridge of the lake before SPROUT TOWER, for src/LakeThings.lua,
-- drawn so that it is seen to rise: its boards are lightest at the top of the
-- arch and wider on the side towards us, the rails throw their shadow on them,
-- and the shade on the water is furthest from the bridge where it is highest.
--
-- The boards begin and end with the cells that are walked.  Only the posts
-- are higher than them, as what is higher goes over whoever is walking there.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local LakeBridge = {}

local INK = Parts.INK
local PLANK = { { 206, 206, 231 }, { 181, 181, 214 }, { 156, 156, 198 }, { 132, 132, 173 }, { 107, 107, 148 },
  { 82, 82, 123 } }
local STONE = { { 231, 231, 239 }, { 206, 206, 222 }, { 173, 173, 198 }, { 140, 140, 173 }, { 107, 107, 140 } }

local CELL, WIDTH = 16, 64
local ABOVE = 10 -- how much higher than the boards the posts begin
local DECK = { left = 14, right = 49 }
local RAILS = { 7, 50 }
local RAIL = { false, 1, 3, 4, 4, 5, false } -- tones across a rail; false: its outline
local POST = { w = 9, h = 20 }
local STUD = { w = 9, h = 9 }
local SHADOW = 3 -- pixels of the boards in the shade of the left rail
local REACH = { left = 1, right = 3, rise = 3 } -- of the shade on the water, and how much more at the top
local DARK_WATER = { block = 0x1A6, at = 6 * CELL } -- as before the lake's shore

-- How high the bridge is at a line, from 0 at its ends to 1.
local function rise(line, long) return math.sin(math.pi * (line + 0.5) / long) end

-- Where each board begins: from 4 pixels wide, far from us, to 7.
local function boardsOf(long)
  local starts, count = {}, math.floor(long / 5.4 + 0.5)
  for board = 0, count do
    local share = board / count
    starts[#starts + 1] = math.floor(long * (0.74 * share + 0.26 * share * share) + 0.5)
  end
  return starts
end

local function board(c, top, bottom, long)
  local height = rise((top + bottom) / 2, long)
  local tone = height > 0.9 and 1 or height > 0.55 and 2 or 3
  for line = top, bottom do
    for column = DECK.left, DECK.right do
      local grain = line > top and Pixels.chance(math.floor((column + top * 3) / 9), line, 5) > 0.86 and 1 or 0
      local shade = column < DECK.left + SHADOW and 1 or 0
      local at = line == bottom and 5 or tone + (line == top and 0 or 1) + math.max(grain, shade)
      c:dot(PLANK[math.min(6, at + (line == bottom and shade or 0))], column, ABOVE + line)
    end
  end
end

local function boards(c, long)
  local starts = boardsOf(long)
  for i = 1, #starts - 1 do board(c, starts[i], starts[i + 1] - 1, long) end
end

local function rail(c, x, long)
  for line = 0, long - 1 do
    local down = rise(line, long) > 0.7 and 0 or 1
    for column, tone in ipairs(RAIL) do
      c:dot(tone and PLANK[math.min(6, tone + down)] or INK, x + column - 1, ABOVE + line)
    end
  end
end

-- What a post ends in: a flat stone with its near edge in the shade.
local function cap(c, x, y, w)
  c:box(INK, x + 1, y, w - 2, 1)
  c:box(INK, x, y + 1, w, 5)
  c:box(STONE[2], x + 1, y + 1, w - 2, 3)
  c:box(STONE[1], x + 1, y + 1, w - 3, 1)
  c:box(STONE[1], x + 1, y + 1, 1, 3)
  c:box(STONE[4], x + 1, y + 4, w - 2, 1)
end

local function post(c, x, y)
  c:box(INK, x + 1, y + 5, POST.w - 2, POST.h - 6)
  c:box(STONE[3], x + 2, y + 6, POST.w - 4, POST.h - 8)
  c:box(STONE[2], x + 2, y + 6, 2, POST.h - 8)
  c:box(STONE[5], x + POST.w - 3, y + 6, 1, POST.h - 8)
  c:box(STONE[5], x + 2, y + 6, POST.w - 4, 1)
  c:box(INK, x, y + POST.h - 4, POST.w, 4)
  c:box(STONE[2], x + 1, y + POST.h - 4, POST.w - 2, 1)
  c:box(STONE[4], x + 1, y + POST.h - 3, POST.w - 2, 2)
  cap(c, x, y, POST.w)
end

-- A smaller one halfway, of which little more than its top is seen.
local function stud(c, x, y)
  c:box(INK, x + 1, y + 5, STUD.w - 2, STUD.h - 5)
  c:box(STONE[4], x + 2, y + 6, STUD.w - 4, STUD.h - 7)
  c:box(STONE[3], x + 2, y + 6, 2, STUD.h - 7)
  cap(c, x, y, STUD.w)
end

local function posts(c, x, long)
  -- As far from one top as from the other.
  stud(c, x, math.floor((ABOVE + long - POST.h) / 2))
  post(c, x, 0)
  post(c, x, ABOVE + long - POST.h)
end

-- The water darkened beside the bridge, more on the right, away from the light.
local function shade(picture, tiles, long)
  local color = tiles:block(DARK_WATER.block, "under")[DARK_WATER.at]
  local left, right = RAILS[1], RAILS[2] + #RAIL - 1
  for line = 0, long - 1 do
    local more = math.floor(REACH.rise * rise(line, long) + 0.5)
    local row = (ABOVE + line) * WIDTH
    for x = left - REACH.left - more, left - 1 do picture.pixels[row + x] = picture.pixels[row + x] or color end
    for x = right + 1, right + REACH.right + more do picture.pixels[row + x] = picture.pixels[row + x] or color end
  end
  return picture
end

-- `rows` cells long and four wide: the two of the middle are walked.
function LakeBridge.new(rows)
  local long = rows * CELL
  return function(tiles)
    return shade(Picture.draw(WIDTH, ABOVE + long, function(c)
      boards(c, long)
      for _, x in ipairs(RAILS) do
        rail(c, x, long)
        posts(c, x - 1, long)
      end
    end), tiles, long)
  end
end

return LakeBridge
