-- The light in a room of the player's by the hour (src/HomeHours.lua): the
-- evening warms it, and at night it is dark but for the lamp on the desk.
-- The glass of the windows keeps its colours.
local folder = (...):gsub("[^.]+$", "")
local HomeHours = require(folder .. "HomeHours")

local HomeLight = {}
HomeLight.__index = HomeLight

local REACH = 84 -- pixels, from the lamp to the dark
local FULL = 1.15 -- more than one: the light is whole for a while
-- Few, as a map has 240 colours for the room and all that is put in it.
local STEPS = 5
local WARM = { 1.04, 0.99, 0.84 }
local SHADE = 31 + 30 * 32 + 22 * 1024

-- `lights`: the boxes of glass of the room's picture; `lamp`: that of the
-- lamp's shade.  Nil when that hour changes nothing.
function HomeLight.new(part, lights, lamp)
  local hour = HomeHours.of(part)
  if not hour.tint then return nil end
  return setmetatable({ tint = hour.tint, lights = lights or {}, lamp = hour.isDark and lamp or nil,
    mixed = {} }, HomeLight)
end

local function isIn(box, x, y)
  return x >= box.x and x < box.x + box.w and y >= box.y and y < box.y + box.h
end

function HomeLight:isGlass(x, y)
  for _, box in ipairs(self.lights) do
    if isIn(box, x, y) then return true end
  end
  return false
end

-- How much of the lamp gets there, from 0 to 1.
function HomeLight:lit(x, y)
  local lamp = self.lamp
  if not lamp then return 0 end
  local dx, dy = x - lamp.x - lamp.w / 2, (y - lamp.y - lamp.h / 2) * REACH / 73 -- wider than high
  local light = math.max(0, 1 - math.sqrt(dx * dx + dy * dy) / REACH) * FULL
  return math.floor(math.min(1, light) * STEPS + 0.5) / STEPS
end

-- A colour with that much of the lamp.
function HomeLight:mix(color, lit)
  local tones, out, step = { color % 32, math.floor(color / 32) % 32, math.floor(color / 1024) }, 0, 1
  for i, tone in ipairs(tones) do
    local left = self.tint[i] + (WARM[i] - self.tint[i]) * lit
    out = out + math.min(31, math.floor(tone * left + 0.5)) * step
    step = step * 32
  end
  return out
end

-- A colour of the room at a pixel of it.
function HomeLight:shade(x, y, color)
  if color == 0 then return color end
  local lit = self:lit(x, y)
  local known = self.mixed[lit] or {}
  self.mixed[lit] = known
  known[color] = known[color] or self:mix(color, lit)
  return known[color]
end

-- All of a room's layers, `wide` pixels each line.
function HomeLight:fall(under, over, wide)
  for at, color in pairs(under) do
    local x, y = at % wide, math.floor(at / wide)
    if self.lamp and isIn(self.lamp, x, y) then
      under[at] = SHADE
    elseif not self:isGlass(x, y) then
      under[at] = self:shade(x, y, color)
    end
  end
  for at, color in pairs(over) do over[at] = self:shade(at % wide, math.floor(at / wide), color) end
end

-- What is put on the cell whose corner is at (left, top), 16 pixels a line.
function HomeLight:on(piece, left, top)
  local out = {}
  for at, color in pairs(piece) do out[at] = self:shade(left + at % 16, top + math.floor(at / 16), color) end
  return out
end

return HomeLight
