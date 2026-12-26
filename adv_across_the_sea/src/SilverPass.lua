-- MT. SILVER, for who won everywhere: the gate of Johto's LEAGUE lets through
-- the CHAMPION of the three regions, and at the top waits RED, or LEAF for
-- whoever plays as him.
local RESULT = require((...):gsub("[^.]+$", "") .. "OwnCalendar").RESULT

local SilverPass = {}
SilverPass.__index = SilverPass

SilverPass.NAMES = { "silverPass", "whoWaits" }
SilverPass.YES, SilverPass.NO = 1, 0
SilverPass.RED, SilverPass.LEAF = 1, 2 -- the answers of `whoWaits`

-- `leagues`: a function for each region, whether its LEAGUE was won; `save`:
-- the mod's own values in the save, where src/Characters.lua keeps who is
-- being played.
function SilverPass.new(engine, leagues, save)
  return setmetatable({ engine = engine, leagues = leagues, save = save }, SilverPass)
end

function SilverPass:answer()
  for _, isWon in ipairs(self.leagues) do
    if not isWon() then return SilverPass.NO end
  end
  return SilverPass.YES
end

-- Who is at the top, by the name of their picture.
function SilverPass:name() return self.save:get("character") == "red" and "leaf" or "red" end

function SilverPass:handlers()
  local function tells(value)
    return function(ctx)
      self.engine.Flags.setVar(self.engine.Space.store, ctx, RESULT, value())
      return false
    end
  end
  return {
    silverPass = tells(function() return self:answer() end),
    whoWaits = tells(function() return self:name() == "red" and SilverPass.RED or SilverPass.LEAF end),
  }
end

return SilverPass
