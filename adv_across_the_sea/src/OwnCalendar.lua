-- What a region written here asks that the game has no words for: the day of
-- the week, whether a tree has grown its fruit again, and how fond the first
-- POKéMON is of the player, up to 255.  Scripts call them as specials
-- (src/OwnScripts.lua, `ifDay`, `fruit` and `ifFond`).
local OwnCalendar = {}

OwnCalendar.RESULT = 0x800D
local RESULT, TREE = OwnCalendar.RESULT, 0x8004
local FIRST = 900 -- after the specials of the region's battles
OwnCalendar.NAMES = { "weekday", "treeRipe", "treePicked", "fondness" }

-- Days counted from the first of a year, never 0: a tree nobody has touched
-- says 0.
function OwnCalendar.today(now) return os.date("*t", now()).yday + os.date("*t", now()).year % 30 * 400 + 1 end
local today = OwnCalendar.today

-- `now()`: the time, as os.time gives it.
function OwnCalendar.handlers(region, engine, now)
  local function set(ctx, value) engine.Flags.setVar(engine.Space.store, ctx, RESULT, value) end
  local function treeOf(ctx) return region.vars + engine.Flags.getVar(engine.Space.store, ctx, TREE) end
  return {
    weekday = function(ctx) set(ctx, os.date("*t", now()).wday) return false end,
    treeRipe = function(ctx)
      set(ctx, engine.Flags.getVar(engine.Space.store, ctx, treeOf(ctx)) ~= today(now) and 1 or 0)
      return false
    end,
    treePicked = function(ctx)
      engine.Flags.setVar(engine.Space.store, ctx, treeOf(ctx), today(now))
      return false
    end,
    fondness = function(ctx)
      local first = engine.Runtime.getSession().party[1]
      set(ctx, first and (first.friendship or first.happiness) or 0)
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
  add(OwnCalendar.NAMES, OwnCalendar.handlers(region, engine, now or os.time))
  for _, other in ipairs(others or {}) do add(other.NAMES, other:handlers()) end
  return out
end

return OwnCalendar
