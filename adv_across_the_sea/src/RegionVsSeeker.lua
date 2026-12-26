-- The Vs. Seeker, in the region only: Emerald left it out for Match Call.
-- The engine has FireRed's whole; it is given the region's numbers, and
-- asked wherever Emerald's rematches would be.
local RegionRanges = require((...):gsub("[^.]+$", "") .. "RegionRanges")

local RegionVsSeeker = {}

-- Who fights again, and as whom, by the moved numbers of the trainers.
function RegionVsSeeker.moveTrainers(numbers, data)
  data.byBase, data.byAny = {}, {}
  for i, row in ipairs(data.REMATCHES) do
    for j, id in ipairs(row) do
      if id ~= data.SKIP and id ~= data.TRAINER_NONE then
        row[j] = numbers:trainer(id)
        data.byAny[row[j]] = data.byAny[row[j]] or i
      end
    end
    data.byBase[row[1]] = data.byBase[row[1]] or i
  end
end

-- `forbidden`: the maps where it cannot be used.
local function moveNumbers(region, numbers, seeker, forbidden)
  seeker.FLAG_SYS_VS_SEEKER_CHARGING = numbers:flag(seeker.FLAG_SYS_VS_SEEKER_CHARGING)
  for i, id in ipairs(seeker.TIER_FLAGS) do seeker.TIER_FLAGS[i] = numbers:flag(id) end
  for _, map in ipairs(forbidden) do table.insert(seeker.EXCLUDED_PRET_MAPS, map) end
  local own = seeker.runningBehavior
  function seeker.runningBehavior(picture) return own((tonumber(picture) or 0) - region.sprites) end
end

-- The ways of standing it gives a trainer are already the engine's own;
-- `Objects` would read them as Emerald's numbers.
local function keepMovements(seeker, types)
  local function wrap(name)
    local own = seeker[name]
    seeker[name] = function(...)
      local canon = types.canon
      function types.canon(_, id) return tonumber(id) end
      local ok, why = pcall(own, ...)
      types.canon = canon
      if not ok then error(why, 0) end
    end
  end
  wrap("startAllRespondantIdleMovements")
  wrap("resetObjectMovementAfterChargeComplete")
  wrap("mapReset")
  wrap("clearRematchStateByTrainerId")
end

local function wrapItem(items, data, seeker, here)
  local own = items.useField
  function items.useField(session, bag, id, ...)
    if not here() or data.toNumericId(id) ~= seeker.ITEM_VS_SEEKER then return own(session, bag, id, ...) end
    if seeker.canUseHere(session) then return true, "vs_seeker", nil end
    return false, "vs_seeker", seeker.notTimeText(session)
  end
end

-- `rematch` is Emerald's list of who wants to fight again.
function RegionVsSeeker.wrapRematches(region, engine, rematch)
  local seeker, flags = engine.VsSeeker, engine.Flags
  local function regional(id) return RegionRanges.owns(region, "trainers", id) end
  local function talkedTo()
    local space = engine.Space
    return flags.getVar(space.store, space.vm and space.vm.ctx, engine.Ctx.VAR_LAST_TALKED)
  end
  local function wrap(name, instead)
    local own = rematch[name]
    rematch[name] = function(session, id, ...)
      if regional(id) then return instead(id) end
      return own(session, id, ...)
    end
  end
  wrap("rematchTrainerId", function(id) return seeker.rematchTrainerId(id) end)
  wrap("isTrainerReadyForRematch", function(id) return seeker.isTrainerReadyForRematch(id, talkedTo()) end)
  wrap("onTrainerBattleWon", function(id) seeker.clearRematchStateByTrainerId(id, talkedTo()) end)
  wrap("onRematchBattleWon", function(id)
    seeker.clearRematchStateByTrainerId(id, talkedTo())
    seeker.clearRematchStateOfLastTalked(talkedTo(), id)
  end)
end

function RegionVsSeeker.install(region, numbers, engine, here, forbidden)
  RegionVsSeeker.moveTrainers(numbers, engine.VsSeekerData)
  moveNumbers(region, numbers, engine.VsSeeker, forbidden)
  keepMovements(engine.VsSeeker, engine.MovementTypes)
  wrapItem(engine.ItemUse, engine.ItemsData, engine.VsSeeker, here)
  RegionVsSeeker.wrapRematches(region, engine, engine.Rse.system("rematch"))
  -- Emerald's save throws its charge away.
  function engine.SaveRules.restoreVsSeeker(saved) return type(saved) == "table" and saved or nil end
end

return RegionVsSeeker
