-- The friend of the house next door, in New Bark Town: Lyra, or Ethan for
-- whoever plays as her.
local folder = (...):gsub("[^.]+$", "")
local OwnCalendar = require(folder .. "OwnCalendar")

local NewBarkFriend = {}
NewBarkFriend.__index = NewBarkFriend

NewBarkFriend.NAMES = { "playsLyra" } -- the special of `ifLyra` (src/OwnScripts.lua)

-- `save`: the mod's own values in the save, where src/Characters.lua keeps
-- who is being played.
function NewBarkFriend.new(engine, save) return setmetatable({ engine = engine, save = save }, NewBarkFriend) end

function NewBarkFriend:playsLyra() return self.save:get("character") == "lyra" end

function NewBarkFriend:name() return self:playsLyra() and "ethan" or "lyra" end

function NewBarkFriend:handlers()
  return {
    playsLyra = function(ctx)
      self.engine.Flags.setVar(self.engine.Space.store, ctx, OwnCalendar.RESULT, self:playsLyra() and 1 or 0)
      return false
    end,
  }
end

return NewBarkFriend
