-- A region's trainers, after Emerald's in the same list.
local folder = (...):gsub("[^.]+$", "")
local RegionScripts = require(folder .. "RegionScripts")
local RegionKeys = require(folder .. "RegionKeys")

local RegionTrainers = {}

-- pokefirered/include/constants/battle_setup.h: the rival's first battle.
-- Emerald uses the number for something else.
local EARLY_RIVAL = 9

-- `prizeOf(class)`: the money the region's game gives for a kind of trainer.
function RegionTrainers.adapt(region, numbers, trainer, classNames, prizeOf)
  local out = {}
  for key, value in pairs(trainer) do out[key] = value end
  for key, value in pairs(trainer) do
    if RegionKeys.isPlace(value) then out[key] = RegionKeys.tag(region, value) end
  end
  out.dialogs = RegionScripts.events(region, numbers, trainer.dialogs)
  out.class = numbers:trainerClass(trainer.class)
  out.className = trainer.className or classNames[trainer.class]
  out.baseMoney = trainer.baseMoney or prizeOf(trainer.class)
  if tonumber(trainer.pic) then out.pic = trainer.pic + region.sprites end
  return out
end

function RegionTrainers.install(region, numbers, pack, into, prizeOf)
  for id, trainer in pairs(pack.trainers) do
    into[numbers:trainer(id)] = RegionTrainers.adapt(region, numbers, trainer, pack.classNames, prizeOf)
  end
end

-- `opcodes` is the engine's table of Emerald's steps; `running()` the script
-- that is running.
function RegionTrainers.wrapBattleTypes(region, opcodes, running)
  local own = opcodes.trainerBattleType
  function opcodes:trainerBattleType(kind)
    if tonumber(kind) == EARLY_RIVAL and RegionKeys.runs(region, running()) then return "EARLY_RIVAL" end
    return own(self, kind)
  end
end

return RegionTrainers
