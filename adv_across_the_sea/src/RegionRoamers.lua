-- The Pokemon that walk from route to route.  The engine keeps one, and
-- moves it along Emerald's routes: Hoenn's LATIAS or LATIOS and Kanto's beast
-- would take each other's place.  Here each region has its own.  The engine
-- is given the one of the region the player is in, with that region's routes;
-- the others stay where they are, in the mod's part of the save.
--
-- Whose one is, its species says (`roamers` in Regions.lua), or a mark of its
-- own, `region`: Johto has two of the three that Kanto's may be
-- (src/RoamingPack.lua).
local RegionRoamers = {}
RegionRoamers.__index = RegionRoamers

local PARKED = "roamers"
local ROUTES = "roamer/locations.lua"

local function copy(from)
  local out = {}
  for key, value in pairs(from or {}) do out[key] = value end
  return out
end

-- FireRed's own rules, but for its mistake of forgetting most of what the
-- beast was born with (pokefirered/src/pokemon.c:3660), which Emerald mended.
local function rulesOf(row, engine)
  local rules = copy(engine.BattleProfile.DEFAULTS.roamer)
  rules.truncateIvs = nil
  rules.level = row.level or rules.level
  engine.Roamer._locations[rules] = row.routes or row.import:table(ROUTES).sets
  return rules
end

-- `rows` are main.lua's, or for a region that is read from no game its
-- `routes` and `level` (src/JohtoRoamers.lua); `host` is the id of Emerald's own region; `save` is
-- the mod's own values in the save, with get and set.
function RegionRoamers.new(engine, rows, host, save)
  local self = setmetatable({ engine = engine, rows = rows, host = host, save = save, owners = {}, rules = {},
    entered = {} },
    RegionRoamers)
  for _, row in ipairs(rows) do
    local id = row.region.id
    self.rules[id] = rulesOf(row, engine)
    for _, name in ipairs(row.numbers and row.region.roamers or {}) do
      self.owners[assert(row.numbers.from.species.byName[name], name)] = id
    end
  end
  return self
end

function RegionRoamers:ownerOf(roamer)
  return roamer.region or self.owners[tonumber(roamer.species)] or self.host
end

function RegionRoamers:regionOf(mapId)
  for _, row in ipairs(self.rows) do
    if row.owns(mapId) then return row.region.id end
  end
  return self.host
end

-- The one of a region, wherever the player is; nil when none was let loose.
function RegionRoamers:of(id)
  local session = self.engine.Runtime.getSession()
  local current = session and session.roamer
  if type(current) == "table" and self:ownerOf(current) == id then return current end
  return (self.save:get(PARKED) or {})[id]
end

-- The engine reads the rules among those of battles: while the player is in
-- a region they are the region's, on a copy made once.
function RegionRoamers:wrapRules(profile)
  local own, copies = profile.get, setmetatable({}, { __mode = "k" })
  function profile.get(...)
    local found, rules = own(...), self.rules[self.current]
    if not rules then return found end
    copies[found] = copies[found] or {}
    local made = copies[found]
    if not made[self.current] then
      made[self.current] = copy(found)
      made[self.current].roamer = rules
    end
    return made[self.current]
  end
end

-- `heard(session, id, mapId)`: each time the player comes to a map of a region.
function RegionRoamers:onEnter(heard) self.entered[#self.entered + 1] = heard end

function RegionRoamers:swap(session, id)
  local current = session.roamer
  if type(current) == "table" and self:ownerOf(current) == id then return end
  local parked = copy(self.save:get(PARKED))
  if type(current) == "table" then parked[self:ownerOf(current)] = current end
  session.roamer, parked[id] = parked[id], nil
  self.save:set(PARKED, parked)
end

-- The engine gets the one of the map's region.
function RegionRoamers:enter(session, mapId)
  local id = self:regionOf(mapId)
  self.current = id
  self:swap(session, id)
  for _, heard in ipairs(self.entered) do heard(session, id, mapId) end
end

-- The save as it is written: Emerald alone finds its own one there.  `save`
-- itself is left as it was.
function RegionRoamers:pack(modId, save)
  local current = save.roamer
  if type(current) ~= "table" or self:ownerOf(current) == self.host then return save end
  local out = copy(save)
  out.modData = copy(save.modData)
  local own = copy(out.modData[modId])
  local parked = copy(own[PARKED])
  out.roamer, parked[self.host] = parked[self.host], nil
  parked[self:ownerOf(current)] = current
  own[PARKED], out.modData[modId] = parked, own
  return out
end

function RegionRoamers:install(modId)
  local map, roamer, saveData = self.engine.Map, self.engine.Roamer, self.engine.SaveData
  self:wrapRules(self.engine.BattleProfile)
  local load, continue, write = map.load, roamer.onContinue, saveData.save
  function map.load(mod, game, mapId, opts)
    local session = self.engine.Runtime.getSession()
    if session and type(mapId) == "string" then self:enter(session, mapId) end
    return load(mod, game, mapId, opts)
  end
  function roamer.onContinue(session, mapId)
    if session and type(mapId) == "string" then self:enter(session, mapId) end
    return continue(session, mapId)
  end
  function saveData.save(save, ...)
    return write(self:pack(modId, save), ...)
  end
end

return RegionRoamers
