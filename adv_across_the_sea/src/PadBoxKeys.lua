-- What the buttons do in the POKéPAD's BOXES, by what is being done.
local PadBoxKeys = {}

local BACK, BOX = { "B", "Back" }, { "L R", "Box" }
local CHOOSE = { { "A", "Choose" }, BACK }

-- `seen`: { mode, isMon, onTitle, isHolding, isCarrying, isMarking, hasItem,
-- isItems, lifted, isDeposit }.
function PadBoxKeys.of(seen)
  if seen.mode == "pick_box" then
    return { { "A", seen.isDeposit and "Store" or "Go" }, { "<>", "Box" }, BACK }
  end
  if seen.mode == "message" then return {} end
  if seen.mode ~= "browse" and seen.mode ~= "party_drawer" then return CHOOSE end
  if seen.isCarrying then return { { "A", "Put them" }, BOX } end
  if seen.isMarking then return { { "A", "Mark" }, { "START", "Take" } } end
  if seen.lifted then return { { "A", "Give it" }, { "B", "Leave it" } } end
  if seen.onTitle then return { { "A", "Open" }, BOX } end
  if seen.isHolding then return { { "A", seen.isMon and "Change" or "Put it" }, BOX } end
  return PadBoxKeys.plain(seen)
end

-- With nothing in hand.
function PadBoxKeys.plain(seen)
  if not seen.isMon then return { BOX, BACK } end
  if seen.isItems then return { seen.hasItem and { "SELECT", "Move item" } or { "A", "Choose" } } end
  if seen.mode ~= "browse" then return { { "A", "Choose" }, { "SELECT", "Move" } } end
  return { { "SELECT", "Move" }, { "START", "Several" } }
end

return PadBoxKeys
