-- FRESH START (docs/dev/region-lock-plan.md): the level up to which a POKéMON
-- can battle in a region.  It is a little over the best one of the LEADER
-- whom the region's badges say is next, and of its CHAMPION with eight; once
-- its League is won there is none.  Nor is there before the first trip.
local LevelLimit = {}
LevelLimit.__index = LevelLimit

LevelLimit.MARGIN = 5
local LEADERS = 8
-- In the order of each game.  The CHAMPION of FireRed has a team for each
-- first POKéMON.
local NAMES = {
  emerald = { "ROXANNE_1", "BRAWLY_1", "WATTSON_1", "FLANNERY_1", "NORMAN_1", "WINONA_1", "TATE_AND_LIZA_1",
    "JUAN_1", "WALLACE" },
  firered = { "LEADER_BROCK", "LEADER_MISTY", "LEADER_LT_SURGE", "LEADER_ERIKA", "LEADER_KOGA", "LEADER_SABRINA",
    "LEADER_BLAINE", "LEADER_GIOVANNI", "CHAMPION_FIRST_SQUIRTLE" },
}
NAMES.leafgreen = NAMES.firered

-- `rows`: RegionRows' list, the player's region first; a region read from no
-- game has `aces()`, the nine levels.  `isOn()`: the option; `hasSailed()`:
-- Voyage's.
function LevelLimit.new(engine, rows, isOn, hasSailed)
  return setmetatable({ engine = engine, rows = rows, isOn = isOn, hasSailed = hasSailed, read = {} }, LevelLimit)
end

local function bestOf(team)
  local best = 0
  for _, mon in ipairs(team or {}) do best = math.max(best, tonumber(mon.level) or 0) end
  return best
end

-- The nine levels of a region, from the game's own teams.
function LevelLimit:aces(region)
  if region.aces then return region.aces() end
  if not self.read[region.id] then
    local out = {}
    for number, name in ipairs(NAMES[region.game]) do
      local trainer = self.engine.Trainers.get(region.trainer("TRAINER_" .. name))
      out[number] = bestOf(trainer and trainer.party)
    end
    self.read[region.id] = out
  end
  return self.read[region.id]
end

-- The best level of who is next in a region.
function LevelLimit:ace(region)
  return self:aces(region)[math.min(region.badges(), LEADERS) + 1]
end

-- A region's limit once the player is there, or nil.
function LevelLimit:of(region)
  if not self.isOn() or region.league() then return nil end
  return self:ace(region) + LevelLimit.MARGIN
end

function LevelLimit:region() return self.rows:list()[1] end

-- The limit where the player is, or nil.
function LevelLimit:now()
  if not self.isOn() or not self.engine.Space.store or not self.hasSailed() then return nil end
  return self:of(self:region())
end

local function isEgg(mon) return mon.isEgg or mon.egg or false end

-- Whether `limit` leaves one out; with no limit it is that of now.
function LevelLimit:locks(mon, limit)
  limit = limit or self:now()
  return limit ~= nil and not isEgg(mon) and (tonumber(mon.level) or 0) > limit
end

-- The places of those of a team who are not locked.
function LevelLimit:fitting(team, limit)
  local out = {}
  limit = limit or self:now()
  for place, mon in ipairs(team) do
    if not (limit and self:locks(mon, limit)) then out[#out + 1] = place end
  end
  return out
end

-- Those themselves.
function LevelLimit:able(team, limit)
  local out = {}
  for i, place in ipairs(self:fitting(team, limit)) do out[i] = team[place] end
  return out
end

function LevelLimit:countLocked(team, limit) return #team - #self:fitting(team, limit) end

-- Whether the lock leaves the player with nobody to battle with.
function LevelLimit:leavesNobody(team, limit)
  limit = limit or self:now()
  if not limit or self:countLocked(team, limit) == 0 then return false end
  for _, mon in ipairs(self:able(team, limit)) do
    if not isEgg(mon) and (tonumber(mon.hp) or 0) > 0 then return false end
  end
  return true
end

return LevelLimit
