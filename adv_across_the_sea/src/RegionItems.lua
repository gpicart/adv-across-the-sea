-- One bag for the whole adventure, with what each region gives.
--
-- Emerald has every item of the regions, with their names and prices, but
-- some do nothing in it, and its bag has room for one region's.  This gives
-- them back what they do, and the bag the room.
local RegionItems = {}

-- Room for the key items of every region: a lost one would close the story.
-- Of the rest, as much as the roomiest of the games.
function RegionItems.widen(capacity, regional)
  for pocket, room in pairs(regional) do
    if pocket == "KEY_ITEMS" then capacity[pocket] = capacity[pocket] + room
    else capacity[pocket] = math.max(capacity[pocket] or 0, room) end
  end
end

-- Whether it goes on SELECT and what it does in battle, as its game says.
function RegionItems.wrapInfo(items, revived, regional)
  local own = items.info
  function items.info(id)
    local info = own(id)
    local number = info and items.toNumericId(id)
    if not revived[number] then return info end
    local source = regional[number]
    info.registrability, info.battleUsage = source.registrability, source.battleUsage
    return info
  end
end

-- What Emerald's bag answers "there's a time and place" to.  `onRoad`: is
-- the player on a road where nobody gets off the bicycle?
function RegionItems.wrapUse(row, engine, onRoad)
  local use, own, ids = engine.ItemUse, engine.ItemUse.useField, row.numbers.from.items.byName
  local works = {
    [ids.ITEM_POKE_FLUTE] = use.usePokeFlute,
    [ids.ITEM_BICYCLE] = function(session, id)
      if onRoad() then return false, "bike", engine.RomText.box("gText_CantDismountBike") end
      return use.useBike(session, id)
    end,
  }
  function use.useField(session, bag, id, ...)
    local work = works[engine.ItemsData.toNumericId(id)]
    if work then return work(session, id) end
    return own(session, bag, id, ...)
  end
end

-- Both regions give one METEORITE to someone.  Kanto's errand leaves it in
-- the bag while Hoenn's still waits for it.
function RegionItems.wrapErrands(row, bag, isSet)
  local own, waiting = bag.remove, {}
  for _, errand in ipairs(row.region.errands) do
    waiting[row.numbers.to.items.byName[errand.item]] = errand
  end
  function bag.remove(from, id, ...)
    local errand = row.here() and waiting[tonumber(id)]
    if errand and isSet(errand.got) and not isSet(errand.done) then return true end
    return own(from, id, ...)
  end
end

local function byId(names, ids)
  local out = {}
  for _, name in ipairs(names) do out[assert(ids[name], name)] = true end
  return out
end

function RegionItems.install(row, engine)
  local ids, flags, store = row.numbers, engine.Flags, function() return engine.Space.store end
  local road = ids:flag(ids.from.flags.byName[row.region.cyclingRoad.flag])
  RegionItems.widen(engine.Profile.of(ids.to.game).bag.capacity, engine.Profile.of(ids.from.game).bag.capacity)
  engine.ItemsData.applyProfile(ids.to.game)
  RegionItems.wrapInfo(engine.ItemsData, byId(row.region.items, ids.from.items.byName),
    row.import:table("items/pack.lua").items)
  RegionItems.wrapUse(row, engine, function() return row.here() and flags.getFlag(store(), nil, road) end)
  RegionItems.wrapErrands(row, engine.Bag, function(name)
    return flags.getFlag(store(), nil, ids.to.flags.byName[name])
  end)
end

return RegionItems
