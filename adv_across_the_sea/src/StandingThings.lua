-- The cells that a map's things stand on, whether its ground is written with
-- letters (src/MapGrid.lua) or painted in Porymap (src/PaintedGrid.lua).
local Doorways = require((...):gsub("[^.]+$", "") .. "Doorways")

local StandingThings = {}

-- Whether a cell has the thing on it, or the part of its roof that nobody goes
-- under: `up` rows from its foot, in one of its columns from 1.
local function isShut(thing, column, up)
  if up < thing.cells[2] then return true end
  local line = thing.blocks[#thing.blocks - up]
  return line ~= nil and line[column] ~= false
end

-- Puts in `out` those of one of them; `row` is { name, x, y of its foot }.
local function stand(out, width, row, thing)
  -- What lies on the ground takes none of it.
  for up = 0, thing.flat and -1 or thing.cells[2] - 1 + (thing.behind or 0) do
    for column = 1, thing.cells[1] do
      if isShut(thing, column, up) then out[(row[3] - up) * width + row[2] + column - 1] = true end
    end
  end
  for _, step in ipairs(thing.steps or {}) do
    out[(row[3] - step[2]) * width + row[2] + step[1]] = step[3]
  end
end

-- True where nobody walks, or what the cell does where their `steps` or a door
-- are.  Of some, nobody goes `behind` either: so many rows under what is seen
-- of the roof.  `width` is the map's, and `things` is src/MapThings.lua.
function StandingThings.solids(place, width, things)
  local out = {}
  for _, row in ipairs(place.things or {}) do stand(out, width, row, assert(things[row[1]], row[1])) end
  Doorways.put(place, width, out)
  return out
end

return StandingThings
