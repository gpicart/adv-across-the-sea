-- The LUCKY NUMBER SHOW: a number of five digits every Friday, against the ID
-- of each POKéMON the player has, those of the BOXES too, once a week.  The
-- more of the last digits are the same, the better the prize
-- (src/RadioPrizes.lua says what is said of it).
local folder = (...):gsub("[^.]+$", "")
local OwnCalendar = require(folder .. "OwnCalendar")
local RadioDays = require(folder .. "RadioDays")

local LuckyNumber = {}
LuckyNumber.__index = LuckyNumber

LuckyNumber.NAMES = { "luckyOpen", "luckyLook", "luckyDone" }

local SALT = 13

-- `days`: src/RadioDays.lua's.
function LuckyNumber.new(region, engine, days)
  return setmetatable({ region = region, engine = engine, days = days }, LuckyNumber)
end

local function trainerId(session) return (tonumber(session.trainerId or session.playerId) or 0) % 0x10000 end

function LuckyNumber:session() return self.engine.Runtime.getSession() end

-- This week's: from one to 65535, as the IDs are, and another one for each
-- player.
function LuckyNumber:number() return RadioDays.mix(self.days:week(), trainerId(self:session()) + SALT) % 0xFFFF + 1 end

function LuckyNumber:written() return ("%05d"):format(self:number()) end

function LuckyNumber:weekVar() return self.region.vars + self.region.story.vars.LUCKY_WEEK end

function LuckyNumber:isDone()
  return self.engine.Flags.getVar(self.engine.Space.store, nil, self:weekVar()) == self.days:week()
end

-- Everybody the player has, and where: { mon, "in your team" }.
function LuckyNumber:everybody()
  local session, storage, out = self:session(), self.engine.Storage, {}
  for _, mon in ipairs(session.party) do out[#out + 1] = { mon, "in your team" } end
  local boxes = storage.ensure(session).boxes
  for number = 1, storage.TOTAL_BOXES_COUNT do
    for _, mon in pairs(boxes[number] and boxes[number].mons or {}) do out[#out + 1] = { mon, "in a BOX" } end
  end
  return out
end

-- How many of the last digits are the same, whose and where.
function LuckyNumber:best()
  local engine, number, most, found = self.engine, self:number(), 0, nil
  for _, row in ipairs(self:everybody()) do
    local mon = row[1]
    if (tonumber(mon.species) or 0) > 0 and not engine.Pokemon.isEgg(mon) then
      local id = mon.otId or mon.ot_id or trainerId(self:session())
      local same = engine.Lottery.matchingDigits(number, id)
      if same > most then most, found = same, row end
    end
  end
  return most, found
end

function LuckyNumber:handlers()
  local flags, space = self.engine.Flags, self.engine.Space
  local function answer(ctx, value) flags.setVar(space.store, ctx, OwnCalendar.RESULT, value) end
  return {
    luckyOpen = function(ctx)
      ctx.stringVars[1] = self:written()
      answer(ctx, self:isDone() and 0 or 1)
      return false
    end,
    luckyLook = function(ctx)
      local most, found = self:best()
      if found then ctx.stringVars[1], ctx.stringVars[2] = self.engine.Pokemon.displayName(found[1]), found[2] end
      answer(ctx, most)
      return false
    end,
    luckyDone = function(ctx)
      flags.setVar(space.store, ctx, self:weekVar(), self.days:week())
      return false
    end,
  }
end

return LuckyNumber
