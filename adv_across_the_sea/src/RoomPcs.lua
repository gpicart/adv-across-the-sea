-- A PC in a room we draw (src/RoomBlocks.lua).  Kanto's lights its screen by
-- changing its block for one of Kanto's own tiles, which is another picture
-- among the blocks of a room of ours: there it stays as it is.
local RoomPcs = {}

-- `engine`: PcAnim, Field and Map; then the places of each region of ours, as
-- those of src/Johto.lua: the engine takes one setter for all.
function RoomPcs.install(engine, ...)
  local isDrawn = {}
  for _, places in ipairs({ ... }) do
    for _, place in ipairs(places) do isDrawn[place.id] = place.room ~= nil end
  end
  engine.PcAnim.setter(function(x, y, block, keep)
    if not isDrawn[engine.Map.current] then engine.Field.setMetatile(x, y, block, keep) end
  end)
end

return RoomPcs
