-- The stronger teams of a region written here: whoever has a number in the
-- PHONE (src/PhoneJohto.lua) comes back with the same POKéMON, grown.  How
-- far, the player's badges there say, as in Johto's own games.
--
-- Each team is a trainer with a number of its own, so that the engine knows
-- it as it does FireRed's: they are in the VS. SEEKER's table.
local folder = (...):gsub("[^.]+$", "")
local RegionRanges = require(folder .. "RegionRanges")
local RegionVsSeeker = require(folder .. "RegionVsSeeker")

local OwnRematches = {}
OwnRematches.__index = OwnRematches

-- From how many badges on, and the level of the strongest one then.
OwnRematches.STAGES = { { badges = 2, level = 20 }, { badges = 4, level = 27 }, { badges = 6, level = 36 },
  { badges = 8, level = 43 } }
local STRONGER = 3 -- levels: less than this is not worth another battle
local LAST = 5 -- those that whoever was strong already has more in the last one
local FIRST, EACH = 1000, 4 -- of the region's trainers; four numbers for each battle
local GROWN = 30 -- the level from which a stone, a trade or friendship has done its work

-- `trainers`: src/OwnTrainers.lua; `badges()`: how many the player has there;
-- `people`: the rows of the PHONE.
function OwnRematches.new(region, engine, trainers, people, badges)
  return setmetatable({ region = region, engine = engine, trainers = trainers, people = people, badges = badges,
    teams = {} }, OwnRematches)
end

local function strongest(party)
  local most = 0
  for _, row in ipairs(party) do most = math.max(most, row[2]) end
  return most
end

-- What a species is at a level.
function OwnRematches:grown(species, level)
  local ways = self.engine.Evolution
  for _, way in ipairs(self.engine.Pokemon.evolutions(species)) do
    local isByLevel = way.method >= ways.EVO_LEVEL and way.param > 1
      and way.method ~= ways.EVO_TRADE and way.method ~= ways.EVO_TRADE_ITEM and way.method ~= ways.EVO_ITEM
      and way.method ~= ways.EVO_BEAUTY
    if level >= (isByLevel and way.param or GROWN) then return self:grown(way.target, level) end
  end
  return species
end

-- The same team, its strongest at `level` and the others closer to it than
-- they were.  They know what their level teaches them.
function OwnRematches:party(fight, level)
  local out, most = self.trainers:party(fight), strongest(fight.party)
  for i, one in ipairs(out) do
    one.level = level - math.floor((most - fight.party[i][2]) / 2)
    one.species, one.moves = self:grown(one.species, one.level), nil
  end
  return out
end

-- The numbers of somebody's teams after the first, with the badges each asks
-- for; the ones that would be no stronger are left out.
function OwnRematches:stages(id)
  local fight, index = self.trainers:named(id)
  local out, first = {}, strongest(fight.party)
  for i, stage in ipairs(OwnRematches.STAGES) do
    local level = i == #OwnRematches.STAGES and math.max(stage.level, first + LAST) or stage.level
    if level >= first + STRONGER then
      out[#out + 1] = { id = self.region.trainers + FIRST + index * EACH + i - 1, badges = stage.badges, level = level }
    end
  end
  return out, fight, self.trainers:number(index)
end

function OwnRematches:addTeams()
  local all = self.engine.Trainers.pack().trainers
  for _, person in ipairs(self.people) do
    local stages, fight = self:stages(person.trainer)
    for _, stage in ipairs(stages) do
      local row = self.trainers:row(fight)
      row.party = self:party(fight, stage.level)
      all[stage.id] = row
    end
  end
end

-- Among FireRed's, in the table that says who comes back as whom.
function OwnRematches:addRows()
  local data = self.engine.VsSeekerData
  for _, person in ipairs(self.people) do
    local stages, _, base = self:stages(person.trainer)
    local row, at = { base }, #data.REMATCHES + 1
    for _, stage in ipairs(stages) do row[#row + 1] = stage.id end
    data.REMATCHES[at], data.byBase[base] = row, at
    for _, id in ipairs(row) do data.byAny[id] = at end
    self.teams[base] = stages
  end
end

-- As whom they come back now: the first one until there are enough badges.
function OwnRematches:teamOf(base)
  local team, badges = base, self.badges()
  for _, stage in ipairs(self.teams[base] or {}) do
    if badges >= stage.badges then team = stage.id end
  end
  return team
end

function OwnRematches:install()
  self:addRows()
  local seeker = self.engine.VsSeeker
  local own = seeker.rematchTrainerId
  function seeker.rematchTrainerId(id, ...)
    if RegionRanges.owns(self.region, "trainers", id) then return self:teamOf(id) end
    return own(id, ...)
  end
  RegionVsSeeker.wrapRematches(self.region, self.engine, self.engine.Rse.system("rematch"))
end

return OwnRematches
