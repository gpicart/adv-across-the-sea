-- DOUBLE MONEY: a trainer who loses pays twice as much, and the battle says
-- that sum.  What PAY DAY gives, and what the player loses, stay the same.
local DoubleMoney = {}

local function double(prize, name, isOn)
  local own = prize[name]
  prize[name] = function(...)
    local amount = own(...)
    return isOn() and amount * 2 or amount
  end
end

-- `prize`: the engine's battle/prize.lua.  `rewardRse` is what a battle under
-- Emerald's rules pays, and `calc` one under FireRed's.
function DoubleMoney.install(prize, isOn)
  double(prize, "rewardRse", isOn)
  double(prize, "calc", isOn)
end

return DoubleMoney
