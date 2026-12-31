-- The ODD EGG of Route 34's DAY-CARE: nobody knows which baby is in it, one
-- in seven of them comes out in its other colours, and all know DIZZY PUNCH.
-- The step `egg` with `odd` (src/OwnScripts.lua) calls this special, which
-- says what is in the next one the game's own `giveegg` makes.
local folder = (...):gsub("[^.]+$", "")
local OwnScripts = require(folder .. "OwnScripts")
local PerfectGift = require(folder .. "PerfectGift")

local OddEgg = {}
OddEgg.__index = OddEgg

OddEgg.NAMES = { "oddEgg" }

-- Of 100, as in Crystal: { species, in its usual colours, in the others }.
OddEgg.BABIES = {
  { "PICHU", 8, 1 }, { "CLEFFA", 16, 3 }, { "IGGLYBUFF", 16, 3 }, { "SMOOCHUM", 14, 2 },
  { "MAGBY", 10, 2 }, { "ELEKID", 12, 2 }, { "TYROGUE", 10, 1 },
}
local MOVE = "MOVE_DIZZY_PUNCH"
local HALF = 65536

-- `roll()`: from 0 to 1, as math.random gives it.
function OddEgg.new(engine, roll) return setmetatable({ engine = engine, roll = roll or math.random }, OddEgg) end

function OddEgg:names() return self.engine.Constants.of(self.engine.GameVersion.get()) end

-- The species for a share of 1, and whether it has the other colours.
function OddEgg.baby(share)
  local left = share * 100
  for _, row in ipairs(OddEgg.BABIES) do
    if left < row[2] then return row[1], false end
    left = left - row[2]
    if left < row[3] then return row[1], true end
    left = left - row[3]
  end
  return OddEgg.BABIES[#OddEgg.BABIES][1], false
end

-- The game tells the colours from the personality when it hatches.
function OddEgg:colour(egg)
  local pokemon = self.engine.Pokemon
  local full = tonumber(egg.otId) or 0
  local secret = tonumber(egg.otSecretId) or math.floor(full / HALF)
  egg.personality = PerfectGift.shiny(egg.personality, full, secret)
  egg.nature, egg.gender = pokemon.natureId(egg.personality), pokemon.gender(egg.species, egg.personality)
  egg.ability = pokemon.abilityId(egg.species, egg.personality)
  egg.abilityId = egg.ability
  pokemon.applyStats(egg)
end

function OddEgg:finish(egg, isShiny)
  self.engine.DayCare.teachMove(egg, self:names().moves.byName[MOVE])
  if isShiny then self:colour(egg) end
end

function OddEgg:install()
  local party = self.engine.Party
  local give = party.giveEggToPlayer
  function party.giveEggToPlayer(...)
    local odd, code, egg = self.next, give(...)
    self.next = nil
    if odd and egg then self:finish(egg, odd.isShiny) end
    return code, egg
  end
end

function OddEgg:handlers()
  return { oddEgg = function(ctx)
    local engine = self.engine
    local species, isShiny = OddEgg.baby(self.roll())
    self.next = { isShiny = isShiny }
    engine.Flags.setVar(engine.Space.store, ctx, OwnScripts.GIFT, self:names().species.byName["SPECIES_" .. species])
    return false
  end }
end

return OddEgg
