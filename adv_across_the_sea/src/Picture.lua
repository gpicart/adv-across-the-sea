-- A small picture in memory: `width`, `height` and `pixels`, a colour as a
-- Game Boy Advance keeps it (0 to 0x7FFF) by y * width + x, nil where it is
-- see-through.
local Pixels = require((...):gsub("[^.]+$", "") .. "Pixels")

local Picture = {}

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
  draw(Pixels.new(width, height, function(x, y, rgb) pixels[y * width + x] = Picture.color(rgb) end))
  return { width = width, height = height, pixels = pixels }
end

-- A copy with every colour changed by `change(r, g, b)`, which gives
-- { r, g, b } or nil to leave it.
function Picture.recolored(picture, change)
  local known, pixels = {}, {}
  for at, color in pairs(picture.pixels) do
    if known[color] == nil then
      local rgb = change(Picture.rgb(color))
      known[color] = rgb and Picture.color(rgb) or color
    end
    pixels[at] = known[color]
  end
  return { width = picture.width, height = picture.height, pixels = pixels }
end

return Picture
