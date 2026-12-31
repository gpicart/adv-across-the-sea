-- Whose is a number that was moved (src/Regions.lua, src/Johto.lua): each
-- region has a stretch of its own, from what is added to its numbers on.
local RegionRanges = {}

-- How many of each kind fit in a region.  Past Johto's trainers come the
-- mapmaker's battles, of no region (src/Mapmaker.lua).
local LONG = { sprites = 10000, trainers = 3000 }

function RegionRanges.owns(region, kind, id)
  id = tonumber(id)
  return id ~= nil and id >= region[kind] and id < region[kind] + LONG[kind]
end

return RegionRanges
