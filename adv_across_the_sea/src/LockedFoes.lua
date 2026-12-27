-- With FRESH START on, a region is as strong as its game made it.  The mods
-- that measure the player are given what counts there:
--
--   * Advance Scaling, only those who can battle, never the BOXES, and never
--     past the best level of the next LEADER;
--   * Advance Difficulty, which trains a team by how many badges there are,
--     the region's alone.
local LockedFoes = {}
LockedFoes.__index = LockedFoes

local SCALING = "adv_scaling"

function LockedFoes.new(engine, limit)
  return setmetatable({ engine = engine, limit = limit, building = 0 }, LockedFoes)
end

-- The player's level for Advance Scaling: `average` is its own.
function LockedFoes:reference(average)
  local team, able = self.engine.Runtime.getSession().party, {}
  for _, mon in ipairs(self.limit:able(team)) do
    if not self.engine.Pokemon.isEgg(mon) then able[#able + 1] = mon end
  end
  return math.min(average(able), self.limit:ace(self.limit:region()))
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
    return self:reference(scaling.referenceOf)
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
