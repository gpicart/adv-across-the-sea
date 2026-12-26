-- What the buttons do in the POKéPAD's BOXES, by what is being done.
local PadBoxKeys = {}

local BACK, BOX = { "B", "Back" }, { "L R", "Box" }
local CHOOSE = { { "A", "Choose" }, BACK }

-- `seen`: { mode, isMon, onTitle, onParty, isHolding, isCarrying, isMarking,
-- hasItem, isItems, lifted, isDeposit }.
function PadBoxKeys.of(seen)
  if seen.mode == "pick_box" then
    return { { "A", seen.isDeposit and "Store" or "Go" }, { "<>", "Box" }, BACK }
  end
  if seen.mode ~= "browse" and seen.mode ~= "party_drawer" then return CHOOSE end
  if seen.isCarrying then return { { "A", "Put them" }, BOX, { "B", "Leave them" } } end
  if seen.isMarking then return { { "A", "Mark" }, { "START", "Take them" }, BACK } end
  if seen.lifted then return { { "A", "Give it" }, BOX, { "B", "Leave it" } } end
  if seen.onTitle then return { { "A", "Open" }, { "<>", "Box" }, BACK } end
  if seen.onParty then return { { "A", "Open" }, BACK } end
  if seen.isHolding then
    return { { "A", seen.isMon and "Change" or "Put it" }, seen.mode == "browse" and BOX or nil }
  end
  return PadBoxKeys.plain(seen)
end

-- With nothing in hand.
function PadBoxKeys.plain(seen)
  if not seen.isMon then return { seen.mode == "browse" and BOX or BACK, seen.mode == "browse" and BACK or nil } end
  local out = { { "A", "Choose" } }
  if not seen.isItems then out[2] = { "SELECT", "Move" }
  elseif seen.hasItem then out[2] = { "SELECT", "Move item" } end
  -- The line has room for three as long as these.
  out[#out + 1] = seen.mode == "browse" and not seen.isItems and { "START", "Several" } or BACK
  return out
end

return PadBoxKeys
