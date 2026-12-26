-- What the scripts of Professor Elm's table (src/PlaceElmsLab.lua) ask: the
-- three on it can be of any region, as in the other two laboratories.
local ElmsTable = {}
ElmsTable.__index = ElmsTable

--   chooseTrio   which trio: the number of one of Starters.TRIOS
--   lookInBall   what is in the ball of a type, by its number: its name is told
--   ownTrio      1 when they are the ones of the region itself
ElmsTable.NAMES = { "chooseTrio", "lookInBall", "ownTrio" }

local RESULT = 0x800D

-- `scenes`: src/StarterScenes.lua.
function ElmsTable.new(region, scenes)
  return setmetatable({ region = region, scenes = scenes }, ElmsTable)
end

function ElmsTable:handlers()
  local id, scenes = self.region.id, self.scenes
  return {
    chooseTrio = scenes:asker(id),
    lookInBall = scenes:ballReader(id),
    ownTrio = function(ctx)
      scenes:setVar(ctx, RESULT, scenes.starters:trio(id).id == self.region.starters.trio and 1 or 0)
      return false
    end,
  }
end

return ElmsTable
