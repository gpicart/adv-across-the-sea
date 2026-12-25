-- A region's drawing of its map, laid out for Emerald's map screen: its game
-- leaves a border around it and draws a button on the sea.
local RegionMapPicture = {}

-- What the engine's map is: larger than the screen, and it goes round.
local SIZE = 512
-- Where the drawing is in the region's picture, and its button there.
local LEFT, TOP, RIGHT, BOTTOM = 24, 16, 215, 159
local BUTTON = { left = 192, top = 128 }
local OPEN_SEA = RIGHT - 2 -- a column with nothing but sea
local STRIPES = 8 -- its lines are the same again after these

-- How far the drawing is moved: two tiles to the left and two up.
RegionMapPicture.SHIFT = 16

-- Past the edges, the last column or row of land goes on.
local function source(x, y)
  if x > SIZE - 128 then x = x - SIZE end
  if y > SIZE - 128 then y = y - SIZE end
  return x + RegionMapPicture.SHIFT, y + RegionMapPicture.SHIFT
end

local function isButton(x, y)
  return x >= BUTTON.left and y >= BUTTON.top
end

-- `at(x, y)` gives a pixel of the region's picture.  Returns what the pixel
-- (x, y) of the engine's map is.
function RegionMapPicture.sampler(at)
  local sea = {}
  for y = 0, STRIPES - 1 do sea[y] = { at(OPEN_SEA, TOP + y) } end
  local function isSea(r, g, b)
    for y = 0, STRIPES - 1 do
      local c = sea[y]
      if c[1] == r and c[2] == g and c[3] == b then return true end
    end
    return false
  end
  return function(x, y)
    x, y = source(x, y)
    local line = sea[(y - TOP) % STRIPES]
    if x > RIGHT or y > BOTTOM or isButton(x, y) then return unpack(line) end
    local r, g, b, a = at(math.max(x, LEFT), math.max(y, TOP))
    if isSea(r, g, b) then return unpack(line) end
    return r, g, b, a
  end
end

-- `patches`: { data, x, y }, drawn on the region's picture first.
function RegionMapPicture.compose(data, patches)
  for _, patch in ipairs(patches) do data:paste(patch.data, patch.x, patch.y, 0, 0, patch.data:getDimensions()) end
  local pixel = RegionMapPicture.sampler(function(x, y) return data:getPixel(x, y) end)
  local out = love.image.newImageData(SIZE, SIZE)
  out:mapPixel(pixel)
  local image = love.graphics.newImage(out)
  image:setFilter("nearest", "nearest")
  return image
end

return RegionMapPicture
