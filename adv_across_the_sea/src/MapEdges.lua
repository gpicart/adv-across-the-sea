-- What is seen past the edges of a map of letters (src/MapGrid.lua): the maps
-- its connections lead to and, where there is none, its border.  The ground of
-- the last cells depends on it: a tree has its foot, and a shore its bank.
local MapEdges = {}
MapEdges.__index = MapEdges

local function rowsOf(text)
  local rows = {}
  for row in text:gmatch("%S+") do rows[#rows + 1] = row end
  return rows
end

-- Where the first cell of the map next to one of `width` by `height` is.
local PLACES = {
  north = function(offset, _, _, rows) return offset, -#rows end,
  south = function(offset, _, height) return offset, height end,
  west = function(offset, _, _, rows) return -#rows[1], offset end,
  east = function(offset, width) return width, offset end,
}

-- `places`: every place of the region, by its id.
function MapEdges.new(place, width, height, places)
  local self = setmetatable({ border = place.border, near = {} }, MapEdges)
  for _, row in ipairs(place.connections or {}) do
    local other = places[row.map]
    if other and other.grid then
      local rows = rowsOf(other.grid)
      local x, y = PLACES[row.dir](row.offset, width, height, rows)
      self.near[#self.near + 1] = { x = x, y = y, rows = rows }
    end
  end
  return self
end

function MapEdges:letter(x, y)
  for _, map in ipairs(self.near) do
    local row, column = map.rows[y - map.y + 1], x - map.x + 1
    if row and column >= 1 and column <= #row then return row:sub(column, column) end
  end
  return self.border
end

return MapEdges
