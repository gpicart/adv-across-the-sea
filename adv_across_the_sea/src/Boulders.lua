-- A boulder that goes down a hole is seen again on the floor below.  The hole,
-- a door of its place (src/Doorways.lua), says as which one: `falls` is the
-- flag that this one is hidden with, and any boulder will do.
local Boulders = {}

local function key(map, x, y) return map .. ":" .. x .. "," .. y end

-- The flag of each hole of the region, by its cell.
function Boulders.holes(region)
  local out = {}
  for _, place in ipairs(region.places) do
    for _, door in ipairs(place.doors or {}) do
      if door.falls then out[key(place.id, door[1], door[2])] = door.falls end
    end
  end
  return out
end

-- The engine clears the flag that a boulder has as its `trainerType` when it
-- falls.  `flags`: the region's by name; `here()` is the map.
function Boulders.install(region, field, flags, here)
  local moved, holes = field.onBoulderMoved, Boulders.holes(region)
  function field.onBoulderMoved(game, boulder, x, y)
    local map = here()
    local falls = boulder and map and holes[key(map, x or boulder.cellX, y or boulder.cellY)]
    if falls then boulder.trainerType = assert(flags[falls], falls) end
    return moved(game, boulder, x, y)
  end
end

return Boulders
