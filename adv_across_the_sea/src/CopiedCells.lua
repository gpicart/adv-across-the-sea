-- An inside that is one of another region's, with some of its cells seen again
-- elsewhere in it: a second mat on a counter, for a second clerk.  A place
-- asks for it with `copies`, rows of { x, y, to x, to y } (src/OwnMaps.lua).
local CopiedCells = {}

function CopiedCells.cells(layout, copies)
  local out = {}
  for i, cell in ipairs(layout.cells) do out[i] = cell end
  for _, row in ipairs(copies) do
    out[row[4] * layout.width + row[3] + 1] = layout.cells[row[2] * layout.width + row[1] + 1]
  end
  return out
end

-- `layout` is one of the engine's and stays as it was; `new` is its
-- LayoutNative.fromDecoded.
function CopiedCells.layout(layout, copies, mapId, new)
  return new({ width = layout.width, height = layout.height, borderWidth = layout.borderWidth,
    borderHeight = layout.borderHeight, borderMids = layout.borderMids,
    cells = CopiedCells.cells(layout, copies) }, mapId, layout.pair)
end

return CopiedCells
