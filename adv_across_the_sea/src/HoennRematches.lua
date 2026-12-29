-- When the trainers of Hoenn want to fight again.  Emerald's Match Call waits
-- for the fifth badge, whoever they are.  Here, as in Kanto, somebody wants
-- to as soon as there is a stronger team of theirs to meet: the next one of
-- the game's own, once its best POKéMON is no stronger than that of the
-- LEADER who is next.  From the fifth badge on, all of it is Emerald's.
--
-- When it is they who call, it is mostly to ask for a battle, as in the other
-- regions (src/Rematches.lua): in Emerald nearly all of them only chat.  How
-- often they ask on the road, or when the player calls, is Emerald's rule, and
-- WALLY, the LEADERS and the ELITE FOUR have theirs.
local folder = (...):gsub("[^.]+$", "")
local BATTLE_CALLS = require(folder .. "Rematches").BATTLE_CALLS

local HoennRematches = {}
HoennRematches.__index = HoennRematches

local FIFTH = 5
-- The badges a call counts, for somebody who may ask already: a flag that is
-- on in every call, as many times as it takes.
local ENOUGH = {}
for number = 1, FIFTH do ENOUGH[number] = "FLAG_HAS_MATCH_CALL" end

-- `badges()`: how many of Hoenn's; `ace()`: the best level of the LEADER they
-- say is next (src/LevelLimit.lua); `random(count)`, from 1.
function HoennRematches.new(engine, badges, ace, random)
  return setmetatable({ engine = engine, badges = badges, ace = ace, random = random }, HoennRematches)
end

local function strongest(trainer)
  local best = 0
  for _, mon in ipairs(trainer.party) do best = math.max(best, mon.level) end
  return best
end

-- Whether somebody of Emerald's list, by their number in it, may ask.
function HoennRematches:isTime(session, number)
  local rematch = self.engine.Rematch
  if number < 0 or number >= rematch.SPECIAL_TRAINER_START or self.badges() >= FIFTH then return true end
  local team = rematch.rematchTrainerId(session, rematch.trainerIds(number)[1])
  return strongest(self.engine.Trainers.get(team)) <= self.ace()
end

-- On the road: the steps count from the start, and each one says if it is
-- their time.
function HoennRematches:installRoads()
  local rematch = self.engine.Rematch
  local isForbidden, shouldTry = rematch.isForbidden, rematch.shouldTryRematchBattle
  function rematch.hasAtLeastFiveBadges() return true end
  function rematch.isForbidden(session, number)
    return isForbidden(session, number) or not self:isTime(session, number)
  end
  -- Whoever lost twice fights each time they are talked to.
  function rematch.shouldTryRematchBattle(session, trainer)
    session = session or self.engine.Runtime.getSession()
    return shouldTry(session, trainer) and self:isTime(session, rematch.firstBattleTableId(trainer))
  end
end

function HoennRematches:installCalls()
  local rematch, calls = self.engine.Rematch, self.engine.MatchCall
  local asks = calls.shouldTrainerRequestBattle
  function calls.shouldTrainerRequestBattle(session, number)
    if self.asking == number then
      self.asking = nil
      return true
    end
    if not self:isTime(session, number) then return false end
    local badges = rematch.BADGE_FLAGS
    if self.badges() < FIFTH then rematch.BADGE_FLAGS = ENOUGH end
    local ok, answer = pcall(asks, session, number)
    rematch.BADGE_FLAGS = badges
    if not ok then error(answer, 0) end
    return answer
  end
end

-- The trainers with a number who could ask for a battle: they do not wait for
-- one already, nor are they on the player's road.
function HoennRematches:challengers(session)
  local rematch, calls, out = self.engine.Rematch, self.engine.MatchCall, {}
  for number = 0, rematch.SPECIAL_TRAINER_START - 1 do
    if rematch.flag(session, rematch.registeredFlagId(session, number)) and rematch.get(session, number) == 0
      and self:isTime(session, number) and calls.rematchLocation(session, number) ~= calls.currentMapsec() then
      out[#out + 1] = number
    end
  end
  return out
end

-- Emerald has chosen somebody to call; mostly, one who asks for a battle
-- takes their place.
function HoennRematches:installCallers()
  local rematch, calls = self.engine.Rematch, self.engine.MatchCall
  local choose = calls.selectTrainer
  function calls.selectTrainer(session, state)
    self.asking = nil
    if not choose(session, state) then return false end
    if self.random(BATTLE_CALLS.outOf) > BATTLE_CALLS.count then return true end
    local challengers = self:challengers(session)
    if #challengers == 0 then return true end
    self.asking = challengers[self.random(#challengers)]
    state.trainerId = rematch.trainerIds(self.asking)[1]
    return true
  end
end

function HoennRematches:install()
  self:installRoads()
  self:installCallers()
  self:installCalls()
end

return HoennRematches
