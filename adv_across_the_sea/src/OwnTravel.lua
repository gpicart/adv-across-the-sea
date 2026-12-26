-- Where the player has been in a region that is read from no game.  It is
-- kept in the mod's own values of the save, by the names of the places.
local OwnTravel = {}
OwnTravel.__index = OwnTravel

-- `save`: with get and set; `isSet(name)`: a flag of the region's story.
function OwnTravel.new(places, save, isSet)
  return setmetatable({ places = places, save = save, isSet = isSet, key = places.region.id .. "Visited" }, OwnTravel)
end

function OwnTravel:entered(mapId)
  local place = self.places:of(mapId)
  local been = self.save:get(self.key) or {}
  if not place or been[place.name] then return end
  local now = { [place.name] = true }
  for name in pairs(been) do now[name] = true end
  self.save:set(self.key, now)
end

-- `number`: the place's.  Saves of before this was kept know the towns whose
-- story is done.
function OwnTravel:seen(number)
  local place = self.places.byNumber[number]
  if not place then return false end
  return (self.save:get(self.key) or {})[place.name] == true or place.known ~= nil and self.isSet(place.known)
end

return OwnTravel
