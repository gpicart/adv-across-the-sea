-- REPEL AGAIN: after a REPEL's effect wears off, YES or NO to use another
-- one.  It is one more event of the step, after the engine's own message.
local RepelAgain = {}
RepelAgain.__index = RepelAgain

RepelAgain.KINDS = { 86, 83, 84 } -- REPEL, SUPER REPEL and MAX REPEL
local LAST_USED = "repelKind"

-- `isOn()`: the option.  `save` remembers the kind used last.
function RepelAgain.new(engine, save, isOn)
  return setmetatable({ engine = engine, save = save, isOn = isOn }, RepelAgain)
end

-- The one it offers: the kind used last or, with none left, the weakest.
function RepelAgain:kind(bag)
  local has = self.engine.Bag.has
  local last = self.save:get(LAST_USED, nil)
  if last and has(bag, last, 1) then return last end
  for _, item in ipairs(RepelAgain.KINDS) do
    if has(bag, item, 1) then return item end
  end
end

-- What the player answered; `done` lets them walk again.
function RepelAgain:answer(isYes, item, done)
  local engine = self.engine
  engine.Message.closeStay()
  if not isYes then return done() end
  local session = engine.Runtime.getSession()
  local _, _, words = engine.ItemUse.useField(session, session.bag, item)
  engine.Message.show(words, { done = done })
end

-- YES and NO come up beside the question once it is written.
function RepelAgain:question(item)
  local engine, finish, isAsked = self.engine, nil, false
  return {
    type = "repel_again",
    run = function(done)
      finish = done
      engine.Message.showStay(("Use another %s?"):format(engine.ItemsData.displayName(item)))
    end,
    tick = function()
      if isAsked or not engine.Message.isWaiting() then return end
      isAsked = true
      engine.Choice.yesNo(function(isYes) self:answer(isYes, item, finish) end)
    end,
  }
end

function RepelAgain:rememberKind()
  local ItemUse = self.engine.ItemUse
  local useField = ItemUse.useField
  function ItemUse.useField(session, bag, item, ...)
    local ok, kind, words = useField(session, bag, item, ...)
    if ok and kind == "repel" then self.save:set(LAST_USED, self.engine.ItemsData.toNumericId(item) or item) end
    return ok, kind, words
  end
end

function RepelAgain:install()
  local StepEvents = self.engine.StepEvents
  local onRepelStep = StepEvents.onRepelStep
  function StepEvents.onRepelStep(session, ...)
    local isOver = onRepelStep(session, ...)
    local item = isOver and self.isOn() and self:kind(session.bag)
    if item then StepEvents.queueEvent(self:question(item)) end
    return isOver
  end
  self:rememberKind()
end

return RepelAgain
