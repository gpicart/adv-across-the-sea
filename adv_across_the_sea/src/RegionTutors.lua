-- The region's people who teach a move.  The first fifteen of FireRed's are
-- Emerald's too; after them come the three moves of Cape Brink, where Emerald
-- has others of its own.  The engine knows them, but not in Emerald.
local RegionTutors = {}

local isAsked = false -- as if the player were in Emerald's own region

-- What `work()` answers with Emerald's numbers, wherever the player is.
function RegionTutors.asEmerald(work)
  isAsked = true
  local answer = work()
  isAsked = false
  return answer
end

-- `learn`: the engine's MoveLearn.  `here()`: whether the player is there.
function RegionTutors.install(learn, here)
  local rows = {}
  for _, row in pairs(learn.CAPE_BRINK) do rows[row.tutor] = row end
  local move, canLearn, count = learn.tutorMove, learn.canLearnTutorMove, learn.tutorMoveCount
  local function rowOf(tutor) return not isAsked and here() and rows[tonumber(tutor)] or nil end

  function learn.tutorMove(tutor)
    local row = rowOf(tutor)
    if row then return row.move end
    return move(tutor)
  end

  function learn.canLearnTutorMove(species, tutor)
    local row = rowOf(tutor)
    if row then return tonumber(species) == row.species end
    return canLearn(species, tutor)
  end

  -- From this number on the first POKéMON is taught, and nobody is asked for.
  function learn.tutorMoveCount()
    if here() then return learn.TUTOR_MOVE_COUNT end
    return count()
  end
end

return RegionTutors
