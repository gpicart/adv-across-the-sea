-- Gears that turn and fit in one another, in pictures for each part of a
-- turn, so that the light always comes from the upper left.
local folder = (...):gsub("[^.]+$", "")
local DeepView = require(folder .. "DeepView")
local Pixels = require(folder .. "Pixels")

local Gears = {}

local TAU = 2 * math.pi
local TOOTH = 5 -- pixels of a gear's width for each of its teeth
local STEPS = 4 -- pictures from one tooth to the next
local INK = { 33, 33, 57 }

Gears.STEEL = { { 239, 247, 255 }, { 189, 198, 222 }, { 148, 156, 189 }, { 99, 107, 148 } }
Gears.BRASS = { { 255, 239, 165 }, { 231, 189, 90 }, { 189, 140, 66 }, { 123, 82, 57 } }
Gears.COPPER = { { 255, 206, 165 }, { 222, 140, 99 }, { 173, 99, 82 }, { 107, 57, 66 } }
Gears.MINT = { { 222, 255, 239 }, { 148, 222, 198 }, { 99, 173, 165 }, { 57, 107, 123 } }

-- Half the width of a gear, where it meets another.
function Gears.half(teeth) return teeth * TOOTH / 2 end

-- Whether a gear with `spokes` has metal at a point, turned by `angle`.
local function isMetal(x, y, teeth, spokes, angle)
  local far, half = math.sqrt(x * x + y * y), Gears.half(teeth)
  if far > half + 2.5 or far < 2.5 then return false end
  local round = math.atan2(y, x) - angle
  if far > half - 3 then
    local off = math.abs((round / TAU * teeth) % 1 - 0.5)
    return off < 0.3 - (far - half) * 0.035
  end
  local hub, rim = math.max(6, half * 0.24), half - 3 - math.max(5, half * 0.2)
  if far < hub or far > rim then return true end
  local off = math.abs((round / TAU * spokes + 0.5) % 1 - 0.5) / spokes * TAU * far
  return off < math.max(2.2, half * 0.075)
end

local function toneOf(far, half)
  local hub, rim = math.max(6, half * 0.24), half - 3 - math.max(5, half * 0.2)
  if math.abs(far - rim - 2.5) < 0.6 or math.abs(far - hub + 2) < 0.6 then return 3 end
  return 2
end

-- The gear from above, and its shape in one tone for its side.
local function pictures(teeth, spokes, tones, angle)
  local half = Gears.half(teeth)
  local reach = math.ceil(half + 3)
  local wide = reach * 2 + 1
  local metal = {}
  for y = -reach, reach do
    for x = -reach, reach do metal[(y + reach) * wide + x + reach] = isMetal(x, y, teeth, spokes, angle) end
  end
  local side = Pixels.image(wide, wide, function(c)
    for spot, isIn in pairs(metal) do
      if isIn then c:dot(tones[3], spot % wide, math.floor(spot / wide)) end
    end
  end)
  return { side = side, top = Pixels.image(wide, wide, function(c)
    for y = 1, wide - 2 do
      for x = 1, wide - 2 do
        local spot = y * wide + x
        if metal[spot] then
          local isLit = not (metal[spot - 1] and metal[spot - wide])
          local isEdge = not (metal[spot + 1] and metal[spot + wide])
          local far = math.sqrt((x - reach) ^ 2 + (y - reach) ^ 2)
          c:dot(tones[isEdge and 4 or isLit and 1 or toneOf(far, half)], x, y)
        elseif metal[spot - 1] or metal[spot - wide] then
          c:dot(INK, x, y)
        end
      end
    end
  end) }
end

local kinds = {}

-- The pictures of a kind of gear: they start again after a spoke.
local function kindOf(teeth, spokes, tones)
  local name = table.concat({ teeth, spokes, tostring(tones) }, "/")
  if not kinds[name] then
    local count = teeth / spokes * STEPS
    kinds[name] = { count = count, turn = TAU / spokes }
    for i = 1, count do kinds[name][i] = pictures(teeth, spokes, tones, (i - 1) / count * TAU / spokes) end
  end
  return kinds[name]
end

-- A gear at x, y of the map, seen so large; teeth over spokes must be whole.
function Gears.first(x, y, size, teeth, spokes, tones, speed)
  return { x = x, y = y, size = size, teeth = teeth, spokes = spokes, tones = tones, speed = speed, phase = 0 }
end

-- One that `other` turns, in the direction `way` from it (parts of a turn).
function Gears.with(other, way, teeth, spokes, tones)
  local angle, share = way * TAU, other.teeth / teeth
  local far = (Gears.half(other.teeth) + Gears.half(teeth)) / other.size
  -- A tooth of one must be where the other has none.
  local phase = angle * (1 + share) + math.pi + math.pi / teeth - other.phase * share
  return { x = other.x + math.cos(angle) * far, y = other.y + math.sin(angle) * far, size = other.size,
    teeth = teeth, spokes = spokes, tones = tones, speed = -other.speed * share, phase = phase }
end

local THICK = 6 -- slices of its side

-- `light`: how much, by red, green and blue.  Its shadow falls below it.
function Gears.draw(view, gear, time, light)
  local g = love.graphics
  local kind = kindOf(gear.teeth, gear.spokes, gear.tones)
  local turn = (gear.phase + gear.speed * time) % kind.turn / kind.turn
  local one = kind[math.floor(turn * kind.count) % kind.count + 1]
  local half = (one.top:getWidth() - 1) / 2
  local x, y = view:seen(gear.size, gear.x, gear.y)
  if x < -half or y < -half or x > view.w + half or y > view.h + half then return end
  g.setColor(0.05, 0.05, 0.14, 0.4)
  g.draw(one.side, x - half + 7, y - half + 10)
  g.setColor(light[1] * 0.5, light[2] * 0.5, light[3] * 0.62, 1)
  for i = THICK, 1, -1 do
    local left, top = view:seen(gear.size - i * 0.009, gear.x, gear.y)
    g.draw(one.side, DeepView.round(left - half), DeepView.round(top - half + i * 0.6))
  end
  g.setColor(light[1], light[2], light[3], 1)
  g.draw(one.top, x - half, y - half)
end

return Gears
