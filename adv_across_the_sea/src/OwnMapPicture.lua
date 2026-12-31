-- The drawing of the page of a region that is read from no game, laid out
-- for Emerald's map screen and in the manner of its own map: the land by its
-- height, the routes over it and a button for each town.
local OwnMapPicture = {}

local SIZE = 512 -- what the engine's map is: larger than the screen, and it goes round
local LEFT, TOP, WIDTH, HEIGHT = 8, 16, 224, 120
local SQUARE = 8

local function rgb(hex)
  return { tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255 }
end
local function colors(...)
  local out = {}
  for i, hex in ipairs({ ... }) do out[i] = rgb(hex) end
  return out
end

-- From the lowest ground to the highest, and the sea's two stripes.
local LAND = colors("0c7418", "38a020", "60c428", "90dc48", "c4f070")
local ROAD = colors("d89820", "e8b03c", "f0c858", "f4d878", "f8e8a0")
local SEA, ROUTE = colors("98b8f8", "a8ccfc"), colors("3888e0", "50a0e8")
local HEIGHTS = { ["~"] = 0, a = 1, b = 2, c = 3, d = 4, e = 5 }
-- A town's button: its edge, its light and its color, a dark one for the shade.
local BUTTON = { "_####_", "#oo=+#", "#o==+#", "#===+#", "#++++#", "_####_" }
local INK = { ["#"] = rgb("404860"), o = rgb("ffe8d8"), ["="] = rgb("f04828"), ["+"] = rgb("a81820") }

-- The height of each pixel: rows and columns from 0.
function OwnMapPicture.heights(land)
  local out = {}
  for i, line in ipairs(land) do
    local row, x = {}, 0
    for letter, count in line:gmatch("(.)(%d+)") do
      for _ = 1, tonumber(count) do
        row[x], x = HEIGHTS[letter], x + 1
      end
    end
    out[i - 1] = row
  end
  return out
end

-- The same as src/MapLand.lua has it.
function OwnMapPicture.land(land)
  local out = {}
  for y, row in pairs(OwnMapPicture.heights(land)) do
    for x = 0, WIDTH - 1 do out[y * WIDTH + x] = row[x] end
  end
  return out
end

-- What is on each square: "road", "sea" or "town".
local function squaresOf(places)
  local out = {}
  for _, place in ipairs(places.list) do
    for _, square in ipairs(place.under and {} or place.squares) do
      out[square[2] * WIDTH + square[1]] = place.town and "town" or place.sea and "sea" or "road"
    end
  end
  return out
end

local function button(x, y)
  local line = BUTTON[y % SQUARE]
  local letter = line and line:sub(x % SQUARE, x % SQUARE)
  return letter and INK[letter]
end

-- Returns what the pixel (x, y) of the drawing is; `bare`: only the ground.
function OwnMapPicture.sampler(land, places)
  local heights, squares = OwnMapPicture.heights(land), squaresOf(places)
  return function(x, y, bare)
    local kind = not bare and squares[math.floor(y / SQUARE) * WIDTH + math.floor(x / SQUARE)]
    local height, stripe = heights[y][x], math.floor(y / 2) % 2 + 1
    local color = kind == "town" and button(x, y)
    if color then return color end
    if height == 0 then return (kind == "sea" and ROUTE or SEA)[stripe] end
    return (kind and ROAD or LAND)[height]
  end
end

-- The same up to 255, as three numbers.
function OwnMapPicture.colors(land, places)
  local sample = OwnMapPicture.sampler(land, places)
  return function(x, y)
    local color = sample(x, y)
    return color[1] * 255, color[2] * 255, color[3] * 255
  end
end

-- Past an edge: what the engine shows there is little.
local function past(at) return at > SIZE - 128 and at - SIZE or at end
local function mirrored(at, size) return math.max(0, math.min(size - 1, at < 0 and -1 - at or 2 * size - 1 - at)) end

-- To the west and the south there is only sea; the land goes on to the north
-- and the east, as in a mirror and without its roads.
local function colorAt(sample, x, y)
  if x < 0 or y >= HEIGHT then return SEA[math.floor(y / 2) % 2 + 1] end
  local isPast = y < 0 or x >= WIDTH
  if y < 0 then y = mirrored(y, HEIGHT) end
  if x >= WIDTH then x = mirrored(x, WIDTH) end
  return sample(x, y, isPast)
end

function OwnMapPicture.paint(land, places)
  local sample, data = OwnMapPicture.sampler(land, places), love.image.newImageData(SIZE, SIZE)
  data:mapPixel(function(x, y)
    local color = colorAt(sample, past(x - LEFT), past(y - TOP))
    return color[1], color[2], color[3], 1
  end)
  local image = love.graphics.newImage(data)
  image:setFilter("nearest", "nearest")
  return image
end

return OwnMapPicture
