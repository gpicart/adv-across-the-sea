-- A third door for a gate of FireRed's that has none to the west: a column
-- more on its left, with the mat of the gate east of Celadon City, which has
-- the same tiles.  A place asks for it with `west`, the row of the door
-- (src/OwnMaps.lua); all that is in the gate is then a cell more to the right.
local WestDoor = { FROM = "FR_ROUTE_7_EAST_ENTRANCE" }

local MAT_ROW, WIDE = 5, 2 -- of the door there, and its columns
local DARK = 1 -- the cell of its corner, where there is nothing

local function cellOf(layout, x, y) return layout.cells[y * layout.width + x + 1] end

-- The cell of the mat that goes there, if one does.
local function matAt(lender, row, x, y)
  if x < WIDE and math.abs(y - row) <= 1 then return cellOf(lender, x, y - row + MAT_ROW) end
end

function WestDoor.cells(layout, lender, row)
  local out = {}
  for y = 0, layout.height - 1 do
    for x = 0, layout.width do
      out[#out + 1] = matAt(lender, row, x, y) or x == 0 and lender.cells[DARK] or cellOf(layout, x - 1, y)
    end
  end
  return out
end

-- `host` and `lender` are maps of the engine's, `new` its LayoutNative.fromDecoded.
function WestDoor.layout(host, lender, row, mapId, new)
  local own = host.midLayout
  return new({ width = own.width + 1, height = own.height, borderWidth = own.borderWidth,
    borderHeight = own.borderHeight, borderMids = own.borderMids,
    cells = WestDoor.cells(own, lender.midLayout, row) }, mapId, own.pair)
end

return WestDoor
