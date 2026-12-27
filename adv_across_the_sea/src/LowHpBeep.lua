-- LOW HP BEEP: how long the alarm of the red HP bar lasts.  The engine asks
-- the public hook `battle.low_health_alarm` on every frame of a battle.
local LowHpBeep = {}
LowHpBeep.__index = LowHpBeep

LowHpBeep.SECONDS = 3

-- `length()`: "short", "always" or "off".  `clock()`: the seconds that went by.
function LowHpBeep.new(length, clock)
  return setmetatable({ length = length, clock = clock }, LowHpBeep)
end

-- Whether it sounds now.  It begins again when the bar leaves the red and
-- comes back, and with another POKéMON.
function LowHpBeep:sounds(isRed, mon)
  if not isRed then
    self.since = nil
    return false
  end
  if not self.since or self.mon ~= mon then self.since, self.mon = self.clock(), mon end
  local length = self.length()
  return length == "always" or length == "short" and self.clock() - self.since < LowHpBeep.SECONDS
end

function LowHpBeep:install(hooks)
  hooks:wrap("battle.low_health_alarm", function(next, context)
    local player = context.battle and context.battle.player
    context.on = self:sounds(context.on, player and player.mon)
    return next(context)
  end)
end

return LowHpBeep
