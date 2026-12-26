-- Which of the maps with something for TODAY the player has been to: only
-- those are on its list, so that it tells nobody of a place before its time.
-- Kept in the mod's part of the save.
local TodayPlaces = {}
TodayPlaces.__index = TodayPlaces

local KEY = "today_places"

-- `save`: the mod's own values, with get and set.
function TodayPlaces.new(save)
  return setmetatable({ save = save, watched = {} }, TodayPlaces)
end

-- Gives known() for a map, which is written down from now on.
function TodayPlaces:watch(mapId)
  self.watched[mapId] = true
  return function() return self:been(mapId) end
end

function TodayPlaces:been(mapId) return (self.save:get(KEY) or {})[mapId] == true end

function TodayPlaces:entered(mapId)
  if not self.watched[mapId] or self:been(mapId) then return end
  local places = { [mapId] = true }
  for id in pairs(self.save:get(KEY) or {}) do places[id] = true end
  self.save:set(KEY, places)
end

return TodayPlaces
