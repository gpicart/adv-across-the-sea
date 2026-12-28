-- A round light in steps, as that of a fire (src/KurtsGlow.lua).
local RoundGlow = {}

local halos = {}

-- So many pixels to its border.
local function halo(half)
  if halos[half] then return halos[half] end
  local data = love.image.newImageData(half * 2, half * 2)
  data:mapPixel(function(x, y)
    local far = math.sqrt((x - half + 0.5) ^ 2 + (y - half + 0.5) ^ 2) / half
    return 1, 1, 1, far > 1 and 0 or math.ceil((1 - far) * 5) / 5
  end)
  halos[half] = love.graphics.newImage(data)
  halos[half]:setFilter("nearest", "nearest")
  return halos[half]
end

function RoundGlow.draw(half, x, y, tone, much)
  local g = love.graphics
  g.setBlendMode("add")
  g.setColor(tone[1], tone[2], tone[3], much)
  g.draw(halo(half), x - half, y - half)
  g.setBlendMode("alpha")
end

return RoundGlow
