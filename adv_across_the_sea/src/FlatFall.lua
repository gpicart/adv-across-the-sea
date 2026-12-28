-- The falls of the GYMs that have holes, those of Violet City and Ecruteak
-- City: the holes are black, and who steps in one turns around, smaller and
-- darker, until there is nothing to see (src/DeepMaps.lua).
local folder = (...):gsub("[^.]+$", "")
local GhostFloor = require(folder .. "GhostFloor")
local SkyGym = require(folder .. "SkyGym")

local GONE = 90 -- how deep nothing is seen, in pixels

local function shade(size) return size, size, size, 1 end

local function black(view)
  love.graphics.setColor(0, 0, 0, 1)
  love.graphics.rectangle("fill", 0, 0, view.w, view.h)
end

local function faller(view)
  local depth = view.fall:depth()
  if depth and depth < GONE then view.fall:draw(view, 1 - depth / GONE, shade) end
end

local function room(map, floor) return { MAP = map, FLOOR = floor, draw = black, over = faller } end

return { VIOLET = room("JO_VIOLET_GYM", SkyGym.FLOOR), ECRUTEAK = room("JO_ECRUTEAK_GYM", GhostFloor.FLOOR) }
