-- The LAPRAS that comes on FRIDAYS to the lake under Union Cave, once each:
-- what src/PlaceUnionDeep.lua asks and tells about it.
local OwnCalendar = require((...):gsub("[^.]+$", "") .. "OwnCalendar")

local LaprasSong = {}
LaprasSong.__index = LaprasSong

LaprasSong.NAMES = { "laprasSings", "laprasMet" }

local FRIDAY, VAR = 6, "LAPRAS_DAY"

-- `now()`: the time, as os.time gives it.
function LaprasSong.new(region, engine, now)
  return setmetatable({ var = region.vars + region.story.vars[VAR], engine = engine, now = now or OwnCalendar.now },
    LaprasSong)
end

function LaprasSong:isThere(ctx)
  local met = self.engine.Flags.getVar(self.engine.Space.store, ctx, self.var)
  return os.date("*t", self.now()).wday == FRIDAY and met ~= OwnCalendar.today(self.now)
end

function LaprasSong:handlers()
  local function set(ctx, var, value) self.engine.Flags.setVar(self.engine.Space.store, ctx, var, value) end
  return {
    laprasSings = function(ctx) set(ctx, OwnCalendar.RESULT, self:isThere(ctx) and 1 or 0) return false end,
    laprasMet = function(ctx) set(ctx, self.var, OwnCalendar.today(self.now)) return false end,
  }
end

return LaprasSong
