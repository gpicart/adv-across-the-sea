-- The salon under Goldenrod City: once a day each of the two brothers makes
-- the first POKéMON a little fonder of the player.
local OwnCalendar = require((...):gsub("[^.]+$", "") .. "OwnCalendar")

local Haircuts = {}
Haircuts.__index = Haircuts

Haircuts.NAMES = { "haircutReady", "haircut" }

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

-- How many of them can.
function Haircuts:left()
  local count = 0
  for number in ipairs(BROTHERS) do
    if self:isReady(nil, number) then count = count + 1 end
  end
  return count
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
  }
end

return Haircuts
