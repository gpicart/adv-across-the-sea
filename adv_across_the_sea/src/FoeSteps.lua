-- What the mods do to a trainer's team, where the engine builds it
-- (Trainers.foeFromId).  From gpicart/adv-challenge, src/shared/FoeSteps.lua:
-- the first mod to load wraps the function and the rest leave their step
-- beside it, so that Advance Difficulty picks moves and items for the levels
-- the step "scaling" gave, whichever loads first.
local FoeSteps = {}

FoeSteps.ORDER = { "scaling", "difficulty" }
FoeSteps.FIELD = "_advChallengeFoeSteps"

-- Every step that is there; one that fails leaves the team as it was.
local function run(steps, foe)
  for _, name in ipairs(FoeSteps.ORDER) do
    if steps[name] then
      local ok, err = pcall(steps[name], foe)
      if not ok then print(("[%s] trainer team left as built: %s"):format(name, tostring(err))) end
    end
  end
end

-- `step(foe)` changes a team in place; one put again takes its own place.
function FoeSteps.install(Trainers, name, step)
  local steps = Trainers[FoeSteps.FIELD]
  if not steps then
    steps = {}
    Trainers[FoeSteps.FIELD] = steps
    local original = Trainers.foeFromId
    Trainers.foeFromId = function(trainerId, ...)
      local foe = original(trainerId, ...)
      if foe then run(steps, foe) end
      return foe
    end
  end
  steps[name] = step
end

-- Whether another mod has that step.
function FoeSteps.isTaken(Trainers, name)
  local steps = Trainers[FoeSteps.FIELD]
  return steps ~= nil and steps[name] ~= nil
end

return FoeSteps
