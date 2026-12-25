-- The TOWN MAP and the maps on the walls of a region open Emerald's screen,
-- with the page of the region the player is in.  FireRed's own screen, which
-- the engine opens for them, reads the game that is running.
local RegionTownMap = {}

local TOWN_MAP = 361

-- In Emerald the TOWN MAP is an item that cannot be used.
local function wrapItem(items)
  local own = items.info
  function items.info(id)
    local info = own(id)
    if info and items.toNumericId(id) == TOWN_MAP then info.fieldUseName = "FieldUseFunc_TownMap" end
    return info
  end
end

-- Flying off Kanto's Cycling Road, or being taken off it, leaves it: the
-- engine does this with Emerald's own.
function RegionTownMap.leaveRoad(row, flags, store)
  local road, ids = row.region.cyclingRoad, row.numbers.from
  flags.setFlag(store, nil, row.numbers:flag(ids.flags.byName[road.flag]), false)
  flags.setVar(store, nil, row.numbers:var(ids.vars.byName[road.var]), 0)
end

local function wrapTravel(engine, rows)
  for _, name in ipairs({ "flyTo", "respawnAtHeal" }) do
    local own = engine.Field[name]
    engine.Field[name] = function(...)
      for _, row in ipairs(rows) do RegionTownMap.leaveRoad(row, engine.Flags, engine.Space.store) end
      return own(...)
    end
  end
end

function RegionTownMap.install(engine, rows)
  function engine.TownMap.show(options)
    return engine.MapScreen.show({
      session = options.session, mode = "wall", frameType = engine.MapNatives.frameType(options.session),
      onClose = function()
        if options.onClose then options.onClose() end
      end,
    })
  end
  wrapItem(engine.Items)
  wrapTravel(engine, rows)
end

return RegionTownMap
