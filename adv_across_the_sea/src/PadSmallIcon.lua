-- An item's picture made smaller: cut to what is drawn of it and shrunk whole,
-- since a line of words has no room for its 24 by 24.
local PadSmallIcon = {}
PadSmallIcon.__index = PadSmallIcon

local FULL, SAMPLES, SEEN, MOST = 24, 4, 0.5, 0.45

-- `drawIcon(id, x, y)`: the engine's; `size`: how wide and high at most.
function PadSmallIcon.new(drawIcon, size)
  return setmetatable({ drawIcon = drawIcon, size = size, made = {} }, PadSmallIcon)
end

function PadSmallIcon:pixels(id)
  local g = love.graphics
  local canvas = g.newCanvas(FULL, FULL)
  g.push("all")
  g.reset()
  g.setCanvas(canvas)
  g.clear(0, 0, 0, 0)
  self.drawIcon(id, 0, 0)
  g.pop()
  return canvas:newImageData()
end

-- The box round what is drawn, or nil.
local function boundsOf(pixels)
  local left, top, right, bottom = FULL, FULL, -1, -1
  for y = 0, FULL - 1 do
    for x = 0, FULL - 1 do
      if select(4, pixels:getPixel(x, y)) > SEEN then
        left, top, right, bottom = math.min(left, x), math.min(top, y), math.max(right, x), math.max(bottom, y)
      end
    end
  end
  if right >= 0 then return { x = left, y = top, width = right - left + 1, height = bottom - top + 1 } end
end

-- The middle colour of the square of the picture that a small pixel covers;
-- nil where there is little of it.
local function blend(pixels, box, x, y, by)
  local red, green, blue, all = 0, 0, 0, 0
  for step = 0, SAMPLES * SAMPLES - 1 do
    local across, down = step % SAMPLES, math.floor(step / SAMPLES)
    local r, g, b, a = pixels:getPixel(
      math.min(FULL - 1, box.x + math.floor((x + (across + 0.5) / SAMPLES) * by.x)),
      math.min(FULL - 1, box.y + math.floor((y + (down + 0.5) / SAMPLES) * by.y)))
    red, green, blue, all = red + r * a, green + g * a, blue + b * a, all + a
  end
  if all / (SAMPLES * SAMPLES) >= MOST then return red / all, green / all, blue / all, 1 end
end

function PadSmallIcon:shrunk(id)
  local pixels = self:pixels(id)
  local box = boundsOf(pixels)
  if not box then return false end
  local share = math.max(1, math.max(box.width, box.height) / self.size)
  local width = math.max(1, math.floor(box.width / share + 0.5))
  local height = math.max(1, math.floor(box.height / share + 0.5))
  local out, by = love.image.newImageData(width, height), { x = box.width / width, y = box.height / height }
  for y = 0, height - 1 do
    for x = 0, width - 1 do
      local r, g, b, a = blend(pixels, box, x, y, by)
      if r then out:setPixel(x, y, r, g, b, a) end
    end
  end
  local image = love.graphics.newImage(out)
  image:setFilter("nearest", "nearest")
  return image
end

-- An image, or false for an item with no picture.
function PadSmallIcon:of(id)
  if self.made[id] == nil then self.made[id] = self:shrunk(id) end
  return self.made[id]
end

return PadSmallIcon
