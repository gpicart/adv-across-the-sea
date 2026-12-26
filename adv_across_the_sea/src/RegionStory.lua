-- A region's story: its flags and variables live among Emerald's with
-- numbers of their own (src/RegionNumbers.lua).  A script of the region, and
-- what it calls, names them as its own game does; they are moved here, when
-- they are read or written.
local folder = (...):gsub("[^.]+$", "")
local RegionKeys = require(folder .. "RegionKeys")
local RegionRanges = require(folder .. "RegionRanges")

local RegionStory = {}

-- How many pieces of the engine that speak for the region without saying so
-- are running.
local bare = 0

-- Runs `work` as part of the region's story.
function RegionStory.within(work, ...)
  bare = bare + 1
  local result = { pcall(work, ...) }
  bare = bare - 1
  if not result[1] then error(result[2], 0) end
  return unpack(result, 2, table.maxn(result))
end

local function speaks(region, ctx)
  if ctx then return RegionKeys.runs(region, ctx) end
  return bare > 0
end

-- `ids` turns a name of the region's game into its number; `shared` are the
-- moved ones that are Emerald's own.
local function wrap(region, flags, name, ids, move, shared)
  local own = flags[name]
  flags[name] = function(store, ctx, id, ...)
    if speaks(region, ctx) then id = move(tonumber(id) or ids[id]) or id end
    return own(store, ctx, shared[id] or id, ...)
  end
end

-- A trainer of the region has their flag among the region's.
function RegionStory.wrapTrainers(region, flags)
  local own = flags.trainerFlagId
  function flags.trainerFlagId(trainer)
    if not RegionRanges.owns(region, "trainers", trainer) then return own(trainer) end
    return region.flags + flags.TRAINER_FLAGS_START + tonumber(trainer) - region.trainers
  end
end

-- What the region's game hides and sets when a new game starts.
function RegionStory.seed(region, numbers, flags, store)
  if store.flags[region.flags] then return end
  store.flags[region.flags] = true
  for _, id in ipairs(flags.NEW_GAME_HIDE_FLAGS) do store.flags[numbers:flag(id)] = true end
  for _, row in ipairs(flags.NEW_GAME_RESET_VARS) do store.vars[numbers:var(row.id)] = row.value end
end

-- A save that has not met the region yet starts its story when it is read.
local function wrapLoading(region, numbers, flags)
  local own = flags.loadInto
  function flags.loadInto(store, saved)
    local loaded = own(store, saved)
    RegionStory.seed(region, numbers, flags, store)
    return loaded
  end
end

-- The few the region's game forgets when a map is left.
local function wrapForgotten(numbers, space)
  local own, ids = space.tempFieldEventFlags, space.TEMP_FIELD_EVENT_FLAGS
  function space.tempFieldEventFlags(session)
    local out = {}
    for _, id in ipairs(own(session)) do out[#out + 1] = id end
    for _, id in ipairs(ids) do out[#out + 1] = numbers:flag(id) end
    return out
  end
end

-- Steps that only the region's game counts (Daisy's next massage).
local function wrapCounters(numbers, semantics)
  local own = semantics.var
  function semantics.var(session, name)
    return own(session, name) or name == "massageSteps" and numbers:var(semantics.FRLG_VARS[name]) or nil
  end
end

-- The engine keeps FireRed's names of flags in `flags.IDS`.  `objects` puts
-- some of Kanto's people in place by itself when their map is loaded.
function RegionStory.install(region, numbers, engine, ownsMap)
  local flags, objects = engine.Flags, engine.Objects
  local function flag(id) return numbers:flag(id) end
  local function var(id) return numbers:var(id) end
  wrap(region, flags, "getFlag", flags.IDS, flag, numbers.sharedFlags)
  wrap(region, flags, "setFlag", flags.IDS, flag, numbers.sharedFlags)
  wrap(region, flags, "getVar", flags.VAR_IDS, var, numbers.sharedVars)
  wrap(region, flags, "setVar", flags.VAR_IDS, var, numbers.sharedVars)
  RegionStory.wrapTrainers(region, flags)
  wrapLoading(region, numbers, flags)
  wrapForgotten(numbers, engine.Space)
  wrapCounters(numbers, engine.Semantics)
  local loadMap = objects.loadMap
  function objects.loadMap(game, mapId, ...)
    if ownsMap(mapId) then return RegionStory.within(loadMap, game, mapId, ...) end
    return loadMap(game, mapId, ...)
  end
end

return RegionStory
