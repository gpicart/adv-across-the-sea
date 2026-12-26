-- More than one POKéMON that walk along the routes of the same region.  The
-- engine moves and meets a single one: here all of them move, and the engine
-- keeps the one that is where the player is.  The others wait in the mod's
-- part of the save.
--
-- src/RegionRoamers.lua says which region the engine's own is of.
local RoamingPack = {}
RoamingPack.__index = RoamingPack

local KEPT = "roamingPack"

-- `roamers`: src/RegionRoamers.lua; `region`: the id; `pack`: as
-- src/JohtoRoamers.lua; `save`: the mod's own values, with get and set;
-- `flags`: isSet(name) and set(name), of that region; `each`:
-- src/OneOfEach.lua.
function RoamingPack.new(engine, roamers, region, pack, save, flags, each)
  return setmetatable({ engine = engine, roamers = roamers, region = region, pack = pack, save = save,
    flags = flags, one = each }, RoamingPack)
end

function RoamingPack:isMine(roamer) return type(roamer) == "table" and roamer.region == self.region end

-- Everyone, the engine's first.  A save that is being read is not yet the one
-- that the game goes on with: then `session` says it.
function RoamingPack:all(session)
  local out = { session and self:isMine(session.roamer) and session.roamer or self.roamers:of(self.region) }
  for _, one in ipairs(self.save:get(KEPT) or {}) do out[#out + 1] = one end
  return out
end

local function isLoose(one) return one.active ~= false end

-- The engine only moves one that is still loose, so it never keeps another
-- while there is any.
local function rank(one, mapId)
  if not isLoose(one) then return 0 end
  return one.map == mapId and 2 or 1
end

-- The engine gets the one that matters on a map.
function RoamingPack:choose(session, all, mapId)
  local best = 1
  for i, one in ipairs(all) do
    if rank(one, mapId) > rank(all[best], mapId) then best = i end
  end
  session.roamer = table.remove(all, best)
  self.save:set(KEPT, all)
end

-- They are loose from the first step after they woke up.
function RoamingPack:release(session)
  if not self.flags.isSet(self.pack.awake) or #self:all(session) > 0 then return end
  local all = {}
  for i, walker in ipairs(self.pack.walkers) do
    self.engine.Roamer.init(session, walker.choice)
    all[i] = session.roamer
    all[i].region = self.region
  end
  self:choose(session, all)
end

-- `work`, which the engine does for one, done for each.
function RoamingPack:each(session, all, mapId, work)
  for _, one in ipairs(all) do
    session.roamer = one
    work()
  end
  self:choose(session, all, mapId)
end

function RoamingPack:markGone(one)
  for _, walker in ipairs(self.pack.walkers) do
    if self:speciesOf(walker) == tonumber(one.species) then self.flags.set(walker.gone) end
  end
end

-- Who was caught, here or in another region, is gone.
function RoamingPack:settle(session, mapId)
  local all = self:all(session)
  if #all == 0 then return end
  for _, one in ipairs(all) do
    self.one:stop(session, one)
    if not isLoose(one) then self:markGone(one) end
  end
  self:choose(session, all, mapId)
end

function RoamingPack:speciesOf(walker)
  return self.engine.Constants.of(self.engine.GameVersion.get()).species.byName[walker.species]
end

-- After src/RegionRoamers.lua's.
function RoamingPack:install()
  local roamer = self.engine.Roamer
  local move, continue, ended = roamer.move, roamer.onContinue, roamer.onBattleEnd
  self.roamers:onEnter(function(session, id, mapId)
    if id ~= self.region then return end
    self:release(session)
    self:settle(session, mapId)
  end)
  function roamer.move(session, reason, mapId)
    if not self:isMine(session.roamer) then return move(session, reason, mapId) end
    self:each(session, self:all(session), mapId, function() move(session, reason, mapId) end)
  end
  function roamer.onContinue(session, mapId)
    continue(session, mapId)
    if not (session and self:isMine(session.roamer)) then return end
    local all, first = self:all(session), session.roamer
    self:each(session, all, mapId, function()
      if session.roamer ~= first then continue(session, mapId) end
    end)
  end
  function roamer.onBattleEnd(session, ...)
    local one = session and session.roamer
    ended(session, ...)
    if not self:isMine(one) then return end
    one.met = true
    self:settle(session, self.engine.Map.current)
  end
end

-- For TODAY (src/TodayBeasts.lua): each one's name, whether it is loose, and
-- the number of its route once it was met.
function RoamingPack:news()
  local out = {}
  for _, walker in ipairs(self.pack.walkers) do
    for _, one in ipairs(self:all()) do
      if self:speciesOf(walker) == tonumber(one.species) then
        out[#out + 1] = { name = walker.name, loose = isLoose(one),
          route = one.met and type(one.map) == "string" and one.map:match("(%d+)$") or nil }
      end
    end
  end
  return out
end

return RoamingPack
