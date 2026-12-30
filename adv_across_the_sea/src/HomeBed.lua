-- The bed of the player's houses: while the screen is dark the team's Balls
-- shine to the song of a POKéMON CENTER (src/BedHeal.lua), and it is healed.
-- src/PlaceCeladonHome.lua has what is asked.
local BedHeal = require((...):gsub("[^.]+$", "") .. "BedHeal")

local HomeBed = { NAMES = { "teamHeals" } }
HomeBed.__index = HomeBed

-- `engine`: Natives, Party, Runtime, and what src/BedHeal.lua needs.
function HomeBed.new(engine) return setmetatable({ engine = engine }, HomeBed) end

function HomeBed:handlers()
  local engine = self.engine
  return { teamHeals = function(ctx)
    local party, isOver = engine.Runtime.getSession().party, false
    engine.Natives.awaitState(ctx, function() return isOver end)
    BedHeal.open(engine, party, function()
      engine.Party.healAll(party)
      isOver = true
    end)
    return false
  end }
end

return HomeBed
