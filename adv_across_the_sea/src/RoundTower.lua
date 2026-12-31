-- Round buildings, seen a little from above: every part is a ring around the
-- same pole, wider or narrower by its height, so its courses, its bands and
-- its foot all bend alike.  The light comes from the left.
local folder = (...):gsub("[^.]+$", "")
local Pixels = require(folder .. "Pixels")

local RoundTower = {}
RoundTower.__index = RoundTower

local SUN = -0.8 -- where the light comes from, as an angle around the pole
local STEPS = 5 -- until the ring that a pixel is on is known well enough

-- `pole`: the column of its middle.  `tilt`: how much of a ring's depth is seen.
-- `ink`: the colour of its outlines.
function RoundTower.new(canvas, pole, tilt, ink)
  return setmetatable({ canvas = canvas, pole = pole, tilt = tilt, ink = ink }, RoundTower)
end

-- How much light a wall gets that looks that way, from 0 to 1.  On its right
-- edge a little comes back from the sea.
function RoundTower.light(turn)
  local back = turn > 1.15 and (turn - 1.15) * 0.35 or 0
  return math.max(0, math.min(0.999, 0.2 + 0.74 * math.cos(turn - SUN) + back))
end

-- One of `tones` for that much light, without mixing two of them.
function RoundTower.tone(tones, light, x, y)
  return Pixels.tone(tones, 1 - math.max(0, math.min(0.999, light)), x, y, 0)
end

-- Where a pixel is on a part: the line of its ring and the angle around the
-- pole, 0 in front; nil outside.  `radiusAt(line)`: how wide it is there.
function RoundTower:at(radiusAt, x, y)
  local line = y
  for _ = 1, STEPS do
    local radius = radiusAt(line)
    local side = (x - self.pole) / radius
    if side <= -1 or side >= 1 then return nil end
    line = y - radius * self.tilt * math.sqrt(1 - side * side)
  end
  return line, math.asin((x - self.pole) / radiusAt(line))
end

-- A part from line `top` to line `foot`.  `paint(turn, line, x, y)` gives the
-- colour of a pixel, or nil where it is not seen.  `edge`: it has an outline
-- below; `dome`: and above.
function RoundTower:part(part, paint)
  local reach = math.ceil(math.max(part.radiusAt(part.top), part.radiusAt(part.foot)))
  local function isOn(x, y)
    local line = self:at(part.radiusAt, x, y)
    return line and line >= part.top and line < part.foot
  end
  -- Where it ends at a side, or above if it is a dome.  Not where a neighbour
  -- only is of the part above: that would leave a line of dots.
  local function isSide(x, y)
    if part.dome and not isOn(x, y - 1) then return true end
    return not (self:at(part.radiusAt, x - 1, y) and self:at(part.radiusAt, x + 1, y))
  end
  for y = math.floor(part.top), math.ceil(part.foot + reach * self.tilt) do
    for x = math.floor(self.pole - reach), math.ceil(self.pole + reach) do
      local line, turn = self:at(part.radiusAt, x, y)
      if line and line >= part.top and line < part.foot then
        local isEdge = isSide(x, y) or part.edge and not isOn(x, y + 1)
        self.canvas:dot(isEdge and self.ink or paint(turn, line, x, y), x, y)
      end
    end
  end
end

-- What is seen of the top of a part: a disc.  `paint(x, y)`.
function RoundTower:disc(line, radius, paint)
  local high = radius * self.tilt
  local function isOn(x, y) return ((x - self.pole) / radius) ^ 2 + ((y - line) / high) ^ 2 <= 1 end
  for y = math.floor(line - high), math.ceil(line + high) do
    for x = math.floor(self.pole - radius), math.ceil(self.pole + radius) do
      local isRim = y < line and not isOn(x, y - 1) or math.abs(x - self.pole) > radius - 1
      if isOn(x, y) then self.canvas:dot(isRim and self.ink or paint(x, y), x, y) end
    end
  end
end

-- The pixel where an angle of a ring is seen.
function RoundTower:spot(radius, turn, line)
  return self.pole + radius * math.sin(turn), line + radius * self.tilt * math.cos(turn)
end

return RoundTower
