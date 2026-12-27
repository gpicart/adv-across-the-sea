-- REGION LOCK, told: the limit of a region on arriving, however it was, when a
-- badge raises it and when its League ends it.  With somebody locked it offers
-- the BOXES, so that nobody has to walk without a team.  What was said last is
-- kept in the save.
local LimitNotice = {}
LimitNotice.__index = LimitNotice

local TOLD, FREE = "limitTold", "free"
local EVERY = 20 -- steps of the game from one look to the next
LimitNotice.WORDS = {
  arrives = "In %s, POKéMON over Lv. %d\ncan't battle for now.",
  rises = "In %s, POKéMON up to Lv. %d\ncan battle now.",
  ends = "You are the CHAMPION of %s:\nall your POKéMON can battle here.",
  one = "One of your team is locked.",
  some = "%d of your team are locked.",
  all = "Nobody in your team can battle now!\\pNo TRAINER will stop you.",
  captain = "They have rules in %s: nobody\nover Lv. %d battles for now.",
  allThere = "Your whole team is fine for that.",
  oneOver = "One of yours is over it.\nIt can come, but only to watch.",
  someOver = "%d of yours are over it.\nThey can come, but only to watch.",
  noneThere = "That is your whole team! You will\nneed others there.",
  ask = "Do you want to open the BOXES?",
}
local WORDS = LimitNotice.WORDS

function LimitNotice.new(engine, limit, save)
  return setmetatable({ engine = engine, limit = limit, save = save, steps = 0 }, LimitNotice)
end

function LimitNotice:team() return self.engine.Runtime.getSession().party end

-- The limit's own words: there is a new one, `level`, and `told` is
-- "region:level" of the last that was said.
function LimitNotice.news(region, level, told)
  local place, before = (told or ""):match("^(.-):(.*)$")
  if not level then return place == region.id and before ~= FREE and WORDS.ends:format(region.name) or nil end
  local isHigher = place == region.id and (tonumber(before) or level) < level
  return (isHigher and WORDS.rises or WORDS.arrives):format(region.name, level)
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
  if self.limit:leavesNobody(team) then return WORDS.all end
  return count == 1 and WORDS.one or WORDS.some:format(count)
end

-- What there is to say now, or nil.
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
  if not isNew then return isLeftAlone and WORDS.all or nil end
  self.save:set(TOLD, key)
  local news, locked = LimitNotice.news(region, level, told), self:locked()
  return news and locked and news .. "\\p" .. locked or news
end

function LimitNotice:answer(isYes, done)
  local engine = self.engine
  engine.Message.closeStay()
  if not isYes then return done() end
  engine.BoxStorage.show({ session = engine.Runtime.getSession(), subMode = "move", onClose = done })
end

-- An event of the step, so that nobody walks meanwhile.
function LimitNotice:event(words)
  local message, finish, hasSaid, isAsked = self.engine.Message, nil, false, false
  local asks = self:locked() ~= nil
  return {
    type = "region_limit",
    run = function(done)
      finish = done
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
  local words = self:due()
  if words then self.engine.StepEvents.queueEvent(self:event(words)) end
end

function LimitNotice:install(hooks)
  hooks:wrap("input.step", function(next, game, ...)
    local result = next(game, ...)
    self:tick(game)
    return result
  end)
end

return LimitNotice
