-- Sounds of our own, that no game has: files made by tools/sounds.py, which
-- the engine keeps by name.  A script only knows a sound by its number, so
-- each of these is played by a special of its own.
local OwnSounds = {}
OwnSounds.__index = OwnSounds

-- By the name that the step `sound` says (src/OwnScripts.lua), that of the
-- special.
OwnSounds.STEPS = { ALARM = "alarmSounds" }
OwnSounds.NAMES = { "alarmSounds" }

local IDS = { alarmSounds = "SE_ADV_ALARM" }
local FILES = { SE_ADV_ALARM = "art/sounds/alarm.ogg" }

-- `content`: the engine's, for mods; `folder`: where the mod is.
function OwnSounds.register(content, folder)
  for id, file in pairs(FILES) do content.sfx:register(id, { file = folder .. "/" .. file }) end
end

function OwnSounds.new(engine) return setmetatable({ engine = engine }, OwnSounds) end

function OwnSounds:handlers()
  local out = {}
  for name, id in pairs(IDS) do
    out[name] = function()
      self.engine.Audio.playSe(id)
      return false
    end
  end
  return out
end

return OwnSounds
