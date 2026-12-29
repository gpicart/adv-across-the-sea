-- A place of ours made of the blocks of one of Emerald's own maps, by their
-- numbers: its file, src/Painted<Place>.lua, has what src/PaintedGrid.lua says,
-- but its kinds are { block, what is done on it, how high it is }, and `border`
-- is the four blocks around it.  What moves there, as the water, moves here.
local HostLayout = {}

local DIGITS = "%x%x" -- a cell

function HostLayout.cells(painted)
  local out = {}
  for digits in painted.cells:gmatch(DIGITS) do
    local kind = assert(painted.kinds[tonumber(digits, 16)], "no kind " .. digits)
    out[#out + 1] = { mid = kind[1], coll = kind[2], elev = kind[3] }
  end
  assert(#out == painted.width * painted.height, "it is not as wide and as high as it says")
  return out
end

-- `pair`: the tileset of the map whose blocks they are; `new`: the engine's
-- LayoutNative.fromDecoded.
function HostLayout.of(painted, mapId, pair, new)
  return new({ width = painted.width, height = painted.height, borderWidth = 2, borderHeight = 2,
    borderMids = painted.border, cells = HostLayout.cells(painted) }, mapId, pair)
end

return HostLayout
