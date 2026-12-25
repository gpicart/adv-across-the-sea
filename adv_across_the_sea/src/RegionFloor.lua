-- What the ground does on a region's maps and Emerald does otherwise: the
-- arrows that spin the player, the thin ice, and furniture that says
-- something.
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
