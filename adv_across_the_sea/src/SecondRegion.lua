-- The second region starts with a team that is far ahead of it.  Advance
-- Scaling mends that, but its options are off in a new game: whoever arrives
-- by boat for the first time gets them on, and is told so by the professor
-- (VoyagePeople.levelsScript).  The player can turn them off again.
local SecondRegion = {}

local MOD = "adv_scaling"
local OPTIONS = { levelScaling = "all", wildScaling = "on" }

-- Turns them on; whether anything changed.  `find` is the mod's own.
function SecondRegion.keepUp(find)
  local scaling = find(MOD)
  local exports = scaling and scaling.exports
  if not (exports and exports.setOption and exports.option) then return false end
  local changed = false
  for key, value in pairs(OPTIONS) do
    if exports.option(key) ~= value then
      exports.setOption(key, value)
      changed = true
    end
  end
  return changed
end

return SecondRegion
