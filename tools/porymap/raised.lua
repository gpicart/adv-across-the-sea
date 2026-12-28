-- What tools/porymap/dump.lua lowers the marks of some things for.
--
-- Porymap draws what stands lower on a map over the rest, so a thing that lies
-- on the ground (`flat` in src/MapThings.lua), as a pool, would hide what
-- stands in it, as its fountain.  That one gets rows with nothing in them
-- below its picture, and its mark goes under the pool's.
local CELL = 16

-- Whether the flat thing is drawn where the middle of the other's lowest row
-- is.
local function isUnder(flat, picture, row, thing, other)
  local x = (other[2] - row[2]) * CELL + thing.cells[1] * CELL / 2
  local y = picture.height - (row[3] - other[3]) * CELL - CELL / 2
  if x < 0 or x >= flat.cells[1] * CELL or y < 0 or y >= picture.height then return false end
  return picture.pixels[y * picture.width + x] ~= nil
end

-- { name = how many rows it needs } for the things of the places.
return function(places, MapThings, tiles)
  local out = {}
  for _, place in ipairs(places) do
    for _, row in ipairs(place.grid and place.things or {}) do
      local flat = MapThings[row[1]]
      local picture = flat.flat and flat.draw(tiles)
      for _, other in ipairs(picture and place.things or {}) do
        local thing, rows = MapThings[other[1]], row[3] - other[3] + 1
        if not thing.flat and rows > (out[other[1]] or 0) and isUnder(flat, picture, row, thing, other) then
          out[other[1]] = rows
        end
      end
    end
  end
  return out
end
