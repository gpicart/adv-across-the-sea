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

local function rowOf(rematches, person, icon, hint)
  return { name = rematches:nameOf(person), icon = icon, status = person.place, hint = hint, done = false }
end

-- Everyone who wants a battle and where they are, who waits already first.
local function rowsOf(rematches, today)
  local out = {}
  for _, person in ipairs(today.waiting) do
    out[#out + 1] = rowOf(rematches, person, "ball", "Waits there, with a hand up.")
  end
  for _, person in ipairs(today.asking) do
    out[#out + 1] = rowOf(rematches, person, "phone", "Call first, and they'll wait there.")
  end
  return out
end

-- `region`: its id; `rematches`: its trainers.
function TodayRematches.addTo(book, region, rematches)
  book:add({ region = region, name = "REMATCHES", icon = "ball", hint = "Some trainers want one each day.",
    known = function() return rematches:canAny() end,
    state = function()
      local today = rematches:ofToday()
      local state = statusOf(today)
      state.hint = hintOf(rematches, today)
      if state.hint then state.rows = function() return rowsOf(rematches, today) end end
      return state
    end })
end

return TodayRematches
