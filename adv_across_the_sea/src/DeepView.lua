-- How a room without a ground (src/HoleFloor.lua) is seen from above: the
-- deeper a thing is, the smaller it is and the slower it goes by.
local DeepView = {}
DeepView.__index = DeepView

local EYE = 190 -- from the eye to what is walked, in pixels of the map
local TILT = 30 -- how much lower the deepest is seen than it would be

local function round(value) return math.floor(value + 0.5) end
DeepView.round = round

-- How large a thing is seen so many pixels down, and how deep one is that is
-- seen so large.
function DeepView.sizeAt(depth) return EYE / (EYE + depth) end
function DeepView.depthOf(size) return EYE * (1 / size - 1) end

-- `at`: w and h of the screen, x and y the point of the map in its middle;
-- game, floor, player, and fall (src/DeepFall.lua).
function DeepView.new(at) return setmetatable(at, DeepView) end

-- Where a point of the map is seen at a depth.
function DeepView:seen(size, x, y)
  return round(self.w / 2 + (x - self.x) * size), round(self.h / 2 + (y - self.y) * size + TILT * (1 - size))
end

-- Nothing is seen past the map's own edges.
function DeepView:blacken()
  local g = love.graphics
  local left, top = self:seen(1, 0, 0)
  local right, bottom = self:seen(1, self.floor.wide, self.floor.high)
  g.setColor(0, 0, 0, 1)
  g.rectangle("fill", 0, 0, self.w, top)
  g.rectangle("fill", 0, bottom, self.w, math.max(0, self.h - bottom))
  g.rectangle("fill", 0, 0, left, self.h)
  g.rectangle("fill", right, 0, math.max(0, self.w - right), self.h)
end

return DeepView
