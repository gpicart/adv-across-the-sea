-- Water, flowers and the rest of the tiles that move, on a region's maps.
-- The two families of games keep different clocks for them, and the engine
-- runs Emerald's while Emerald is played.
local RegionTiles = {}

-- `map` is the engine's map module: `current` and `_def` are the one being
-- walked.
function RegionTiles.install(tileAnimation, map, ownsMap)
  local step = tileAnimation.step
  local entered
  function tileAnimation.step()
    local id = map.current
    if not (id and ownsMap(id)) then
      entered = nil
      return step()
    end
    if entered ~= id and map._def then
      entered = id
      tileAnimation.enterMap(map._def.pair, false)
    end
    local clock = tileAnimation._rse
    tileAnimation._rse = nil
    local ok, why = pcall(step)
    tileAnimation._rse = clock
    if not ok then error(why, 0) end
  end
end

return RegionTiles
