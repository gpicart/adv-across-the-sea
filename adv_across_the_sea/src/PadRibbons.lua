-- The RIBBONS of the POKéMON on the summary: A on INFO opens them, with that
-- POKéMON alone, on the page CONTESTS has for them (src/PadContests.lua), and
-- leaving it goes back to the summary.  It needs no POKéNAV.
local PadRibbons = {}
PadRibbons.__index = PadRibbons

function PadRibbons.new(engine, contests)
  return setmetatable({ engine = engine, contests = contests }, PadRibbons)
end

local function isIn(mons, mon)
  for _, one in pairs(mons or {}) do
    if one == mon then return true end
  end
  return false
end

-- In the team or in a box.
function PadRibbons.isOwn(session, mon)
  if isIn(session.party, mon) then return true end
  for _, box in pairs(session.storage and session.storage.boxes or {}) do
    if type(box) == "table" and isIn(box.mons, mon) then return true end
  end
  return false
end

-- Not in a battle, whose buttons do not reach another screen, nor for one
-- that is not the player's.
function PadRibbons:canOpen(session, mon)
  if not session or self.engine.Battle.isActive() or self.engine.Ribbons.count(mon) == 0 then return false end
  return PadRibbons.isOwn(session, mon)
end

function PadRibbons:open(session, mon)
  self.engine.Kit.playSe("SE_SELECT")
  self.contests:openRibbons(session, mon)
end

return PadRibbons
