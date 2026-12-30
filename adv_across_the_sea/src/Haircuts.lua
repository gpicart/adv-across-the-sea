-- The salon under Goldenrod City: the two brothers take turns by the day of the
-- week, and once a day the one who is there makes the first POKéMON a little
-- fonder of the player.
local OwnCalendar = require((...):gsub("[^.]+$", "") .. "OwnCalendar")

local Haircuts = {}
Haircuts.__index = Haircuts

Haircuts.NAMES = { "haircutReady", "haircut", "whoseTurn" }
-- The days of the older one and of the younger one, 1 is Sunday.  On Mondays
-- the salon is shut.
Haircuts.DAYS = { { [3] = true, [5] = true, [7] = true }, { [1] = true, [4] = true, [6] = true } }

-- What is done on the way into the tunnel: only the one of that day is there.
Haircuts.ARRIVES = {
  { "set", "OLDER_BARBER_OFF" },
  { "set", "YOUNGER_BARBER_OFF" },
  { "call", "whoseTurn", cases = { { { "clear", "OLDER_BARBER_OFF" } }, { { "clear", "YOUNGER_BARBER_OFF" } } } },
}

local ARGUMENT, MOST = 0x8004, 255
-- What the older one and the younger one give: { chance of 100, fondness, what
-- they say of it }.
local BROTHERS = {
  { { 60, 3, 1 }, { 30, 5, 2 }, { 10, 10, 3 } },
  { { 30, 3, 1 }, { 20, 5, 2 }, { 50, 10, 3 } },
}

-- `now()` and `roll()`, from 0 to 1, as os.time and math.random give them.
function Haircuts.new(region, engine, now, roll)
  return setmetatable({ region = region, engine = engine, now = now or OwnCalendar.now,
    roll = roll or math.random }, Haircuts)
end

function Haircuts:get(ctx, var) return self.engine.Flags.getVar(self.engine.Space.store, ctx, var) end
function Haircuts:set(ctx, var, value) self.engine.Flags.setVar(self.engine.Space.store, ctx, var, value) end

function Haircuts:dayOf(number) return self.region.vars + self.region.story.vars["HAIRCUT_" .. number] end

local function chosen(rows, share)
  local left = share * 100
  for _, row in ipairs(rows) do
    if left < row[1] then return row end
    left = left - row[1]
  end
  return rows[#rows]
end

-- Whether one of the brothers can do it today.
function Haircuts:isReady(ctx, number) return self:get(ctx, self:dayOf(number)) ~= OwnCalendar.today(self.now) end

-- Who is at the salon today: 1 the older one, 2 the younger one, 0 nobody.
function Haircuts:turn()
  local weekday = os.date("*t", self.now()).wday
  for number, days in ipairs(Haircuts.DAYS) do
    if days[weekday] then return number end
  end
  return 0
end

function Haircuts:cut(ctx)
  local number = self:get(ctx, ARGUMENT)
  local row, first = chosen(BROTHERS[number], self.roll()), self.engine.Runtime.getSession().party[1]
  local field = first.friendship and "friendship" or "happiness"
  first[field] = math.min(MOST, (first[field] or 0) + row[2])
  self:set(ctx, self:dayOf(number), OwnCalendar.today(self.now))
  self:set(ctx, OwnCalendar.RESULT, row[3])
end

function Haircuts:handlers()
  return {
    haircutReady = function(ctx)
      self:set(ctx, OwnCalendar.RESULT, self:isReady(ctx, self:get(ctx, ARGUMENT)) and 1 or 0)
      return false
    end,
    haircut = function(ctx)
      self:cut(ctx)
      return false
    end,
    whoseTurn = function(ctx)
      self:set(ctx, OwnCalendar.RESULT, self:turn())
      return false
    end,
  }
end

return Haircuts
