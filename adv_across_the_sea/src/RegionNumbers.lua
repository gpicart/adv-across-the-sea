-- A region's numbers in Emerald: the one place that says where each kind
-- goes.  Two regions never write over each other's, and what both games call
-- the same but count differently (songs, ways of moving) is found by name.
local RegionNumbers = {}
RegionNumbers.__index = RegionNumbers

-- Below the first ones a map forgets them when it is left; the last ones are
-- kept nowhere.  Both games use them alike.
local FIRST_FLAG, LAST_FLAG = 0x20, 0x1FFF
local FIRST_VAR, LAST_VAR = 0x4020, 0x7FFF
local FIRST_VARIABLE = 0x4000 -- from here on an operand names a variable

-- By the region's moved number, Emerald's own.  A pair of names is what each
-- game calls the same thing.
local function shared(names, from, to, offset)
  local out = {}
  for _, name in ipairs(names) do
    local pair = type(name) == "table" and name or { name, name }
    out[assert(from.byName[pair[1]], pair[1]) + offset] = assert(to.byName[pair[2]], pair[2])
  end
  return out
end

-- The names of a kind by number, in order: some numbers have several.
local function namesOf(kind)
  local out = {}
  local names = {}
  for name in pairs(kind.byName) do names[#names + 1] = name end
  table.sort(names)
  for _, name in ipairs(names) do
    local id = kind.byName[name]
    out[id] = out[id] or {}
    table.insert(out[id], name)
  end
  return out
end

-- `from` and `to` are the engine's constants of the region's game and of
-- Emerald.
function RegionNumbers.new(region, from, to)
  return setmetatable({
    region = region,
    from = from,
    to = to,
    sharedFlags = shared(region.sharedFlags, from.flags, to.flags, region.flags),
    sharedVars = shared(region.sharedVars, from.vars, to.vars, region.vars),
    songNames = namesOf(from.songs),
    hostSongNames = namesOf(to.songs),
  }, RegionNumbers)
end

function RegionNumbers:flag(id)
  id = tonumber(id)
  if not id or id < FIRST_FLAG or id > LAST_FLAG then return id end
  return id + self.region.flags
end

function RegionNumbers:var(id)
  id = tonumber(id)
  if not id or id < FIRST_VAR or id > LAST_VAR then return id end
  return id + self.region.vars
end

-- The kinds that are only moved.  An operand that names a variable is left.
local function mover(field)
  return function(self, id)
    id = tonumber(id)
    if not id or id >= FIRST_VARIABLE then return id end
    return id + self.region[field]
  end
end
RegionNumbers.trainer = mover("trainers")
RegionNumbers.heal = mover("heals")
RegionNumbers.layout = mover("layouts")
RegionNumbers.list = mover("lists")
RegionNumbers.special = mover("specials")

-- 0xFF is "this map" and 0x7F "the one kept earlier".
function RegionNumbers:group(id)
  id = tonumber(id)
  if not id or id >= 0x7F then return id end
  return id + self.region.mapGroups
end

local function songNamed(self, name)
  local ids = self.to.songs.byName
  return ids[name:gsub("^MUS_", "MUS_RG_")] or ids[self.region.songs[name] or name]
end

-- The region's song as Emerald plays it; nil when it has none.
function RegionNumbers:song(id)
  id = tonumber(id)
  if not id or id >= FIRST_VARIABLE then return id end
  for _, name in ipairs(self.songNames[id] or {}) do
    local song = songNamed(self, name)
    if song then return song end
  end
end

-- The region's own version of one of Emerald's songs, or the same one.
function RegionNumbers:regional(id)
  local ids = self.to.songs.byName
  for _, name in ipairs(self.hostSongNames[tonumber(id)] or {}) do
    local song = ids[self.region.songs[name]] or ids[name:gsub("^MUS_", "MUS_RG_")]
    if song then return song end
  end
  return id
end

local WANDER = "MOVEMENT_TYPE_WANDER_AROUND"

-- One the region's game has and Emerald lacks walks about at the usual pace.
function RegionNumbers:movement(id)
  local name = self.from.movement.byId["MOVEMENT_TYPE_"][tonumber(id)]
  if not name then return id end
  return self.to:id("movement", name) or self.to:id("movement", WANDER)
end

function RegionNumbers:effect(id)
  local name = self.from.field_effects.byId["FLDEFF_"][tonumber(id)]
  return name and self.to.field_effects.byName[name] or id
end

-- A kind of trainer.  Those Emerald has not got keep a number of their own.
function RegionNumbers:trainerClass(id)
  local name = self.from:name("trainer_classes", id, "TRAINER_CLASS_")
  return name and self.to.trainer_classes.byName[name] or id + self.region.classes
end

return RegionNumbers
