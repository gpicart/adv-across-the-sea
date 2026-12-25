-- A gift that is one of a kind: shiny, and as good as its kind can be.  The
-- game's own `givemon` makes it; this changes the next one it makes.
local PerfectGift = {}
PerfectGift.__index = PerfectGift

local HALF, BEST = 65536, 31
local STATS = { "hp", "atk", "def", "spa", "spd", "spe" }

-- A personality like `personality` that is shiny for a trainer: the lower half,
-- which tells a male from a female, stays.
function PerfectGift.shiny(personality, trainerId, secretId)
  local low = personality % HALF
  local high = bit.bxor(low, bit.bxor(trainerId % HALF, secretId % HALF))
  return bit.bxor(high, math.floor(personality / HALF) % 8) * HALF + low
end

function PerfectGift.new(engine) return setmetatable({ engine = engine, isNext = false }, PerfectGift) end

function PerfectGift:improve(mon)
  local pokemon = self.engine.Pokemon
  local full = tonumber(mon.otId) or 0
  mon.personality = PerfectGift.shiny(mon.personality, full, tonumber(mon.otSecretId) or math.floor(full / HALF))
  mon.nature, mon.gender = pokemon.natureId(mon.personality), pokemon.gender(mon.species, mon.personality)
  mon.ability = pokemon.abilityId(mon.species, mon.personality)
  mon.abilityId = mon.ability
  for _, stat in ipairs(STATS) do mon.ivs[stat] = BEST end
  pokemon.applyStats(mon)
  mon.hp = mon.maxHp
end

-- The next one that a script gives.
function PerfectGift:prepare() self.isNext = true end

function PerfectGift:install()
  local party = self.engine.Party
  local give = party.giveMonToPlayer
  function party.giveMonToPlayer(...)
    local isIt, result = self.isNext, { give(...) }
    self.isNext = false
    if isIt and result[2] then self:improve(result[2]) end
    return unpack(result, 1, table.maxn(result))
  end
end

return PerfectGift
