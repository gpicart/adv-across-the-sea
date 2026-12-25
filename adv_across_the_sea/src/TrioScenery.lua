-- What is behind each region's three POKéMON (src/TrioPicture.lua), drawn a
-- pixel at a time with src/Pixels.lua, once: src/SceneryKanto.lua in the
-- morning, src/SceneryJohto.lua at dusk, src/SceneryHoenn.lua by the sea.
local folder = (...):gsub("[^.]+$", "")
local Pixels = require(folder .. "Pixels")

local TrioScenery = { WIDTH = 240, HEIGHT = 120 }
local DRAWN = {
  KANTO = require(folder .. "SceneryKanto"), JOHTO = require(folder .. "SceneryJohto"),
  HOENN = require(folder .. "SceneryHoenn"),
}
local ready = {}

-- The picture of a region.
function TrioScenery.of(name)
  if ready[name] then return ready[name] end
  local data = love.image.newImageData(TrioScenery.WIDTH, TrioScenery.HEIGHT)
  DRAWN[name](Pixels.new(TrioScenery.WIDTH, TrioScenery.HEIGHT, function(x, y, rgb)
    data:setPixel(x, y, rgb[1] / 255, rgb[2] / 255, rgb[3] / 255, 1)
  end))
  ready[name] = love.graphics.newImage(data)
  ready[name]:setFilter("nearest", "nearest")
  return ready[name]
end

return TrioScenery
