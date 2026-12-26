-- What the ground does on a region's maps and Emerald does otherwise: the
-- arrows that spin the player, the thin ice, the tiles that a script changes,
-- what is moved out of the way, and furniture that says something.
local RegionKeys = require((...):gsub("[^.]+$", "") .. "RegionKeys")

local RegionFloor = {}

-- pokefirered/include/constants/metatile_behaviors.h
local SPIN_FIRST, SPIN_LAST = 0x54, 0x57

-- `forced.TABLE` is FireRed's list of tiles that move the player.
function RegionFloor.wrapSpinning(forced, here)
  local list, isForced = forced.activeTable, forced.isForcedMovementTile
  function forced.activeTable()
    if here() then return forced.TABLE end
    return list()
  end
  function forced.isForcedMovementTile(tile)
    if here() and tile and tile >= SPIN_FIRST and tile <= SPIN_LAST then return true end
    return isForced(tile)
  end
end

-- `ctx.STEP_CALLBACKS`: what FireRed does at each step, by number.
function RegionFloor.wrapSteps(ctx, here)
  local names = ctx.stepCallbackNames
  function ctx.stepCallbackNames(...)
    if here() then return ctx.STEP_CALLBACKS end
    return names(...)
  end
end

-- What walking on a tile does, asked when a script changes one: the stairs that
-- open under Celadon's Game Corner, and those of a house, are only stairs by
-- FireRed's table.
function RegionFloor.wrapCells(collision, here)
  local impl = collision.impl
  function collision.impl(family) return impl(family or here() and "frlg" or nil) end
end

-- The trees, rocks and boulders of Cut, Rock Smash and Strength, which the
-- engine tells by their pictures: `objects` are the region's, by name.
function RegionFloor.wrapObstacles(region, objects, fieldMoves, here)
  local host = fieldMoves.GFX_IDS
  fieldMoves.GFX_IDS = setmetatable({}, { __index = function(_, what)
    local own = objects.byName["OBJ_EVENT_GFX_" .. what]
    return here() and own and own + region.sprites or host[what]
  end })
end

-- Emerald's import lists its own furniture; without the list the engine
-- answers with FireRed's.
function RegionFloor.wrapFurniture(region, interactions, scripts, here)
  local own = interactions.scriptFor
  function interactions.scriptFor(...)
    if not here() then return own(...) end
    local list = interactions.interactions
    interactions.interactions = nil
    local ok, name = pcall(own, ...)
    interactions.interactions = list
    if not ok then error(name, 0) end
    local key = name and RegionKeys.tag(region, name)
    return key and scripts[key] and key or nil
  end
end

return RegionFloor
