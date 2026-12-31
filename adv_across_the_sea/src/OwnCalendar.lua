-- What a region written here asks that the game has no words for: the day of
-- the week, how fond the first POKéMON is of the player, up to 255, and whether
-- somebody stands on a cell.  Scripts call them as specials (src/OwnScripts.lua,
-- `ifDay`, `ifFond` and `ifAt`).
local OwnCalendar = {}

OwnCalendar.RESULT = 0x800D
local RESULT = OwnCalendar.RESULT
local WHO, COLUMN, ROW = 0x8004, 0x8005, 0x8006 -- what `ifAt` asks about
local FIRST = 900 -- after the specials of the region's battles
OwnCalendar.NAMES = { "weekday", "fondness", "standsAt" }

local clock

-- Whose date it is: `now()` of the day and night mod (gpicart/adv-day), which
-- counts the nights slept to the next day; nil, or nil from it, for the
-- computer's.
function OwnCalendar.follow(now) clock = now end

-- The date and time for what happens once a day, as os.time gives it.
function OwnCalendar.now() return clock and clock() or os.time() end

-- Days counted from the first of a year, never 0: what has not happened yet
-- says 0.
function OwnCalendar.today(now) return os.date("*t", now()).yday + os.date("*t", now()).year % 30 * 400 + 1 end

-- `now()`: the time, as os.time gives it.
function OwnCalendar.handlers(engine, now)
  local function set(ctx, value) engine.Flags.setVar(engine.Space.store, ctx, RESULT, value) end
  return {
    weekday = function(ctx) set(ctx, os.date("*t", now()).wday) return false end,
    fondness = function(ctx)
      local first = engine.Runtime.getSession().party[1]
      set(ctx, first and (first.friendship or first.happiness) or 0)
      return false
    end,
    standsAt = function(ctx)
      local function get(id) return engine.Flags.getVar(engine.Space.store, ctx, id) end
      local person = engine.Objects.find(get(WHO))
      set(ctx, person and person.cellX == get(COLUMN) and person.cellY == get(ROW) and 1 or 0)
      return false
    end,
  }
end

-- Adds them to the engine's; gives their numbers by name.  `others`: a list
-- of what has NAMES and handlers() of its own, as src/BugContest.lua.
function OwnCalendar.install(region, engine, others, now)
  local out, last = {}, region.specials + FIRST
  local function add(names, handlers)
    for _, name in ipairs(names) do
      last = last + 1
      out[name] = last
      engine.Natives.ALLOW["special:" .. last] = handlers[name]
    end
  end
  add(OwnCalendar.NAMES, OwnCalendar.handlers(engine, now or OwnCalendar.now))
  for _, other in ipairs(others or {}) do add(other.NAMES, other:handlers()) end
  return out
end

return OwnCalendar
