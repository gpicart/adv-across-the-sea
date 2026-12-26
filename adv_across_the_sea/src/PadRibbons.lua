-- The RIBBONS of the POKéMON on the summary: A on INFO opens Emerald's own
-- screen of them, the POKéNAV's, with that POKéMON alone, and leaving it goes
-- back to the summary.  It needs no POKéNAV.
local folder = (...):gsub("[^.]+$", "")
local PadNav = require(folder .. "PadNav")

local PadRibbons = {}
PadRibbons.__index = PadRibbons

local HEADER = 32 -- how far down the POKéNAV's bar is once it has come in

function PadRibbons.new(engine)
  return setmetatable({ engine = engine }, PadRibbons)
end

local function placeIn(mons, mon)
  for place, one in pairs(mons or {}) do
    if one == mon then return place end
  end
end

-- As the POKéNAV says it: its place in the team, or its box and place.
function PadRibbons.placeOf(session, mon)
  local place = placeIn(session.party, mon)
  if place then return { monId = place } end
  for number, box in pairs(session.storage and session.storage.boxes or {}) do
    place = placeIn(type(box) == "table" and box.mons, mon)
    if place then return { boxId = number, monId = place } end
  end
end

-- Not in a battle, whose buttons do not reach another screen, nor for one
-- that is not the player's.
function PadRibbons:canOpen(session, mon)
  if not session or self.engine.Battle.isActive() or self.engine.Ribbons.count(mon) == 0 then return false end
  return PadRibbons.placeOf(session, mon) ~= nil
end

function PadRibbons:open(session, mon)
  local nav, item = self.engine.Pokenav, PadRibbons.placeOf(session, mon)
  local shell = nav.show({ session = session, onClose = function() self.engine.Fade.clear() end })
  item.data = self.engine.Ribbons.count(mon)
  shell.monList = { items = { item }, currIndex = 0, listCount = 1 }
  local setActiveMenu, isOpen = shell.setActiveMenu, false
  -- The first menu it asks for is its main one, and any other is the way out.
  function shell.setActiveMenu(this)
    if isOpen then return false end
    isOpen = true
    this.headerY = HEADER
    PadNav.fadeAllOnce(this)
    self.engine.Kit.playSe("SE_SELECT")
    return setActiveMenu(this, nav.MENU.RIBBONS_SUMMARY_SCREEN)
  end
end

return PadRibbons
