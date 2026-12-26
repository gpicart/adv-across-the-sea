-- The item a POKéMON holds, handed to another without going through the BAG.
local BoxItems = {}

function BoxItems.of(mon)
  local held = mon and (mon.heldItem or mon.item)
  if held and held ~= 0 and held ~= "" and held ~= "NONE" then return held end
end

local function hold(mon, item) mon.heldItem, mon.item = item, item end

-- Each one holds what the other did, if anything.
function BoxItems.swap(one, other)
  local mine, theirs = BoxItems.of(one), BoxItems.of(other)
  hold(one, theirs)
  hold(other, mine)
end

return BoxItems
