-- The gears of Olivine City's GYM (src/FoundryFloor.lua): wheels with teeth
-- and four openings, with the light from the upper left.  They fit in one
-- another, so that they can turn (src/FoundryWorks.lua).
--
-- A gear: x, y, half (its width without the teeth, by two), teeth, metal, way
-- (1 or -1, where it turns) and turn (how many teeth it is turned by).
local GymGears = {}

local TAU = 2 * math.pi
local DARK = { 41, 41, 66 }

-- Light, middle, shade and outline.
local METALS = {
  steel = { { 206, 214, 231 }, { 165, 173, 198 }, { 123, 132, 165 }, DARK },
  brass = { { 247, 206, 107 }, { 214, 165, 74 }, { 165, 115, 57 }, { 74, 49, 49 } },
  copper = { { 239, 156, 115 }, { 206, 115, 82 }, { 148, 74, 66 }, { 74, 41, 49 } },
  green = { { 156, 222, 206 }, { 99, 173, 165 }, { 66, 123, 132 }, { 33, 57, 74 } },
}
local TOOTH = 6 -- how far it stands out
local OPENINGS = 4

function GymGears.first(x, y, half, teeth, metal)
  return { x = x, y = y, half = half, teeth = teeth, metal = metal, way = 1, turn = 0 }
end

-- One that `other` turns: a tooth of each goes where the other has none.  They
-- are as far as `GymGears.apart` says.
function GymGears.with(other, x, y, half, teeth, metal)
  local angle = math.atan2(y - other.y, x - other.x) / TAU
  local turn = (angle + 0.5) * teeth + angle * other.teeth - other.turn - 0.5
  return { x = x, y = y, half = half, teeth = teeth, metal = metal, way = -other.way, turn = turn }
end

function GymGears.apart(one, other) return one.half + other.half + TOOTH + 1 end

-- How many teeth it turns by until it looks the same.
function GymGears.period(gear)
  local teeth = 1
  while teeth * OPENINGS % gear.teeth ~= 0 do teeth = teeth + 1 end
  return teeth
end

function GymGears.reach(gear) return gear.half + TOOTH + 2 end

-- Which tone a gear turned by `turned` teeth has at a point from its middle,
-- or nil.
local function toneAt(gear, turned, dx, dy)
  local half, teeth = gear.half, gear.teeth
  local far, turn = math.sqrt(dx * dx + dy * dy), math.atan2(dy, dx) / TAU - turned / teeth
  local tooth = turn * teeth % 1
  local edge = half + (tooth > 0.25 and tooth < 0.75 and TOOTH or 0)
  if far > edge then return nil end
  if far > half * 0.34 and far < half * 0.7 and math.abs(turn * OPENINGS % 1 - 0.5) < 0.33 then
    return (far > half * 0.7 - 1.5 or far < half * 0.34 + 1.5) and 4 or nil
  end
  if far > edge - 1.3 or far < half * 0.1 then return 4 end
  local isGroove = far > half * 0.78 and far < half * 0.78 + 1.2 or far > half * 0.26 and far < half * 0.26 + 1.2
  if isGroove or dx + dy > half * 0.8 then return 3 end
  return dx + dy < -half * 0.55 and 1 or 2
end

-- `more`: teeth it has turned by since.
function GymGears.draw(c, gear, more)
  local tones, reach = METALS[gear.metal], GymGears.reach(gear)
  local turned = gear.turn + (more or 0) * gear.way
  for line = -reach, reach do
    for column = -reach, reach do
      c:dot(tones[toneAt(gear, turned, column + 0.5, line + 0.5)], gear.x + column, gear.y + line)
    end
  end
end

return GymGears
