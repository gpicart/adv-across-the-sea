-- Somebody gives the player their number: a word of theirs, and then the
-- message that it is in the PHONE, with its fanfare.
local PhoneNumber = {}

local FANFARE = "MUS_REGISTER_MATCH_CALL"

-- The message, which ends the event of `done`.
local function tell(engine, words, done)
  engine.Audio.playFanfare(FANFARE)
  engine.Message.show(words, { done = function()
    engine.Field.unlock()
    done()
  end })
end

-- Once the player can walk.  `keep`, if any, is called when it is told.
function PhoneNumber.announce(engine, name, gives, keep)
  local words = ("%s's number is now in the\nPHONE of the POKéPAD!"):format(name)
  engine.StepEvents.queueEvent({ type = "phone_number", run = function(done)
    engine.Field.lock()
    engine.Message.show(gives, { done = function()
      if keep then keep() end
      tell(engine, words, done)
    end })
  end })
end

-- The message alone, for numbers that nobody gives.
function PhoneNumber.report(engine, words)
  engine.StepEvents.queueEvent({ type = "phone_number", run = function(done)
    engine.Field.lock()
    tell(engine, words, done)
  end })
end

return PhoneNumber
