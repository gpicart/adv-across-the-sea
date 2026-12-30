-- The spring in Ecruteak City's pond, put together from Kanto's own blocks as
-- the player's import has them (src/HostTiles.lua): a small hill, as those of
-- its towns, two rocks of its sea, and down its front the waterfall of its
-- routes, which moves as it does there.  Only the rings on the pond are drawn here, in the colours of
-- that water.

local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")

local PondSpring = { FRAMES = 16 } -- its pictures, one after another and again

local CELL, WIDE = 16, 80
local GRASS = { 0x008, 0x009, 0x010, 0x011 }
local HILL_AT = 16 -- the column where it begins
local HILL = { { 0x068, 0x069, 0x06A }, { 0x078, 0x079, 0x07A } }
-- The waterfall, from its crest down: a block of it, its first line and its
-- last in the picture, and the line of the block it begins with.
local FALLS = { { 0x127, 4, 15, 4 }, { 0x12F, 16, 31, 0 }, { 0x137, 32, 38, 0 } }
local LEFT = 32 -- the column where it begins
local PACE = 2 -- pictures each frame of Kanto's water is seen
local CREST = { 4, 2, 1, 1 } -- pixels its first lines lose at each side
local BANK = { 90, 58, 66 } -- the wet rock at its sides
local FOAM = { from = 30, spread = 3 } -- the line where it opens, and by how much
local RINGS = { { 206, 231, 255 }, { 140, 189, 239 } } -- near the foam and further away

local ROCK = { { 0x110, 0x111 }, { 0x118, 0x119 } }
local ROCKS_AT = { { -3, 13 }, { 51, 17 } } -- the column and the line of each

local function eachPixel(draw)
  for at = 0, CELL * CELL - 1 do draw(at, at % CELL, math.floor(at / CELL)) end
end

-- The hill without the grass around it.
local function hill(tiles, pixels)
  local grass = tiles:colorsOf(GRASS)
  for row, blocks in ipairs(HILL) do
    for column, block in ipairs(blocks) do
      local under, over = tiles:block(block, "under"), tiles:block(block, "over")
      eachPixel(function(at, x, y)
        local color = over[at] or under[at]
        if color and not grass[color] then
          pixels[((row - 1) * CELL + y) * WIDE + HILL_AT + (column - 1) * CELL + x] = color
        end
      end)
    end
  end
end

-- The sea is bluer than its rocks and their foam.
local function isSea(color)
  local red, _, blue = Picture.rgb(color)
  return blue - red > 50
end

local function rock(tiles, pixels, left, top)
  for row, blocks in ipairs(ROCK) do
    for column, block in ipairs(blocks) do
      local colors = tiles:frame("water", block, 0)
      eachPixel(function(at, x, y)
        local across = left + (column - 1) * CELL + x
        if across >= 0 and across < WIDE and not isSea(colors[at]) then
          pixels[(top + (row - 1) * CELL + y) * WIDE + across] = colors[at]
        end
      end)
    end
  end
end

-- How much wider than its block the water is at a line, to each side: it is
-- rounder at its crest, opens where it meets the pond and ends in a curve.
local function spread(line, last)
  local cut = CREST[line - FALLS[1][2] + 1]
  if cut then return -cut end
  if line < FOAM.from then return 0 end
  return math.min(FOAM.spread, line - FOAM.from + 1, (last - line) * 2)
end

local function waterfall(tiles, pixels, frame)
  local last = FALLS[#FALLS][3]
  for _, part in ipairs(FALLS) do
    local block = tiles:frame("water", part[1], math.floor(frame / PACE))
    for line = part[2], part[3] do
      local more = spread(line, last)
      if line < FOAM.from then
        pixels[line * WIDE + LEFT - more - 1] = Picture.color(BANK)
        pixels[line * WIDE + LEFT + CELL + more] = Picture.color(BANK)
      end
      for x = -more, CELL - 1 + more do
        pixels[line * WIDE + LEFT + x] = block[(line - part[2] + part[4]) * CELL + x % CELL]
      end
    end
  end
end

-- `frame`: which of its pictures, from 0.
function PondSpring.hill(tiles, frame)
  local pixels = {}
  hill(tiles, pixels)
  for _, at in ipairs(ROCKS_AT) do rock(tiles, pixels, at[1], at[2]) end
  waterfall(tiles, pixels, frame or 0)
  return { width = WIDE, height = 3 * CELL, pixels = pixels }
end

-- The rings, on the five cells by two before the hill: half the width of each,
-- half its height, and how much of its front is seen, in degrees.
local SIZES = { { 12, 4, 50 }, { 19, 7, 45 }, { 26, 10, 38 }, { 33, 13, 28 } }
local MIDDLE = { x = 39.5, y = 8 }
local HOLD = PondSpring.FRAMES / #SIZES -- pictures each size is seen

local function ring(c, size, tone)
  for x = -size[1], size[1] do
    local away = math.deg(math.asin(math.abs(x) / size[1]))
    local down = math.sqrt(1 - (x / size[1]) ^ 2) * size[2]
    if away < size[3] and (away > 12 or size[1] < 20) then
      c:dot(tone, math.floor(MIDDLE.x + x + 0.5), math.floor(MIDDLE.y + down + 0.5))
    end
  end
end

-- What goes out on the pond, two at a time; see-through elsewhere.
function PondSpring.rings(_, frame)
  local step = math.floor((frame or 0) / HOLD)
  return Picture.draw(5 * CELL, 2 * CELL, function(c)
    for number = 0, 1 do
      local at = (step + number * 2) % #SIZES + 1
      ring(c, SIZES[at], RINGS[at < 3 and 1 or 2])
    end
  end)
end

return PondSpring
