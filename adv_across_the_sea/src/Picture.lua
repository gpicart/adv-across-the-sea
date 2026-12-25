-- A small picture in memory: `width`, `height` and `pixels`, a colour as a
-- Game Boy Advance keeps it (0 to 0x7FFF) by y * width + x, nil where it is
-- see-through.
local Pixels = require((...):gsub("[^.]+$", "") .. "Pixels")

local Picture = {}

-- In place of a colour: whatever is there, darker.
Picture.SHADE = {}
local SHADED = -1
local dark = {}

local packed = setmetatable({}, { __mode = "k" })

-- A colour in the shadow.
function Picture.shaded(color)
  if not dark[color] then
    local r, g, b = Picture.rgb(color)
    dark[color] = Picture.color({ r * 0.64, g * 0.66, b * 0.66 })
  end
  return dark[color]
end

function Picture.isShade(color) return color == SHADED end

-- { r, g, b }, each up to 255, as one number.
function Picture.color(rgb)
  if rgb == Picture.SHADE then return SHADED end
  local value = packed[rgb]
  if not value then
    value = math.floor(rgb[1] / 8) + math.floor(rgb[2] / 8) * 32 + math.floor(rgb[3] / 8) * 1024
    packed[rgb] = value
  end
  return value
end

-- And back.
function Picture.rgb(color)
  local r, g, b = color % 32, math.floor(color / 32) % 32, math.floor(color / 1024)
  return math.floor(r * 255 / 31 + 0.5), math.floor(g * 255 / 31 + 0.5), math.floor(b * 255 / 31 + 0.5)
end

-- `draw` gets a canvas of src/Pixels.lua.
function Picture.draw(width, height, draw)
  local pixels = {}
  draw(Pixels.new(width, height, function(x, y, rgb) pixels[y * width + x] = Picture.color(rgb) end))
  return { width = width, height = height, pixels = pixels }
end

return Picture
