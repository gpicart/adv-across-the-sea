-- The hearts on the wall of Goldenrod's GYM.
local Picture = require((...):gsub("[^.]+$", "") .. "Picture")

local HeartPicture = {}

local INK = { 107, 66, 107 }
local CREAM = { { 255, 255, 247 }, { 222, 198, 181 } }
local HEART = { { 255, 140, 165 }, { 231, 74, 115 } }

-- A heart twice as wide as it is high, by halves: how far its side is from
-- the middle, from 0 to 1 at a line from 0 to 1.
local function side(line)
  if line < 0.3 then return 0.55 + 0.45 * math.sqrt(1 - ((0.3 - line) / 0.3) ^ 2) end
  return 1 - ((line - 0.3) / 0.7) ^ 1.35
end

local function heart(c, tone, x, y, half, high)
  for line = 0, high - 1 do
    local at = line / (high - 1)
    local reach = math.floor(half * side(at) + 0.5)
    local dip = at < 0.18 and math.floor(half * 0.45 * (1 - at / 0.18) + 0.5) or 0
    for column = dip, reach do
      c:dot(tone, x + column, y + line)
      c:dot(tone, x - 1 - column, y + line)
    end
  end
end

-- In its frame.
function HeartPicture.draw()
  return Picture.draw(16, 32, function(c)
    c:box(INK, 0, 8, 16, 16)
    c:box(CREAM[2], 1, 9, 14, 14)
    c:box(CREAM[1], 2, 10, 12, 12)
    heart(c, HEART[2], 8, 12, 5, 9)
    c:box(HEART[1], 5, 13, 2, 2)
  end)
end

return HeartPicture
