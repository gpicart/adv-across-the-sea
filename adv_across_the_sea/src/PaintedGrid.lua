-- A map whose ground was painted in Porymap, in place of src/MapGrid.lua's
-- letters (docs/dev/porymap.md).  tools/porymap/read.py writes its file,
-- src/Painted<Map>.lua:
--
--   width, height
--   kinds   { block of src/HostTiles.lua, what is done on it, how high it is,
--           behaviour }: each thing a cell can be, by number from 1
--   cells   a line for each row, two hexadecimal digits a cell: its kind
--   things  what stands on it, in place of those of the map's own file
--
-- It answers what a map of letters does, but for the letters themselves.
local folder = (...):gsub("[^.]+$", "")
local Doorways = require(folder .. "Doorways")
local WoodsAround = require(folder .. "WoodsAround")

local PaintedGrid = {}
PaintedGrid.__index = PaintedGrid

local WALK, SOLID, TALL, LAND, PLAIN = 0x00, 0x07, 0x18, 3, 0
local DIGITS = 2 -- a cell

local function read(place, painted)
  local out = {}
  for line in painted.cells:gmatch("%S+") do
    assert(#line == painted.width * DIGITS, place.id .. ": a row of its painting is not as wide as the map")
    for digits in line:gmatch("%x%x") do
      out[#out + 1] = assert(painted.kinds[tonumber(digits, 16)], place.id .. ": no kind " .. digits)
    end
  end
  assert(#out == painted.width * painted.height, place.id .. ": its painting is not as high as the map")
  return out
end

function PaintedGrid.new(place)
  local painted = place.painted
  return setmetatable({
    place = place, width = painted.width, height = painted.height, cells = read(place, painted),
  }, PaintedGrid)
end

-- What a cell was painted as; past the edges, the nearest one.
function PaintedGrid:kind(x, y)
  x = math.max(0, math.min(self.width - 1, x))
  y = math.max(0, math.min(self.height - 1, y))
  return self.cells[y * self.width + x + 1]
end

function PaintedGrid:isInside(x, y) return x >= 0 and y >= 0 and x < self.width and y < self.height end

function PaintedGrid:blockAt(x, y)
  local woods = not self:isInside(x, y) and WoodsAround.at(self, x, y)
  return woods or WoodsAround.joined(self, x, y, self:kind(x, y)[1])
end

function PaintedGrid:isOpen(x, y)
  local coll = self:kind(x, y)[2]
  return coll == WALK or coll == TALL
end

-- The cells a thing stands on, as src/MapGrid.lua gives them.
function PaintedGrid:solids(things)
  local out = {}
  for _, row in ipairs(self.place.things or {}) do self:stand(out, row, assert(things[row[1]], row[1])) end
  Doorways.put(self.place, self.width, out)
  return out
end

function PaintedGrid:stand(out, row, thing)
  for y = row[3] - thing.cells[2] + 1, row[3] do
    for x = row[2], row[2] + thing.cells[1] - 1 do out[y * self.width + x] = true end
  end
  for _, step in ipairs(thing.steps or {}) do
    out[(row[3] - step[2]) * self.width + row[2] + step[1]] = step[3]
  end
end

-- What a cell does: { coll, elev, behavior }.
function PaintedGrid:cell(x, y, solids)
  local taken = solids[y * self.width + x]
  if taken then
    local free = taken ~= true
    return { coll = free and WALK or SOLID, elev = LAND, behavior = free and taken or PLAIN }
  end
  local kind = self:kind(x, y)
  return { coll = kind[2], elev = kind[3], behavior = kind[4] }
end

return PaintedGrid
