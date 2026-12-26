-- The trainers of a region who want to fight again, for TODAY
-- (src/TodayBook.lua).  Who they are is src/Rematches.lua's to say, as it does
-- for the PHONE: some wait already, and others say so when they are called.
local TodayRematches = {}

local function statusOf(today)
  local count = #today.waiting + #today.asking
  if count > 0 then return { status = count .. " to fight" } end
  if today.fought then return { status = "Done", done = true } end
  return { status = "Nobody" }
end

local function hintOf(rematches, today)
  local waiting, asking = today.waiting[1], today.asking[1]
  if waiting then return ("%s waits: %s."):format(rematches:nameOf(waiting), waiting.place) end
  return asking and ("Call %s on the PHONE."):format(rematches:nameOf(asking)) or nil
end

-- `region`: its id; `rematches`: its trainers.
function TodayRematches.addTo(book, region, rematches)
  book:add({ region = region, name = "REMATCHES", icon = "ball", hint = "Some trainers want one each day.",
    known = function() return rematches:canAny() end,
    state = function()
      local today = rematches:ofToday()
      local state = statusOf(today)
      state.hint = hintOf(rematches, today)
      return state
    end })
end

return TodayRematches
