-- A small picture in memory: `width`, `height` and `pixels`, a colour as a
-- Game Boy Advance keeps it (0 to 0x7FFF) by y * width + x, nil where it is
-- see-through.  `lights` is what shines on it at night (Pixels:light), and `doors`
-- its doors (Pixels:door).
local Pixels = require((...):gsub("[^.]+$", "") .. "Pixels")

local Picture = {}

-- In a piece of a room: not a colour, but what is below, a tone darker
-- (src/RoomPainter.lua).
Picture.SHADOW = { 8, 0, 16 }

local packed = setmetatable({}, { __mode = "k" })

-- { r, g, b }, each up to 255, as one number.
function Picture.color(rgb)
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
  local canvas = Pixels.new(width, height, function(x, y, rgb) pixels[y * width + x] = Picture.color(rgb) end)
  canvas.get = function(x, y) return pixels[y * width + x] end
  draw(canvas)
  return { width = width, height = height, pixels = pixels, lights = canvas.lights, doors = canvas.doors }
end

return Picture
