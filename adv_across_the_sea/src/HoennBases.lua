-- Hoenn's SECRET BASES as one house of the player's (docs/dev/house-plan.md):
-- whichever of the 24 is theirs, the clerks they hired and the YARD DOOR are
-- the same, and so is the yard behind it.  In the save all of them are one
-- home; where somebody stands goes with the map it was in.
local folder = (...):gsub("[^.]+$", "")
local HomeClerks = require(folder .. "HomeClerks")

local HoennBases = { HOME = HomeClerks.BASES, YARD = "EM_BASE_YARD" }
HoennBases.__index = HoennBases

local KINDS, EACH = { "RED_CAVE", "BROWN_CAVE", "BLUE_CAVE", "YELLOW_CAVE", "TREE", "SHRUB" }, 4
local IS_BASE = "^" .. HoennBases.HOME .. "_"
local WHOSE, OWN = "VAR_CURRENT_SECRET_BASE", 0
local IS_NEW = "VAR_SECRET_BASE_INITIALIZED"

-- Every one of them, for src/OwnVisits.lua.
function HoennBases.visits()
  local out = {}
  for _, kind in ipairs(KINDS) do
    for number = 1, EACH do
      out[#out + 1] = { id = ("%s_%s%d"):format(HoennBases.HOME, kind, number),
        people = HomeClerks.people(HoennBases.HOME, 0, 0) }
    end
  end
  return out
end

-- `engine`: Map, Rse, Runtime and SecretBase.
function HoennBases.new(engine) return setmetatable({ engine = engine }, HoennBases) end

-- The number of the base that the player is in, theirs or somebody else's.
function HoennBases:whose() return self.engine.Rse.var(WHOSE, self.engine.Runtime.getSession()) end

-- The home a map is: itself, or the one that all the bases are.
function HoennBases.homeOf(map) return map and map:find(IS_BASE) and HoennBases.HOME or map end

function HoennBases:home() return HoennBases.homeOf(self.engine.Map.current) end

-- Whether the base that the player is in, or is going into, is theirs.
function HoennBases:isOwn() return self:whose() == OWN end

-- Whether the player is in their own; those of others are in the save too.
function HoennBases:isHere()
  return self:home() == HoennBases.HOME and self:isOwn()
end

-- The game's scripts for going in tell the base that it is not new; with no
-- such word it is loaded with no PC, which a scene is to bring in.
function HoennBases:keepPc()
  self.engine.Rse.setVar(IS_NEW, 0, self.engine.Runtime.getSession())
end

-- The map of the player's, or nothing when they have none.
function HoennBases:mapId()
  local base, session = self.engine.SecretBase, self.engine.Runtime.getSession()
  local number = base.base(session, OWN).secretBaseId
  return number ~= 0 and base.mapIdForGroup(base.groupOfId(number), session) or nil
end

-- `enter()`: when any of them is entered; `leave()`: when the player packs up.
function HoennBases:install(enter, leave)
  local base = self.engine.SecretBase
  local onMapLoad = base.onMapLoad
  function base.onMapLoad(...)
    local result = onMapLoad(...)
    if self:home() == HoennBases.HOME then enter() end
    return result
  end
  for _, name in ipairs({ "moveOut", "moveOutFromOutside" }) do
    local original = base[name]
    base[name] = function(...)
      leave()
      return original(...)
    end
  end
end

return HoennBases
