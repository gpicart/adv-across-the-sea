-- Paints the postcard beside a short list of the POKéPAD, and the stamp of a
-- saved game, from src/PadPictures.lua.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PadPictures = require(folder .. "PadPictures")
local PassPainter = require(folder .. "PassPainter")

local PadPostcard = {}

local C = PadPainter.COLORS
local INK, PAPER, EDGE, SHADE = "24223a", "fffaea", "b8a474", "dccca0"

PadPostcard.CARD = { x = 115, y = 34, width = 106, height = 92 }
PadPostcard.PICTURE = { x = 10, y = 7, width = 86, height = 54 } -- on the card

-- The Battle Pyramid: seven floors, five lines each, from the lowest one up.
-- They are drawn dark; the one the player is on is lit, and those below it
-- are as by day.  The same letters of the picture, by what they are.
local PYRAMID = { base = 47, height = 5, middle = 41, floors = 7 }
local DARK = { "c8a0a0", "a88090", "84607c", "6c4c6c", "54385c", "442c50", "382444" }
local LIT = { "fffbd0", "fff0a0", "ffd048", "e89c28", "d87c24", "b05c1c", "fffbe0" }
local DONE = { "fce4b0", "f0cc90", "d8a068", "b87c4c", "94584c", "783f44", "ffd878" }
local RAYS_FROM = 3 -- lower than that the palms are in the way
local RAY = "ffe070"
-- The light at the right of the lit floor, from its middle.
local RAYS = { { 0, 0 }, { 1, 0 }, { 2, 0 }, { 3, 0 }, { 0, -3 }, { 1, -4 }, { 2, -5 }, { 0, 3 }, { 1, 3 }, { 2, 4 } }

local function swapped(colors, looks)
  local by, out = {}, {}
  for index, hex in ipairs(DARK) do by[hex] = looks[index] end
  for letter, hex in pairs(colors) do out[letter] = by[hex] or hex end
  return out
end

local function stamp(on, picture, x, y, colorsOf)
  for line, row in ipairs(picture.rows) do
    local colors = colorsOf and colorsOf(line - 1) or picture.colors
    for column = 1, #row do
      local hex = colors[row:sub(column, column)]
      if hex then on:rect(hex, x + column - 1, y + line - 1, 1, 1) end
    end
  end
end

local function rays(on, x, y, floor)
  local half = floor < PYRAMID.floors and 35 - floor * 4 or 6
  local height = y + PYRAMID.base - floor * PYRAMID.height - 3
  for _, side in ipairs({ -1, 1 }) do
    for _, at in ipairs(RAYS) do
      on:rect(RAY, x + PYRAMID.middle + side * (half + 4 + at[1]), height + at[2], 1, 1)
    end
  end
end

-- `floor`: 0 is the lowest, 7 the top of all.
local function pyramid(on, x, y, floor)
  local picture = PadPictures.pyramid
  local lit, done = swapped(picture.colors, LIT), swapped(picture.colors, DONE)
  stamp(on, picture, x, y, function(line)
    local at = math.floor((PYRAMID.base - 1 - line) / PYRAMID.height)
    if at < 0 or at > floor or at >= PYRAMID.floors then return picture.colors end
    return at == floor and lit or done
  end)
  if floor >= RAYS_FROM then rays(on, x, y, floor) end
end

local function pin(on, x, y)
  on:rect(C.bronze, x, y, 3, 3)
  on:rect(C.bright, x, y, 2, 1)
end

-- A sheet of white paper with its shade.
function PadPostcard.sheet(on, width, height)
  on:rect(SHADE, 2, 2, width, height)
  on:rect(EDGE, 0, 0, width, height)
  on:rect(PAPER, 1, 1, width - 2, height - 2)
end

-- `floor` is the Battle Pyramid's.
function PadPostcard.card(name, floor)
  local size, at = PadPostcard.CARD, PadPostcard.PICTURE
  local on = PassPainter.new(size.width + 2, size.height + 2)
  PadPostcard.sheet(on, size.width, size.height)
  on:rect(INK, at.x - 1, at.y - 1, at.width + 2, at.height + 2)
  if name == "pyramid" then pyramid(on, at.x, at.y, floor) else stamp(on, PadPictures[name], at.x, at.y) end
  pin(on, 2, 2)
  pin(on, size.width - 5, 2)
  return on:image()
end

function PadPostcard.stamp()
  local picture = PadPictures.stamp
  local on = PassPainter.new(#picture.rows[1], #picture.rows)
  stamp(on, picture, 0, 0)
  return on:image()
end

return PadPostcard
