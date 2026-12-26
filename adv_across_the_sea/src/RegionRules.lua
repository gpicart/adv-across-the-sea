-- Answers for a mod that draws the map and asks which game is open, to know
-- how a map's tiles are read: on a region's maps it is the region's game and
-- not Emerald.  Only while that mod is at work: the engine asks the same, and
-- for it the game is always Emerald.
local RegionRules = {}
RegionRules.__index = RegionRules

-- `gameOf(mapId)` is the game whose tiles a map has, or nil on Emerald's own.
function RegionRules.new(gameOf)
  return setmetatable({ gameOf = gameOf, game = nil }, RegionRules)
end

-- What is answered: the engine's Family (FireRed and LeafGreen, or the
-- others)...
function RegionRules:answerFamily(family)
  local active = family.active
  function family.active()
    if self.game then return family.of(self.game) end
    return active()
  end
  return self
end

-- ... and its GameVersion, for a mod that asks for the game by name.
function RegionRules:answerVersion(version)
  local get = version.get
  function version.get() return self.game or get() end
  return self
end

local function finish(self, before, ok, ...)
  self.game = before
  if not ok then error((...), 0) end
  return ...
end

-- Does `work` by the rules of the map's game.
function RegionRules:run(mapId, work, ...)
  local before = self.game
  self.game = self.gameOf(mapId)
  return finish(self, before, pcall(work, ...))
end

-- Changes `owner[name]` so that it is always done so; `mapOf` finds the map in
-- what it is called with.
function RegionRules:wrap(owner, name, mapOf)
  local own = owner[name]
  owner[name] = function(...) return self:run(mapOf(...), own, ...) end
end

return RegionRules
