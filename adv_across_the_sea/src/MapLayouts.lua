-- The regions' maps for whoever asks the engine for one with a row of its
-- own: a mod that draws the map copies the rows of the game's maps and asks
-- for the blocks of each copy.  The engine reads them from a new cache then,
-- which knows nothing of the regions, and Johto's are in no file at all.
local MapLayouts = {}

-- Other cells for a map of a game's.  `_workerSource`, the file it was read
-- from, goes: a 3D mod would read the map there again.  With `isKnown`, what
-- it had stays in `gameCells`, for who knows the map by them
-- (src/SuperVoxel.lua): only for cells made of the game's own blocks.
function MapLayouts.change(layout, cells, isKnown)
  layout.gameCells = isKnown and layout.cells or nil
  layout.cells, layout._workerSource = cells, nil
end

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
