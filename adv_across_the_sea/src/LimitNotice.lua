-- FRESH START, told: the limit of a region on arriving, however it was, when a
-- badge raises it and when its League ends it, these two with a jingle.  With
-- somebody locked it offers the BOXES, so that nobody has to walk without a
-- team.  What was said last is kept in the save.
local LimitNotice = {}
LimitNotice.__index = LimitNotice

local TOLD, FREE = "limitTold", "free"
local LEADERS = 8
-- Emerald's for a SYMBOL: neither the BADGE's nor the TM's, which have just
-- sounded.
local JINGLE = "MUS_OBTAIN_SYMBOL"
local EVERY = 20 -- steps of the game from one look to the next
LimitNotice.WORDS = {
  arrives = "The maximum level in %s is %d.\nPOKéMON over it can't battle here.",
  byBadge = "Nobody gains levels past it. Each\nBADGE you win here raises it.",
  byLeague = "Nobody gains levels past it. Winning\nthe LEAGUE here ends it.",
  rises = "The maximum level in %s\nis %d now.",
  ends = "You are the CHAMPION of %s:\nit has no maximum level now.",
  one = "One in your team is over it and\ncan't battle.",
  some = "%d in your team are over it and\ncan't battle.",
  all = "Nobody in your team can battle here!\nThe maximum level is %d.\\p"
    .. "Until you change your team, no\nTRAINER will stop you.",
  captain = "The maximum level in %s is %d.\nPOKéMON over it can't battle there.",
  allThere = "Your whole team is within it.",
  oneOver = "One in your team is over it. It can\ntravel with you, but not battle.",
  someOver = "%d in your team are over it. They\ncan travel with you, but not battle.",
  noneThere = "Nobody in your team could battle!\nBring POKéMON of a lower level.",
  ask = "Open the BOXES to change your team?",
}
local WORDS = LimitNotice.WORDS

function LimitNotice.new(engine, limit, save)
  return setmetatable({ engine = engine, limit = limit, save = save, steps = 0 }, LimitNotice)
end

function LimitNotice:team() return self.engine.Runtime.getSession().party end

-- The limit's own words: there is a new one, `level`, and `told` is
-- "region:level" of the last that was said.  And whether it lets more levels in.
function LimitNotice.news(region, level, told)
  local place, before = (told or ""):match("^(.-):(.*)$")
  if not level then
    if place ~= region.id or before == FREE then return nil, false end
    return WORDS.ends:format(region.name), true
  end
  local isHigher = place == region.id and (tonumber(before) or level) < level
  if isHigher then return WORDS.rises:format(region.name, level), true end
  local untilWhen = region.badges() < LEADERS and WORDS.byBadge or WORDS.byLeague
  return WORDS.arrives:format(region.name, level) .. "\\p" .. untilWhen, false
end

-- How many of a team are over a level.
function LimitNotice:over(team, level)
  local count = self.limit:countLocked(team, level)
  if self.limit:leavesNobody(team, level) then return WORDS.noneThere end
  if count == 0 then return WORDS.allThere end
  return count == 1 and WORDS.oneOver or WORDS.someOver:format(count)
end

-- The captain's, before sailing to a region; nil when it has no limit.
function LimitNotice:foretell(region)
  local level, team = self.limit:of(region), self:team()
  if not level then return nil end
  return WORDS.captain:format(region.name, level) .. "\\p" .. self:over(team, level)
end

-- Who is locked, or nil.
function LimitNotice:locked()
  local team = self:team()
  local count = self.limit:countLocked(team)
  if count == 0 then return nil end
  if self.limit:leavesNobody(team) then return WORDS.all:format(self.limit:now()) end
  return count == 1 and WORDS.one or WORDS.some:format(count)
end

-- What there is to say now, or nil, and whether with the jingle.
function LimitNotice:due()
  local level, region = self.limit:now(), self.limit:region()
  local told = self.save:get(TOLD, nil)
  if not level and not (self.limit.isOn() and region.league()) then
    if told then self.save:set(TOLD, nil) end -- turned off: on again, it is news
    return nil
  end
  local key = region.id .. ":" .. (level or FREE)
  local isNew, isAlone = told ~= key, self.limit:leavesNobody(self:team())
  local isLeftAlone = isAlone and not self.wasAlone
  self.wasAlone = isAlone
  if not isNew then return isLeftAlone and self:locked() or nil end
  self.save:set(TOLD, key)
  local news, isUnlocked = LimitNotice.news(region, level, told)
  local locked = self:locked()
  return news and locked and news .. "\\p" .. locked or news, isUnlocked
end

function LimitNotice:answer(isYes, done)
  local engine = self.engine
  engine.Message.closeStay()
  if not isYes then return done() end
  engine.BoxStorage.show({ session = engine.Runtime.getSession(), subMode = "move", onClose = done })
end

-- An event of the step, so that nobody walks meanwhile.
function LimitNotice:event(words, hasJingle)
  local message, finish, hasSaid, isAsked = self.engine.Message, nil, false, false
  local asks = self:locked() ~= nil
  return {
    type = "region_limit",
    run = function(done)
      finish = done
      if hasJingle then self.engine.Audio.playFanfare(JINGLE) end
      message.show(words, { done = asks and function()
        hasSaid = true
        message.showStay(WORDS.ask)
      end or done })
    end,
    tick = function()
      if not hasSaid or isAsked or not message.isWaiting() then return end
      isAsked = true
      self.engine.Choice.yesNo(function(isYes) self:answer(isYes, finish) end)
    end,
  }
end

-- Only while the player could walk or save.
function LimitNotice:tick(game)
  self.steps = self.steps + 1
  if self.steps % EVERY ~= 0 or not game:quickSaveAllowed() or self.engine.StepEvents.busy() then return end
  local words, hasJingle = self:due()
  if words then self.engine.StepEvents.queueEvent(self:event(words, hasJingle)) end
end

function LimitNotice:install(hooks)
  hooks:wrap("input.step", function(next, game, ...)
    local result = next(game, ...)
    self:tick(game)
    return result
  end)
end

return LimitNotice
