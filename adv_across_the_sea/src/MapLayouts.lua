-- The regions' maps for whoever asks the engine for one with a row of its
-- own: a mod that draws the map copies the rows of the game's maps and asks
-- for the blocks of each copy.  The engine reads them from a new cache then,
-- which knows nothing of the regions, and Johto's are in no file at all.
local MapLayouts = {}

-- `rowOf(mapId)` is the game's own row of a map, for the blocks that are worked
-- out here and not read.
local function lend(engine, rowOf)
  local ensure = engine.Map.ensureMidLayout
  function engine.Map.ensureMidLayout(game, mapId, def)
    local layout = ensure(game, mapId, def)
    local row = not layout and def and rowOf(mapId)
    if not row or row == def then return layout end
    def.midLayout = row.midLayout
    return def.midLayout
  end
end

-- `engine`: Dataset and Map.
function MapLayouts.install(engine, rowOf)
  local attach = engine.Dataset.attachMidLayouts
  function engine.Dataset.attachMidLayouts(maps, cache)
    return attach(maps, cache or engine.Dataset.cache())
  end
  lend(engine, rowOf)
end

return MapLayouts
