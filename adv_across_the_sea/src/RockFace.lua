-- Rough rock, for the walls and the banks of Cianwood City's GYM: stones of
-- several sizes one against the other, with the light from the upper left.
local folder = (...):gsub("[^.]+$", "")
local Pixels = require(folder .. "Pixels")

local RockFace = {}

RockFace.TONES = { { 214, 198, 173 }, { 173, 156, 140 }, { 132, 115, 115 }, { 99, 82, 90 }, { 66, 57, 74 },
  { 41, 33, 49 } }
RockFace.MOSS = { { 156, 198, 90 }, { 99, 156, 74 }, { 57, 107, 66 } }

-- The stone a point is on: where the point is from its middle, and how near
-- the next stone is.  `wide` and `high`: of most of them.
local function stoneAt(x, y, wide, high)
  local column, row = math.floor(x / wide), math.floor(y / high)
  local first, second, best = math.huge, math.huge, nil
  for r = row - 1, row + 1 do
    for c = column - 1, column + 1 do
      local dx = x - (c + 0.15 + Pixels.chance(c, r, 61) * 0.7) * wide
      local dy = y - (r + 0.15 + Pixels.chance(r, c, 62) * 0.7) * high
      local far = math.sqrt((dx / wide) ^ 2 + (dy / high) ^ 2)
      if far < first then
        first, second, best = far, first, { dx / wide, dy / high, Pixels.chance(c, r, 63) }
      elseif far < second then
        second = far
      end
    end
  end
  return best, second - first
end

-- The number of a point's tone, 1 the lightest.  `dark`: how many more.
function RockFace.tone(x, y, wide, high, dark)
  local stone, gap = stoneAt(x, y, wide, high)
  if gap < 0.07 then return 6 end
  local light = -stone[1] * 0.9 - stone[2] * 1.3 + (stone[3] - 0.5) * 0.5
  local grain = (Pixels.chance(math.floor(x / 2), y, 64) - 0.5) * 0.35
  return math.max(1, math.min(6, math.floor(3.2 - (light + grain) * 2.6 + (dark or 0))))
end

-- A color for a point, with moss here and there.
function RockFace.color(x, y, wide, high, dark)
  local tone = RockFace.tone(x, y, wide, high, dark)
  local isMoss = Pixels.rough(x + y * 0.3, 65, 26) + Pixels.rough(y - x * 0.4, 66, 19) > 0.55
  if isMoss and tone < 5 then return RockFace.MOSS[math.max(1, math.min(3, tone - 1))] end
  return RockFace.TONES[tone]
end

-- A stone that comes out of the water: its middle, and half its width.
function RockFace.boulder(c, x, y, half)
  local tones = { RockFace.TONES[5], RockFace.TONES[4], RockFace.TONES[3], RockFace.TONES[2], RockFace.TONES[1] }
  c:balls(tones, { { x, y, half }, { x - half * 0.5, y + half * 0.25, half * 0.7 },
    { x + half * 0.55, y + half * 0.2, half * 0.65 } }, { edge = RockFace.TONES[6], floor = y + half * 0.6,
    leaves = 0.25, soft = 0.7 })
  for i = -math.floor(half * 0.6), math.floor(half * 0.3) do
    if Pixels.chance(i, x, 67) < 0.7 then
      c:dot(RockFace.MOSS[Pixels.chance(i, y, 68) < 0.5 and 1 or 2], x + i, y - half * 0.75 + math.abs(i) * 0.25)
    end
  end
end

return RockFace
