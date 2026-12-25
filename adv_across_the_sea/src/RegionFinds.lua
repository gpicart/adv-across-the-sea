-- What lies hidden on the region's floors and Emerald has no script for:
-- the Game Corner's coins, what is dug up from under the player's feet, and
-- the items that come back after a walk.
local folder = (...):gsub("[^.]+$", "")
local RegionKeys = require(folder .. "RegionKeys")
local RegionStory = require(folder .. "RegionStory")

local RegionFinds = {}

-- Runs `work` with the engine taking FireRed's way the first time it asks,
-- and with the region's flags and names of pockets.
local function asRegion(region, engine, work, ...)
  local profile, adapters = engine.Profile, engine.Adapters
  local family, stdString = profile.family, adapters.stdString
  function profile.family()
    profile.family = family
    return "frlg"
  end
  function adapters.stdString(id) return engine.RomText.plain(RegionKeys.tag(region, "stdstring:" .. id)) end
  local ok, result = pcall(RegionStory.within, work, ...)
  profile.family, adapters.stdString = family, stdString
  if not ok then error(result, 0) end
  return result
end

local function wrapFloor(region, engine, here)
  local field = engine.Field
  local pickUp, digUp = field.pickUpHiddenItem, field.digUpUnderfootItem
  function field.pickUpHiddenItem(game, hidden)
    local coins = hidden and (tonumber(hidden.item) or 0) == 0
    if coins and here() then return asRegion(region, engine, pickUp, game, hidden) end
    return pickUp(game, hidden)
  end
  function field.digUpUnderfootItem(game, hidden)
    if hidden and here() then return asRegion(region, engine, digUp, game, hidden) end
    return digUp(game, hidden)
  end
end

-- The engine passes the session where a script would be; without one, the
-- numbers are the region's (src/RegionStory.lua).
local function wrapRenewable(renewable)
  for _, name in ipairs({ "onStep", "tryRegenerate" }) do
    local own = renewable[name]
    renewable[name] = function(_, ...) return RegionStory.within(own, nil, ...) end
  end
end

function RegionFinds.install(region, engine, here)
  wrapFloor(region, engine, here)
  wrapRenewable(engine.Renewable)
end

return RegionFinds
