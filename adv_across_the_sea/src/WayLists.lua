-- The ways of the scenes, as the steps of src/OwnScripts.lua want them: one
-- word for each cell that is walked.
local WayLists = {}

function WayLists.times(count, way)
  local out = {}
  for i = 1, count do out[i] = way end
  return out
end

-- One step of a script out of its first words and lists of ways.
function WayLists.step(first, ...)
  for _, list in ipairs({ ... }) do
    for _, way in ipairs(type(list) == "table" and list or { list }) do first[#first + 1] = way end
  end
  return first
end

-- Up or down from a row to another.
function WayLists.rows(from, to)
  return WayLists.times(math.abs(to - from), to > from and "down" or "up")
end

return WayLists
