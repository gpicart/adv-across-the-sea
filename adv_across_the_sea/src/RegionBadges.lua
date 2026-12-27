-- The badges of the whole adventure, eight a region.
--
--   * What a badge lets the player do out of battle (Cut, Fly, Surf...) is
--     asked of the region they are in, so that no gym can be skipped.
--   * What it does in battle (stronger Pokemon, traded ones that obey) is
--     kept everywhere: a team does not get weaker by crossing the sea.
--   * Whoever counts them counts all of them.
local RegionBadges = {}
RegionBadges.__index = RegionBadges

RegionBadges.EACH = 8

-- `rows` as main.lua makes them: region, numbers, here.  `drawn`: the flags of
-- the badges of a region read from no game, which are only counted.
function RegionBadges.new(engine, rows, drawn)
  local self = setmetatable({ engine = engine, rows = rows, drawn = drawn or {} }, RegionBadges)
  for _, row in ipairs(rows) do
    row.firstBadge = row.numbers:flag(row.numbers.from.flags.byName.FLAG_BADGE01_GET)
  end
  return self
end

local function holds(self, row, store, number)
  return self.engine.Flags.getFlag(store, nil, row.firstBadge + number - 1) == true
end

-- How many of one region's are in `store`, or in `flags` of a saved game.
function RegionBadges:countOf(row, store)
  local count = 0
  for number = 1, RegionBadges.EACH do
    if holds(self, row, store, number) then count = count + 1 end
  end
  return count
end

function RegionBadges:abroad(store)
  local count = 0
  for _, row in ipairs(self.rows) do count = count + self:countOf(row, store) end
  for _, flag in ipairs(self.drawn) do
    if self.engine.Flags.getFlag(store, nil, flag) == true then count = count + 1 end
  end
  return count
end

-- One region's, by number, for the trainer card.
function RegionBadges:held(row, store)
  local out = {}
  for number = 1, RegionBadges.EACH do out[number] = holds(self, row, store, number) end
  return out
end

-- The engine keeps FireRed's flags for these in `BADGE_FLAGS`.
function RegionBadges:wrapFieldMoves(fieldMoves)
  local own = fieldMoves.badgeFlag
  function fieldMoves.badgeFlag(move)
    for _, row in ipairs(self.rows) do
      if row.here() then return row.numbers:flag(fieldMoves.BADGE_FLAGS[move]) end
    end
    return own(move)
  end
end

function RegionBadges:wrapBattle(battle, space)
  local own = battle.hasBadge
  function battle.hasBadge(state, number)
    if own(state, number) then return true end
    -- A link battle has none, and a battle with badges of its own says which.
    if not state or state.link or state.badges ~= nil or not space.store then return false end
    for _, row in ipairs(self.rows) do
      if holds(self, row, space.store, number) then return true end
    end
    return false
  end
end

function RegionBadges:wrapCounts(flags, menu)
  local count, info = flags.countBadges, menu.continueInfoFromSave
  function flags.countBadges(store) return count(store) + self:abroad(store) end
  function menu.continueInfoFromSave(save, ...)
    local out = info(save, ...)
    if out then out.badges = out.badges + self:abroad({ flags = save.flags }) end
    return out
  end
end

function RegionBadges:install()
  local engine = self.engine
  self:wrapFieldMoves(engine.FieldMoves)
  self:wrapBattle(engine.BattleEngine, engine.Space)
  self:wrapCounts(engine.Flags, engine.MainMenu)
end

return RegionBadges
