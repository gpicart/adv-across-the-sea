-- A region read from no game, as other mods ask for it (main.lua,
-- `exports.drawnRegions()`): the constants of a game say nothing of its
-- trainers, so here is what those mods look for in them.
--
--   id, name, owns(mapId), badges(), hasBadge(n), league()   as those of
--                src/RegionRows.lua
--   here()       whether the player is in it
--   aces         the level of the strongest one of each of its eight leaders,
--                in the order of the story, and of its champion.  Some leaders
--                can be fought in another order: a level is never below the one
--                before it
--   trainer(id)  of one of its own, { boss, untouched }; nil for the rest.
--                Who fights beside a boss (src/OwnDuos.lua) is one, too
local DrawnRegion = {}

local LEADERS = { "falkner", "bugsy", "whitney", "morty", "chuck", "jasmine", "pryce", "clair", "lance" }
local BOSSES = { LEADER = true, ["ELITE FOUR"] = true, CHAMPION = true }
local EXECUTIVE, RIVAL = "EXECUTIVE", "TRAINER_CLASS_RIVAL"
-- The first battle, with nothing but the first POKéMON on each side.
local FIRST = "silver1"

local function isBoss(fight)
  return BOSSES[fight.like] == true or fight.title == EXECUTIVE or fight.class == RIVAL
end

local function strongest(party)
  local most = 0
  for _, row in ipairs(party) do most = math.max(most, row[2]) end
  return most
end

function DrawnRegion.aces(fights)
  local parties, out, most = {}, {}, 0
  for _, fight in ipairs(fights) do parties[fight.id] = fight.party end
  for i, id in ipairs(LEADERS) do
    most = math.max(most, strongest(assert(parties[id], id)))
    out[i] = most
  end
  return out
end

-- `progress`: its row of src/PhoneProgress.lua; `current()`: the map.
function DrawnRegion.new(region, progress, current)
  local fights, helpers = region.story.fights, {}
  for _, fight in ipairs(fights) do
    if fight.beside then helpers[fight.beside] = true end
  end
  local out = { aces = DrawnRegion.aces(fights) }
  for _, name in ipairs({ "id", "name", "owns", "badges", "hasBadge", "league" }) do out[name] = progress[name] end
  function out.here() return progress.owns(current()) == true end
  function out.trainer(id)
    local own = progress.ownTrainer(id)
    if not own then return nil end
    local fight = fights[own]
    if not fight then return { boss = false, untouched = false } end
    return { boss = isBoss(fight) or helpers[fight.id] == true, untouched = fight.id == FIRST }
  end
  return out
end

return DrawnRegion
