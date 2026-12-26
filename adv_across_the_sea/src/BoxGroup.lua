-- Several POKéMON of the BOXES moved at once: the ones marked, and where each
-- one goes.  They stay in their places until all of them have a new one, so
-- nothing is lost on the way.
local BoxGroup = {}
BoxGroup.__index = BoxGroup

local SLOTS = 30

function BoxGroup.new() return setmetatable({ marked = {}, isCarried = false }, BoxGroup) end

function BoxGroup:indexOf(box, slot)
  for index, place in ipairs(self.marked) do
    if place.box == box and place.slot == slot then return index end
  end
end

-- One more, or one less.
function BoxGroup:toggle(box, slot)
  local index = self:indexOf(box, slot)
  if index then return table.remove(self.marked, index) end
  self.marked[#self.marked + 1] = { box = box, slot = slot }
end

-- The places of a box for them, from `slot` on and round to its start; nil
-- when they do not fit.  Their own are free.
function BoxGroup:places(boxes, box, slot)
  local out = {}
  for step = 0, SLOTS - 1 do
    if #out == #self.marked then break end
    local place = (slot - 1 + step) % SLOTS + 1
    if not boxes[box].mons[place] or self:indexOf(box, place) then out[#out + 1] = place end
  end
  return #out == #self.marked and out or nil
end

-- The POKéMON marked, in the order they were.
function BoxGroup:mons(boxes)
  local out = {}
  for index, place in ipairs(self.marked) do out[index] = boxes[place.box].mons[place.slot] end
  return out
end

-- Whether they fitted.
function BoxGroup:put(boxes, box, slot)
  local places = self:places(boxes, box, slot)
  if not places then return false end
  local mons = self:mons(boxes)
  for _, place in ipairs(self.marked) do boxes[place.box].mons[place.slot] = nil end
  for index, mon in ipairs(mons) do boxes[box].mons[places[index]] = mon end
  return true
end

return BoxGroup
