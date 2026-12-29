-- A PC in a room we draw (src/RoomBlocks.lua).  Kanto's lights its screen by
-- changing its block for one of Kanto's own tiles, which is another picture
-- among the blocks of a room of ours: there it stays as it is.
local RoomPcs = {}

-- `engine`: PcAnim, Field and Map.  `places`: those of src/Homes.lua.
function RoomPcs.install(engine, places)
  local isDrawn = {}
  for _, place in ipairs(places) do isDrawn[place.id] = place.room ~= nil end
  engine.PcAnim.setter(function(x, y, block, keep)
    if not isDrawn[engine.Map.current] then engine.Field.setMetatile(x, y, block, keep) end
  end)
end

return RoomPcs
