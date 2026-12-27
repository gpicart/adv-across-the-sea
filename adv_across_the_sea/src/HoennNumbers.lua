-- The trainers of Hoenn who were beaten before the POKéNAV had Match Call.
-- In Emerald one has to talk to each of them again to get their number; here
-- they are all added at once, one time in each save, with a single message.
-- From then on the game's own rule is enough: whoever loses gives the number.
local folder = (...):gsub("[^.]+$", "")
local PhoneHoenn = require(folder .. "PhoneHoenn")
local PhoneNumber = require(folder .. "PhoneNumber")

local HoennNumbers = {}
HoennNumbers.__index = HoennNumbers

local KEY = "hoennNumbers" -- in the save: whether it was done
local EVERY = 20 -- steps of the game from one look to the next
HoennNumbers.WORDS = {
  one = "The number of a trainer you beat\nin HOENN is now in the %s!",
  some = "The numbers of %d trainers you beat\nin HOENN are now in the %s!",
}
local WORDS = HoennNumbers.WORDS

-- `isPad()`: whether the calls are in the POKéPAD's PHONE.
function HoennNumbers.new(engine, save, isPad)
  return setmetatable({ engine = engine, save = save, isPad = isPad, steps = 0 }, HoennNumbers)
end

-- Adds those who were beaten, and says how many.  WALLY, the LEADERS and the
-- ELITE FOUR come after the others in the list: the story gives theirs.
function HoennNumbers:add()
  local rematch, session, count = self.engine.Rematch, self.engine.Runtime.getSession(), 0
  for number = 0, rematch.SPECIAL_TRAINER_START - 1 do
    local first, flag = rematch.trainerIds(number)[1], rematch.registeredFlagId(session, number)
    if first and rematch.hasTrainerBeenFought(session, first) and not rematch.flag(session, flag) then
      rematch.setFlag(session, flag, true)
      count = count + 1
    end
  end
  return count
end

function HoennNumbers:words(count)
  local place = self.isPad() and "PHONE" or "POKéNAV"
  return count == 1 and WORDS.one:format(place) or WORDS.some:format(count, place)
end

-- Only while the player could walk or save: the scene that adds Match Call
-- is over by then.
function HoennNumbers:tick(game)
  self.steps = self.steps + 1
  if self.steps % EVERY ~= 0 or not game:quickSaveAllowed() or self.engine.StepEvents.busy() then return end
  if self.save:get(KEY, nil) or not PhoneHoenn.isOn(self.engine) then return end
  self.save:set(KEY, true)
  local count = self:add()
  if count > 0 then PhoneNumber.report(self.engine, self:words(count)) end
end

function HoennNumbers:install(hooks)
  hooks:wrap("input.step", function(next, game, ...)
    local result = next(game, ...)
    self:tick(game)
    return result
  end)
end

return HoennNumbers
