-- Where the POKéMON that run along a region's routes are, for TODAY
-- (src/TodayBook.lua), as the POKéDEX of the Game Boy told of who had been met.
local TodayBeasts = {}

local function rowOf(one)
  local row = { name = one.name, icon = "paw", done = not one.loose }
  if not one.loose then
    row.status, row.hint = "Done", "It doesn't run anymore."
  elseif one.route then
    row.status, row.hint = "Route " .. one.route, "It moves each time you do."
  else
    row.status, row.hint = "Not met yet", "Look in the tall grass of any route."
  end
  return row
end

-- `pack`: src/RoamingPack.lua.
function TodayBeasts.addTo(book, region, pack)
  book:add({ region = region, name = "RUNNING BEASTS", icon = "paw", hint = "They run from route to route.",
    known = function() return #pack:news() > 0 end,
    state = function()
      local rows, loose = {}, 0
      for i, one in ipairs(pack:news()) do
        rows[i] = rowOf(one)
        if one.loose then loose = loose + 1 end
      end
      return { status = loose > 0 and loose .. " loose" or "Done", done = loose == 0,
        rows = function() return rows end }
    end })
end

return TodayBeasts
