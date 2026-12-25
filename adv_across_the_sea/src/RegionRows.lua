-- The regions as other mods ask for them (`exports.regions()`): one row
-- each, Emerald's own too, the one the player is in first.
--
--   id, name       "kanto", "KANTO"; Emerald's is "hoenn"
--   game, family   whose tables it plays by: "firered" or "leafgreen" and
--                  "frlg", "emerald" and "rse"
--   owns(mapId)    whether a map is of the region
--   flag(name), var(name)
--                  the number in the save of what the region's game calls so
--   trainer(id), ownTrainer(id)
--                  a trainer's number here from its number or its name in the
--                  region's game, and back; nil for one of another region
--   trainerClass(name)
--                  a kind of trainer's number here, from its name there; nil
--                  when the region's game has none by that name
--   sprite(id)     a person's or an object's picture, from the number or the
--                  name in the region's game.  Put on the map, it has
--                  `region = id` too
--   badges(), hasBadge(n), setBadge(n, on), league()
--                  what the save being played has: how many badges of the
--                  region, one of them, and whether its League was won
local RegionRows = {}
RegionRows.__index = RegionRows

local BADGES = 8
local FIRST_BADGE, WON = "FLAG_BADGE01_GET", "FLAG_SYS_GAME_CLEAR"

-- `rows` are main.lua's; `host` is Emerald's { id, name }.
function RegionRows.new(engine, rows, host)
  local self = setmetatable({ engine = engine, rows = rows, out = {} }, RegionRows)
  for i, row in ipairs(rows) do self.out[i] = self:regionRow(row) end
  self.host = self:hostRow(host)
  return self
end

local function numberIn(kind, name)
  return tonumber(name) or assert(kind.byName[name], name)
end

-- What the save says of the region, by its own `flag`.
local function addProgress(self, out)
  local flags, space, first = self.engine.Flags, self.engine.Space, out.flag(FIRST_BADGE)
  local function has(id) return flags.getFlag(space.getStore(), nil, id) == true end
  function out.hasBadge(number) return has(first + number - 1) end
  function out.setBadge(number, on) flags.setFlag(space.getStore(), nil, first + number - 1, on ~= false) end
  function out.badges()
    local count = 0
    for number = 1, BADGES do count = count + (out.hasBadge(number) and 1 or 0) end
    return count
  end
  function out.league() return has(out.flag(WON)) end
  return out
end

function RegionRows:regionRow(row)
  local region, numbers = row.region, row.numbers
  local from = numbers.from
  local out = { id = region.id, name = region.name:upper(), game = row.import.game, family = "frlg", owns = row.owns }
  function out.flag(name)
    local id = numbers:flag(numberIn(from.flags, name))
    return numbers.sharedFlags[id] or id
  end
  function out.var(name)
    local id = numbers:var(numberIn(from.vars, name))
    return numbers.sharedVars[id] or id
  end
  function out.trainer(id) return numbers:trainer(numberIn(from.trainers, id)) end
  function out.ownTrainer(id)
    id = (tonumber(id) or 0) - region.trainers
    return from:name("trainers", id) and id or nil
  end
  function out.trainerClass(name)
    local id = from.trainer_classes.byName[name]
    return id and numbers:trainerClass(id)
  end
  function out.sprite(id) return numberIn(from.event_objects, id) + region.sprites end
  return addProgress(self, out)
end

function RegionRows:hostRow(host)
  local to = self.rows[1].numbers.to
  local out = { id = host.id, name = host.name, game = to.game, family = "rse" }
  function out.owns(mapId)
    for _, row in ipairs(self.rows) do
      if row.owns(mapId) then return false end
    end
    return true
  end
  function out.flag(name) return numberIn(to.flags, name) end
  function out.var(name) return numberIn(to.vars, name) end
  function out.trainer(id) return numberIn(to.trainers, id) end
  function out.ownTrainer(id)
    id = tonumber(id)
    for _, row in ipairs(self.rows) do
      if id and id >= row.region.trainers then return nil end
    end
    return id
  end
  function out.trainerClass(name) return to.trainer_classes.byName[name] end
  function out.sprite(id) return numberIn(to.event_objects, id) end
  return addProgress(self, out)
end

-- The rows, the player's region first.
function RegionRows:list()
  local first = self.host
  for i, row in ipairs(self.rows) do
    if row.here() then first = self.out[i] end
  end
  local out = { first }
  if first ~= self.host then out[2] = self.host end
  for _, row in ipairs(self.out) do
    if row ~= first then out[#out + 1] = row end
  end
  return out
end

return RegionRows
