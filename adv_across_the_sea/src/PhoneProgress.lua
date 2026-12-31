-- What the save says of a region, as the PHONE asks it: `begun()`, whether its
-- story goes on, `badges()`, `isChampion()`, and `name` and `dex`, how many
-- POKéMON its POKéDEX has.
local RegionRanges = require((...):gsub("[^.]+$", "") .. "RegionRanges")

local PhoneProgress = {}

local BADGES = { "ZEPHYR", "HIVE", "PLAIN", "FOG", "STORM", "MINERAL", "GLACIER", "RISING" }
local CHOSEN = 2 -- of Johto's variable ELM: there is a first POKéMON

local function varOf(engine, id)
  local store = engine.Space.getStore()
  return tonumber(store.vars[id]) or 0
end

-- A region with a game: `row` is of src/RegionRows.lua, `region` of
-- src/Regions.lua and `begun` of src/Shores.lua.
function PhoneProgress.ofGame(engine, row, region, begun)
  return {
    name = row.name, dex = region.dex, badges = row.badges, isChampion = row.league,
    begun = function() return varOf(engine, row.var(begun.var)) >= begun.from end,
  }
end

-- Johto.  It has what src/Calls.lua asks of a
-- region too, `owns(mapId)` among it, and src/RegionLevels.lua; and
-- `hasBadge(number)`, one of its eight in the order of the story, whose flags
-- are `badgeFlags`.
function PhoneProgress.ofJohto(engine, region, owns)
  local story, badgeFlags = region.story, {}
  for number, name in ipairs(BADGES) do badgeFlags[number] = region.flags + story.flags[name .. "_BADGE"] end
  local function hasBadge(number)
    return engine.Flags.getFlag(engine.Space.getStore(), nil, badgeFlags[number]) == true
  end
  local function badges()
    local count = 0
    for number = 1, #BADGES do count = count + (hasBadge(number) and 1 or 0) end
    return count
  end
  local function isChampion()
    return engine.Flags.getFlag(engine.Space.getStore(), nil, region.flags + story.flags.CHAMPION) == true
  end
  return {
    id = region.id, name = region.name:upper(), dex = 251,
    badges = badges, hasBadge = hasBadge, badgeFlags = badgeFlags,
    isChampion = isChampion, league = isChampion, owns = owns,
    flag = function(name) return region.flags + assert(story.flags[name], name) end,
    ownTrainer = function(id)
      return RegionRanges.owns(region, "trainers", id) and tonumber(id) - region.trainers or nil
    end,
    begun = function() return varOf(engine, region.vars + story.vars.ELM) >= CHOSEN end,
  }
end

return PhoneProgress
