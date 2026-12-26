-- The wild POKéMON that a script brings out in their other colours: the
-- step `wild` with `shiny` (src/OwnScripts.lua) calls this special right
-- before the battle.
local bit = require("bit")

local OddWilds = {}
OddWilds.__index = OddWilds

OddWilds.NAMES = { "shinyWild" }

local HALF, GROUPS = 65536, 8

function OddWilds.new(engine) return setmetatable({ engine = engine }, OddWilds) end

-- A number of somebody whom the two halves of the player's would call shiny:
-- the four of them, one against another, stay under 8.
function OddWilds.personality(trainer, secret, random)
  local low = random(0, HALF - 1)
  local high = bit.bxor(bit.bxor(trainer % HALF, secret % HALF), bit.bxor(low, random(0, GROUPS - 1)))
  return high * HALF + low
end

function OddWilds:handlers()
  return { shinyWild = function()
    local pending, session = self.engine.Encounters._pendingWild, self.engine.Runtime.getSession()
    if not pending then return false end
    local id = tonumber(session.trainerId) or 0
    pending.personality = OddWilds.personality(id, self.engine.Pokemon.playerSecretId(session), math.random)
    return false
  end }
end

return OddWilds
