-- Paints the still parts of the passport, a pixel at a time, on a
-- picture of its own.
local PassPainter = {}
PassPainter.__index = PassPainter

local WIDTH, HEIGHT = 240, 160

-- "rrggbb" as LOVE's numbers, with `alpha` if it is not whole.
function PassPainter.color(hex, alpha)
  local value = tonumber(hex, 16)
  return { math.floor(value / 65536) / 255, math.floor(value / 256) % 256 / 255, value % 256 / 255, alpha or 1 }
end

-- As big as the screen unless told.
function PassPainter.new(width, height)
  width, height = width or WIDTH, height or HEIGHT
  return setmetatable({ width = width, height = height, data = love.image.newImageData(width, height) }, PassPainter)
end

function PassPainter:image()
  local image = love.graphics.newImage(self.data)
  image:setFilter("nearest", "nearest")
  return image
end

function PassPainter:rect(hex, x, y, width, height)
  local color = PassPainter.color(hex)
  for row = math.max(0, y), math.min(self.height, y + height) - 1 do
    for column = math.max(0, x), math.min(self.width, x + width) - 1 do
      self.data:setPixel(column, row, color[1], color[2], color[3], 1)
    end
  end
end

-- A box with its corners cut.
function PassPainter:box(hex, x, y, width, height)
  self:rect(hex, x + 2, y, width - 4, height)
  self:rect(hex, x + 1, y + 1, width - 2, height - 2)
  self:rect(hex, x, y + 2, width, height - 4)
end

function PassPainter:disc(hex, x, y, radius)
  for row = -radius, radius do
    local half = math.floor(math.sqrt(radius * radius - row * row) + 0.5)
    self:rect(hex, x - half, y + row, half * 2 + 1, 1)
  end
end

-- Colours one under the other, from edge to edge, every other pixel mixed
-- where two meet.
function PassPainter:bands(colors, y, height)
  for index, hex in ipairs(colors) do
    local top = y + math.floor((index - 1) * height / #colors)
    self:rect(hex, 0, top, self.width, y + math.floor(index * height / #colors) - top)
    if index > 1 then
      for x = 0, self.width - 1, 2 do self:rect(hex, x, top - 1, 1, 1) end
    end
  end
end

-- Land that rises `rise(x)` pixels over `base`: `colors` are its body, its
-- edge and its beach.
function PassPainter:coast(colors, first, last, base, rise)
  for x = first, last do
    local height = math.floor(rise(x))
    if height > 0 then
      self:rect(colors[1], x, base - height, 1, height)
      self:rect(colors[2], x, base - height, 1, math.min(height, x * 7 % 5 == 0 and 3 or 2))
      if height > 6 then self:rect(colors[3], x, base - 3, 1, 3) end
    end
  end
end

return PassPainter
