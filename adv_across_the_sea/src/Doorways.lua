-- The ways from one map of ours to another.  A place's `doors` are
-- { x, y, way, to = <map>, at = <which of its doors, from 1> }; a door is
-- walked into, as an `opening` is, which has no leaf, and the others are left
-- by the side they are named after.  A `hole` is fallen into, by a boulder
-- too, and says what `falls` (src/Boulders.lua); `ice` and `landing` are where
-- who fell lands, and lead nowhere.  A `lift` opens where it was called from,
-- or where it was sent (src/StoreLift.lua), and `to` is only its first floor.  A `pad` spins who steps on it.
local Doorways = {}

local DYNAMIC = 0x7F -- MAP_DYNAMIC (include/constants/maps.h)

-- What the cell does (pokeemerald/include/constants/metatile_behaviors.h).
Doorways.WAYS = { door = 0x69, opening = 0x60, ladder = 0x61, right = 0x62, left = 0x63, up = 0x64, down = 0x65,
  stairsUp = 0x6C, stairsLeft = 0x6D, stairsRight = 0x6E, stairsDown = 0x6F,
  hole = 0x66, pad = 0x67, ice = 0x23, landing = 0x00 }

-- Writes them over what the cells do, by y * width + x.
function Doorways.put(place, width, cells)
  for _, door in ipairs(place.doors or {}) do
    cells[door[2] * width + door[1]] = assert(Doorways.WAYS[door[3]], door[3])
  end
end

-- As the engine keeps them.
function Doorways.warps(place)
  local out = {}
  for i, door in ipairs(place.doors or {}) do
    out[i] = { x = door[1], y = door[2], destMap = door.to, destWarp = door.at,
      mapGroup = door.lift and DYNAMIC, mapNum = door.lift and DYNAMIC }
  end
  return out
end

return Doorways
