-- The clerks of a house who come from another mod: Advance Items, Movesets and
-- Learning each lend the script of their person (docs/dev/pack-plan.md of
-- gpicart/adv-moves).  Without the mod, or with its option off, they are not
-- there; and who has nothing to offer yet says how many badges are missing.
local LentClerks = {}
LentClerks.__index = LentClerks

local KEY = "homes:lent:"

-- `engine`: Space and TextIR; `find(id)`: another mod, if it is in.
function LentClerks.new(engine, find)
  return setmetatable({ engine = engine, find = find }, LentClerks)
end

-- What their mod says of a clerk; nothing when nobody can come.
function LentClerks:service(clerk)
  local mod = self.find(clerk.lent.mod)
  local service = type(mod) == "table" and mod.exports and mod.exports[clerk.lent.as]
  if service and service.isOn() then return service end
end

function LentClerks:canCome(clerk) return not clerk.lent or self:service(clerk) ~= nil end

function LentClerks.count(badges) return badges == 1 and "1 BADGE" or badges .. " BADGES" end

function LentClerks:wait(clerk, badges)
  local bundle, key = self.engine.Space.bundle, KEY .. clerk.id
  bundle.text[key] = self.engine.TextIR.fromAscii(clerk.lent.waits:format(LentClerks.count(badges)))
  rawset(bundle.scripts, key, { { op = "lock" }, { op = "faceplayer" }, { op = "message", key }, { op = "waitmessage" },
    { op = "waitbuttonpress" }, { op = "release" }, { op = "end" } })
  return key
end

-- The key of what they do today, in a house of the map `mapId`.
function LentClerks:script(clerk, mapId)
  local service = self:service(clerk)
  local missing = service.missing(mapId)
  return missing > 0 and self:wait(clerk, missing) or service.script()
end

return LentClerks
