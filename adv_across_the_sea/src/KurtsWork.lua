-- What KURT does with APRICORNS (src/PlaceAzaleaInsides.lua): he takes all the
-- player has of one kind, and has as many BALLS of it the day after.
local folder = (...):gsub("[^.]+$", "")
local Apricorns = require(folder .. "Apricorns")
local KurtBalls = require(folder .. "KurtBalls")
local OwnCalendar = require(folder .. "OwnCalendar")
local OwnScripts = require(folder .. "OwnScripts")

local KurtsWork = {}
KurtsWork.__index = KurtsWork

--   kurtWork     0 nothing to do, 1 the player has APRICORNS, 2 he is at it,
--                3 it is done, and it is told what and how many
--   kurtKinds    the list of those the player has
--   kurtChosen   1 when one of that list was chosen: the texts say which, how
--                many and what comes of it
--   kurtBegins   he takes them
--   kurtDone     they were given
KurtsWork.NAMES = { "kurtWork", "kurtKinds", "kurtChosen", "kurtBegins", "kurtDone" }

local RESULT, STAY = OwnCalendar.RESULT, "CANCEL"
local KINDS = 8 -- how many he makes, and of which kind under it, in one variable
KurtsWork.IDLE, KurtsWork.ASKED, KurtsWork.WORKS, KurtsWork.READY = 0, 1, 2, 3

-- `now()`: the time, as os.time gives it.
function KurtsWork.new(region, engine, now)
  local vars = region.story.vars
  return setmetatable({ engine = engine, now = now or OwnCalendar.now, job = region.vars + vars.KURT_JOB,
    day = region.vars + vars.KURT_DAY, list = region.lists + OwnScripts.MENU }, KurtsWork)
end

local function apricornOf(ball)
  for _, row in ipairs(Apricorns.LIST) do
    if row.id == ball.made then return row end
  end
end

function KurtsWork:get(ctx, var) return self.engine.Flags.getVar(self.engine.Space.store, ctx, var) end
function KurtsWork:set(ctx, var, value) self.engine.Flags.setVar(self.engine.Space.store, ctx, var, value) end
function KurtsWork:has(item) return self.engine.Bag.get(self.engine.Runtime.getSession().bag, item) end

-- The kinds in the bag: { ball, apricorn, count }.
function KurtsWork:kinds()
  local out = {}
  for number, ball in ipairs(KurtBalls.LIST) do
    local apricorn = apricornOf(ball)
    local count = self:has(apricorn.number)
    if count > 0 then out[#out + 1] = { number = number, ball = ball, apricorn = apricorn, count = count } end
  end
  return out
end

-- What he is making: the ball and how many; nil when nothing.
function KurtsWork:making(ctx)
  local job = self:get(ctx, self.job)
  if job > 0 then return KurtBalls.LIST[job % KINDS], math.floor(job / KINDS) end
end

function KurtsWork:state(ctx)
  if self:making(ctx) then
    return self:get(ctx, self.day) == OwnCalendar.today(self.now) and KurtsWork.WORKS or KurtsWork.READY
  end
  return #self:kinds() > 0 and KurtsWork.ASKED or KurtsWork.IDLE
end

-- The texts say what `{STR_VAR_1}` and `{STR_VAR_2}` are.
local function tell(ctx, adapters, words)
  for i, word in ipairs(words) do
    if adapters and adapters.setStringVar then adapters.setStringVar(i, word) end
    ctx.stringVars[i] = word
  end
end

local function amount(count, ball) return ("%d %s%s"):format(count, ball.id, count > 1 and "S" or "") end

function KurtsWork:begin(ctx)
  local kind = self.chosen
  self.engine.Bag.remove(self.engine.Runtime.getSession().bag, kind.apricorn.number, kind.count)
  self:set(ctx, self.job, kind.count * KINDS + kind.number)
  self:set(ctx, self.day, OwnCalendar.today(self.now))
end

function KurtsWork:choose(ctx, adapters)
  self.chosen = self:kinds()[self:get(ctx, RESULT) + 1]
  if self.chosen then tell(ctx, adapters, { self.chosen.apricorn.id, amount(self.chosen.count, self.chosen.ball) }) end
  self:set(ctx, RESULT, self.chosen and 1 or 0)
end

function KurtsWork:offerList()
  local labels = {}
  for i, kind in ipairs(self:kinds()) do labels[i] = kind.apricorn.id end
  labels[#labels + 1] = STAY
  self.engine.Multichoice.LISTS[self.list] = { labels = labels }
end

function KurtsWork:handlers()
  return {
    kurtWork = function(ctx, adapters)
      local ball, count = self:making(ctx)
      if ball then
        tell(ctx, adapters, { amount(count, ball) })
        self:set(ctx, OwnScripts.GIFT, ball.number)
        self:set(ctx, OwnScripts.GIFTS, count)
      end
      self:set(ctx, RESULT, self:state(ctx))
      return false
    end,
    kurtKinds = function() self:offerList() return false end,
    kurtChosen = function(ctx, adapters) self:choose(ctx, adapters) return false end,
    kurtBegins = function(ctx) self:begin(ctx) return false end,
    kurtDone = function(ctx) self:set(ctx, self.job, 0) return false end,
  }
end

return KurtsWork
