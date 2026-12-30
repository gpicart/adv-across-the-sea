-- With FRESH START on, a region is as strong as its game made it.  The mods
-- that measure the player are given what counts there:
--
--   * Advance Scaling, only those who can battle, never the BOXES, and never
--     past the best level of the next LEADER, or for a boss, past what takes
--     its team to the limit: it keeps up with the player to the end;
--   * Advance Difficulty, which trains a team by how many badges there are,
--     the region's alone.
local LockedFoes = {}
LockedFoes.__index = LockedFoes

local SCALING = "adv_scaling"

function LockedFoes.new(engine, limit)
  return setmetatable({ engine = engine, limit = limit, building = 0 }, LockedFoes)
end

-- The most the player's level may count.  Advance Scaling gives a boss's team
-- `bossMargin` levels more, and it ends at the limit.
function LockedFoes:ceiling(bossMargin)
  local region = self.limit:region()
  if self.isBoss then return self.limit:of(region) - bossMargin end
  return self.limit:ace(region)
end

-- The player's level for Advance Scaling: `average` is its own.
function LockedFoes:reference(average, bossMargin)
  local team, able = self.engine.Runtime.getSession().party, {}
  for _, mon in ipairs(self.limit:able(team)) do
    if not self.engine.Pokemon.isEgg(mon) then able[#able + 1] = mon end
  end
  return math.min(average(able), self:ceiling(bossMargin))
end

-- `find`: the mod's own.  It is asked by the table for its level, for the
-- trainers' and for the wild ones'.
function LockedFoes:wrapScaling(find)
  local other = find(SCALING)
  local levels = other and other.exports and other.exports.TrainerLevels
  if not (levels and levels.reference) then return end
  local reference = levels.reference
  function levels.reference(from, scaling, ...)
    if not self.limit:now() then return reference(from, scaling, ...) end
    return self:reference(scaling.referenceOf, scaling.BOSS_MARGIN)
  end
  self:wrapTeams(levels)
end

-- Whose team is being raised: a boss's, or another's.
function LockedFoes:wrapTeams(levels)
  local apply = levels.apply
  local function done(ok, ...)
    self.isBoss = false
    if not ok then error((...), 0) end
    return ...
  end
  function levels.apply(foe, opts)
    self.isBoss = opts.bosses:isBoss(tonumber(foe.trainerId), tonumber(foe.trainerClass))
    return done(pcall(apply, foe, opts))
  end
end

-- While a team is built, whoever counts the badges gets the region's.
function LockedFoes:wrapBadges()
  local trainers, flags = self.engine.Trainers, self.engine.Flags
  local build, count = trainers.foeFromId, flags.countBadges
  local function built(ok, ...)
    self.building = self.building - 1
    if not ok then error((...), 0) end
    return ...
  end
  function trainers.foeFromId(...)
    self.building = self.building + 1
    return built(pcall(build, ...))
  end
  function flags.countBadges(...)
    if self.building > 0 and self.limit:now() then return self.limit:region().badges() end
    return count(...)
  end
end

-- After the other mods' own.
function LockedFoes:install(find)
  self:wrapScaling(find)
  self:wrapBadges()
end

return LockedFoes
