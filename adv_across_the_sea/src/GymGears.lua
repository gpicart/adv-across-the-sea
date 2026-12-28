-- The gears of Olivine City's GYM (src/FoundryFloor.lua): wheels with teeth
-- and four openings, with the light from the upper left.
local GymGears = {}

local DARK = { 41, 41, 66 }

-- Light, middle, shade and outline.
local METALS = {
  steel = { { 206, 214, 231 }, { 165, 173, 198 }, { 123, 132, 165 }, DARK },
  brass = { { 247, 206, 107 }, { 214, 165, 74 }, { 165, 115, 57 }, { 74, 49, 49 } },
  copper = { { 239, 156, 115 }, { 206, 115, 82 }, { 148, 74, 66 }, { 74, 41, 49 } },
  green = { { 156, 222, 206 }, { 99, 173, 165 }, { 66, 123, 132 }, { 33, 57, 74 } },
}
local TOOTH = 6 -- how far it stands out

-- Which tone a gear of `half` pixels to its rim has at a point from its
-- middle, or nil.
local function toneAt(dx, dy, half, teeth)
  local far, turn = math.sqrt(dx * dx + dy * dy), math.atan2(dy, dx) / (2 * math.pi)
  local tooth = turn * teeth % 1
  local edge = half + (tooth > 0.25 and tooth < 0.75 and TOOTH or 0)
  if far > edge then return nil end
  if far > half * 0.34 and far < half * 0.7 and math.abs(turn * 4 % 1 - 0.5) < 0.33 then
    return (far > half * 0.7 - 1.5 or far < half * 0.34 + 1.5) and 4 or nil
  end
  if far > edge - 1.3 or far < half * 0.1 then return 4 end
  local isGroove = far > half * 0.78 and far < half * 0.78 + 1.2 or far > half * 0.26 and far < half * 0.26 + 1.2
  if isGroove or dx + dy > half * 0.8 then return 3 end
  return dx + dy < -half * 0.55 and 1 or 2
end

function GymGears.draw(c, x, y, half, teeth, metal)
  local tones, reach = METALS[metal], half + TOOTH + 2
  for line = y - reach, y + reach do
    for column = x - reach, x + reach do
      c:dot(tones[toneAt(column + 0.5 - x, line + 0.5 - y, half, teeth)], column, line)
    end
  end
end

return GymGears
