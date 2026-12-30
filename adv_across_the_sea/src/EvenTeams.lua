-- Two trainers against the player bring as many POKéMON each: in the pairs of
-- src/KantoPairs.lua and src/JohtoPairs.lua, in those of TEAM ROCKET and in
-- the two who see the player at once in any region.  Whoever has fewer brings
-- more, up to the other's number (three at most: the game takes no more).
--
-- What they bring is written, in the pair's `spare` or in the trainer's row,
-- or is what others of their class and region have at that level.  It is put in the row while
-- the engine builds the team, so that the other mods work on it as on the
-- rest, with how many they are in `lent`; alone, everybody has their own team.
local EvenTeams = {}
EvenTeams.__index = EvenTeams

local MOST = 3
local NEAR = 8 -- levels below theirs, for a POKéMON of others to be one of their time
-- Never brought: alone they can do nothing.
local NEVER = { "UNOWN", "DITTO", "SMEARGLE", "WOBBUFFET", "WYNAUT", "FEEBAS", "MAGIKARP", "ABRA" }
local LEGEND = 580 -- the sum of the stats of those that nobody on a road has

-- `regionOf(number)`: anything that tells a trainer's region from another's.
function EvenTeams.new(engine, regionOf)
  return setmetatable({ engine = engine, regionOf = regionOf, spares = {} }, EvenTeams)
end

-- `list`: pairs of trainers, as src/TrainerPairs.lua takes them.  A row's
-- `spare` is who else the one with fewer brings, by name.
function EvenTeams:add(list, id)
  for _, row in ipairs(list) do
    if row.spare then self.spares[id(row.spare.of)] = row.spare end
  end
end

function EvenTeams:rows() return self.engine.Trainers.pack().trainers end

local function lowest(party)
  local level = math.huge
  for _, mon in ipairs(party) do level = math.min(level, tonumber(mon.level)) end
  return level
end

function EvenTeams:named(name)
  local names = self.engine.Constants.of(self.engine.GameVersion.get()).species.byName
  return assert(names["SPECIES_" .. name], name), names
end

-- What each species has grown from.
function EvenTeams:readBases()
  local pokemon, before = self.engine.Pokemon, {}
  local _, names = self:named(NEVER[1])
  self.never = {}
  for _, name in ipairs(NEVER) do self.never[self:named(name)] = true end
  for _, id in pairs(names) do
    for _, step in ipairs(pokemon.evolutions(id)) do before[tonumber(step.target)] = id end
  end
  self.before = before
end

function EvenTeams:baseOf(species)
  if not self.before then self:readBases() end
  while self.before[species] do species = self.before[species] end
  return species
end

local function classOf(trainers, row)
  local names = trainers.pack().classNames or {}
  return row.className or names[tonumber(row.class) or 0]
end

-- The lowest level at which each species is seen among the trainers of a
-- region, `class` only or everybody (nil).
function EvenTeams:used(region, class)
  local out = {}
  for number, row in pairs(self:rows()) do
    if self.regionOf(number) == region and (not class or classOf(self.engine.Trainers, row) == class) then
      for _, mon in ipairs(row.party or {}) do
        local species, level = tonumber(mon.species), tonumber(mon.level)
        out[species] = math.min(out[species] or level, level)
      end
    end
  end
  return out
end

-- Whether two species are of the same first type.
function EvenTeams:isAlike(species, other)
  local types = self.engine.Pokemon.types
  return types(species)[1] == types(other)[1]
end

function EvenTeams:isLegend(species)
  local sum, stats = 0, self.engine.Pokemon.stats(species) or {}
  for _, stat in ipairs({ "hp", "atk", "def", "spe", "spa", "spd" }) do sum = sum + (tonumber(stats[stat]) or 0) end
  return sum >= LEGEND
end

-- The species of `used` that fit at `level`, in order; `isTaken`: the lines
-- already there; `like`: a species whose first type they have to have.
function EvenTeams:fitting(used, level, isTaken, like)
  local out = {}
  for species, from in pairs(used) do
    if from <= level and from >= level - NEAR and not isTaken[self:baseOf(species)] and not self.never[species]
      and not self:isLegend(species) and (not like or self:isAlike(species, like)) then
      out[#out + 1] = species
    end
  end
  table.sort(out)
  return out
end

function EvenTeams:isInGym() return tostring(self.engine.Map.current):find("_GYM", 1, true) ~= nil end

-- One more species for `number`, always the same: of their class, or of
-- anybody with their type; if there is none, their own first one again.
function EvenTeams:pick(number, row, level, isTaken)
  local region, own = self.regionOf(number), tonumber(row.party[1].species)
  self:baseOf(own)
  local mates = self:used(region, classOf(self.engine.Trainers, row))
  local everybody = self:used(region)
  local tries = { { mates, own }, { mates }, { everybody, own } }
  if self:isInGym() then tries = { { mates, own }, { everybody, own } } end
  for _, try in ipairs(tries) do
    local list = self:fitting(try[1], level, isTaken, try[2])
    if #list > 0 then return list[number % #list + 1] end
  end
  return own
end

function EvenTeams:spareOf(number, row)
  local names, out = self.spares[number] or row.spare or {}, {}
  for i, name in ipairs(names) do out[i] = self:named(name) end
  return out
end

-- The row's party with `count` more, behind the first: at the lowest level of
-- the two teams.
function EvenTeams:withMore(number, count, partner)
  local row, isTaken = self:rows()[number], {}
  for _, party in ipairs({ row.party, partner.party }) do
    for _, mon in ipairs(party) do isTaken[self:baseOf(tonumber(mon.species))] = true end
  end
  local level = math.min(lowest(row.party), lowest(partner.party))
  local first, party, spare = row.party[1], { unpack(row.party) }, self:spareOf(number, row)
  for i = 1, count do
    local species = spare[i] or self:pick(number, row, level, isTaken)
    isTaken[self:baseOf(species)] = true
    table.insert(party, i + 1, { species = species, level = level, iv = first.iv, rawIv = first.rawIv })
  end
  return party
end

-- Runs `act` with `party`, which has `count` more, in the trainer's row.
local function lending(row, party, count, act)
  local own = row.party
  row.party, row.lent = party, count
  local ok, one, two = pcall(act)
  row.party, row.lent = own, nil
  if not ok then error(one, 0) end
  return one, two
end

-- `join(foe, other)`: the engine's own, which puts both teams in one and says
-- how many are the first one's.  Another mod may count on the team of always
-- and take one away for each that is put here: then one more, until it is even.
function EvenTeams:join(join, foe, other)
  local both, half = join(foe, other)
  local rows, one = self:rows(), tonumber(foe.trainerId)
  other = tonumber(other)
  local isFirst = half < #both.party - half
  if not (one and rows[one] and rows[other]) then return both, half end
  local number, partner = isFirst and one or other, rows[isFirst and other or one]
  for count = 1, MOST do
    if #both.party == 2 * half then break end
    both, half = lending(rows[number], self:withMore(number, count, partner), count, function()
      return join(isFirst and self.engine.Trainers.foeFromId(one) or foe, other)
    end)
  end
  return both, half
end

function EvenTeams:install()
  local bridge = self.engine.BattleBridge
  local own = bridge.twoOpponentFoe
  function bridge.twoOpponentFoe(foe, other) return self:join(own, foe, other) end
end

return EvenTeams
