-- The regions' maps for whoever asks the engine for one with a row of its
-- own: a mod that draws the map copies the rows of the game's maps and asks
-- for the blocks of each copy.  The engine reads them from a new cache then,
-- which knows nothing of the regions, and Johto's are in no file at all.
local MapLayouts = {}

-- `lay` answers for the maps whose blocks are worked out here: the row of the
-- game that has them, or nil.
local function lend(engine, lay)
  local ensure = engine.Map.ensureMidLayout
  function engine.Map.ensureMidLayout(game, mapId, def)
    local layout = ensure(game, mapId, def)
    local row = not layout and def and lay(mapId)
    if not row then return layout end
    def.midLayout = row.midLayout
    return def.midLayout
  end
end

-- `engine`: Dataset and Map.
function MapLayouts.install(engine, lay)
  local attach = engine.Dataset.attachMidLayouts
  function engine.Dataset.attachMidLayouts(maps, cache)
    return attach(maps, cache or engine.Dataset.cache())
  end
  lend(engine, lay)
end

return MapLayouts
