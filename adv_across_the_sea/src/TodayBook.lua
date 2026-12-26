-- What there is on a day of the week in the three regions, for the POKéPAD's
-- TODAY (docs/dev/pokepad-plan.md): the events that src/TodayJohto.lua,
-- src/TodayHoenn.lua and other mods add.  Pure Lua.
--
-- An event:
--   region    "kanto", "johto" or "hoenn"
--   name      as it is read on the list
--   hint      where it is, for the bottom line
--   icon      one of src/TodayIcons.lua's; without it, a page
--   days      { [3] = true } for Tuesday (1 is Sunday); without it, every day
--   news      true for what nobody can know before the day comes: it is on
--             today's list only
--   known()   whether the player has been told of it, or has been there;
--             without it, always
--   state()   how it goes today: { status = a word or two, done = whether
--             there is nothing left to do, hint = in place of the other,
--             rows() }, or nil when there is none today.  With rows, A opens
--             a list: each is { name, icon, status, hint, done }
local TodayBook = {}
TodayBook.__index = TodayBook

TodayBook.REGIONS = { "johto", "kanto", "hoenn" }
local WEEK = 7

-- `clock`: weekday(), 1 is Sunday; region(), the id of the player's.
function TodayBook.new(clock)
  return setmetatable({ clock = clock, events = {} }, TodayBook)
end

local function isRegion(id)
  for _, region in ipairs(TodayBook.REGIONS) do
    if region == id then return true end
  end
  return false
end

function TodayBook:add(event)
  assert(type(event) == "table" and type(event.name) == "string", "an event of TODAY needs a name")
  assert(isRegion(event.region), event.name .. ": its region is not one of the three")
  self.events[#self.events + 1] = event
end

local function isOn(event, weekday)
  if event.days and not event.days[weekday] then return false end
  return not event.known or event.known() == true
end

local function rowOf(event, state)
  return { region = event.region, name = event.name, icon = event.icon, status = state.status or "",
    done = state.done == true, rows = state.rows, hint = state.hint or event.hint or "" }
end

-- The row of an event on a day, or nil when it is not on.
local function rowFor(event, weekday, isToday)
  if not isOn(event, weekday) or event.news and not isToday then return nil end
  if not isToday then return rowOf(event, {}) end
  local state = {}
  if event.state then state = event.state() end
  return state and rowOf(event, state)
end

-- The regions, the player's first.
local function ordered(first)
  local out = isRegion(first) and { first } or {}
  for _, region in ipairs(TodayBook.REGIONS) do
    if region ~= first then out[#out + 1] = region end
  end
  return out
end

-- What there is on `weekday`: the player's region first, and in each one what
-- is done at the end.
function TodayBook:list(weekday)
  local groups, out = {}, {}
  for _, region in ipairs(TodayBook.REGIONS) do groups[region] = { [true] = {}, [false] = {} } end
  for _, event in ipairs(self.events) do
    local row = rowFor(event, weekday, weekday == self.clock.weekday())
    if row then table.insert(groups[row.region][row.done], row) end
  end
  for _, region in ipairs(ordered(self.clock.region())) do
    for _, isDone in ipairs({ false, true }) do
      for _, row in ipairs(groups[region][isDone]) do out[#out + 1] = row end
    end
  end
  return out
end

-- The day `by` days after `weekday`, round the week.
function TodayBook.beside(weekday, by) return (weekday - 1 + by) % WEEK + 1 end

return TodayBook
