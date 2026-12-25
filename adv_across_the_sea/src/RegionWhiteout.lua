-- Losing: the player wakes up where they last rested, in either region, and
-- the League of each one has to be won again from its first room.
--
-- Whoever rested in the region wakes up as in its own game: in front of the
-- nurse, or of Mom, who says something and heals.  The engine has both ways
-- and picks one by the kind of heal places the game has; here it is told.
local RegionKeys = require((...):gsub("[^.]+$", "") .. "RegionKeys")

local RegionWhiteout = {}

local HOME = 1 -- the heal place that is the player's own house
local HOST_SCRIPT = "EventScript_WhiteOut"
local WAKING_SCRIPTS = { EventScript_AfterWhiteOutHeal = true, EventScript_AfterWhiteOutMomHeal = true }

-- The region's heal place where the session wakes up; nil on Emerald's.
function RegionWhiteout.place(heals, session)
  for _, place in pairs(heals) do
    if place.map == session.healMap and place.x == session.healX and place.y == session.healY then return place end
  end
end

-- `region.league` is what its game forgets.
function RegionWhiteout.resetLeague(region, numbers, flags, store)
  local ids, league = numbers.from, region.league
  for _, name in ipairs(league.flags) do store.flags[numbers:flag(ids.flags.byName[name])] = nil end
  for _, id in ipairs(league.trainers) do store.flags[flags.trainerFlagId(numbers:trainer(id))] = nil end
  store.vars[numbers:var(ids.vars.byName[league.var])] = 0
end

-- Runs `work` with the engine's heal places being the region's kind.
local function asRegion(numbers, healLocations, work, ...)
  local model, get = healLocations.model, healLocations.get
  function healLocations.model() end
  function healLocations.get(id) return get(id == HOME and numbers:heal(HOME) or id) end
  local ok, why = pcall(work, ...)
  healLocations.model, healLocations.get = model, get
  if not ok then error(why, 0) end
end

local function wrapWakingScripts(region, space)
  local own = space.startScript
  function space.startScript(key, ...)
    return own(WAKING_SCRIPTS[key] and RegionKeys.tag(region, key) or key, ...)
  end
end

-- `heals` are the region's heal places by their moved number
-- (RegionWarps.heals).
function RegionWhiteout.install(region, numbers, heals, engine)
  local field, space = engine.Field, engine.Space
  local own = field.respawnAtHeal
  function field.resetEliteFour() RegionWhiteout.resetLeague(region, numbers, engine.Flags, space.store) end
  function field.respawnAtHeal(opts)
    if opts and opts.fieldMove then return own(opts) end
    local session = field._session
    local place = session and RegionWhiteout.place(heals, session)
    if not place then
      field.resetEliteFour()
      return own(opts)
    end
    if space.vm and space.vm:isRunning() then space.vm:halt(true) end
    space.runImmediately(HOST_SCRIPT)
    -- The save does not keep who heals.
    session.healHealerLocalId = place.healerLocalId
    asRegion(numbers, engine.HealLocations, own, opts)
  end
  wrapWakingScripts(region, space)
end

return RegionWhiteout
