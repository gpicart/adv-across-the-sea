-- What is behind each region where it is chosen (src/RegionStrips.lua), drawn a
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
  ready[name] = Pixels.image(TrioScenery.WIDTH, TrioScenery.HEIGHT, DRAWN[name])
  return ready[name]
end

return TrioScenery
