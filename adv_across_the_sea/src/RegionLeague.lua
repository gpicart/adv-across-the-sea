-- Winning the region's League: its own flag for it, its own credits, and
-- its Hall of Fame in the PC.  Emerald's League is not touched.
local RegionLeague = {}

local CLEAR = "FLAG_SYS_GAME_CLEAR"
local SCENE = "VAR_MAP_SCENE_INDIGO_PLATEAU_EXTERIOR"

-- The Hall of Fame asks for the flag of the game that is running; while
-- `inducting()` it gets the region's.
function RegionLeague.wrapHall(flags, cleared, inducting)
  local own, regional = flags.forVersion, setmetatable({}, { __mode = "k" })
  function flags.forVersion(id)
    local found = own(id)
    if not inducting() then return found end
    if not regional[found] then
      local ids = setmetatable({ [CLEAR] = cleared }, { __index = found.IDS })
      regional[found] = setmetatable({ IDS = ids }, { __index = found })
    end
    return regional[found]
  end
end

-- The places the credits show are named by its own game's numbers.
local function wrapCredits(numbers, credits, catalog)
  local own = catalog.mapIdFor
  function catalog.mapIdFor(group, ...)
    group = tonumber(group) or 0
    if credits.isOpen() and group < numbers.region.mapGroups then group = numbers:group(group) end
    return own(group, ...)
  end
end

-- `rows` as Emerald shows them, with the Hall of Fame before the last one.
function RegionLeague.withHall(rows, label)
  local out = {}
  for i, row in ipairs(rows) do
    if row.id == "hall" then return rows end
    if i == #rows then out[i] = { id = "hall", label = label } end
    out[#out + 1] = row
  end
  return out
end

-- `won()`: whether the PC has that row.
function RegionLeague.wrapPc(pc, texts, won)
  local own, seen, longer = pc.rootEntries, nil, nil
  function pc.rootEntries(...)
    local rows = own(...)
    if not won() then return rows end
    if rows ~= seen then seen, longer = rows, RegionLeague.withHall(rows, texts.plain("gText_HallOfFame")) end
    return longer
  end
end

function RegionLeague.install(numbers, engine, here)
  local flags, hall = engine.Flags, engine.HallOfFame
  local cleared = numbers:flag(numbers.from.flags.byName[CLEAR])
  RegionLeague.wrapHall(flags, cleared, function() return hall.isOpen() and here() end)
  flags.VAR_IDS[SCENE] = numbers:var(flags.VAR_IDS[SCENE])
  wrapCredits(numbers, engine.Credits, engine.MapCatalog)
  RegionLeague.wrapPc(engine.PlayerPc, engine.RomText, function()
    return engine.Space.store ~= nil and flags.getFlag(engine.Space.store, nil, cleared)
  end)
end

return RegionLeague
