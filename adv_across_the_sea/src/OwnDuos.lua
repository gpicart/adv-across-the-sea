-- Two of a story written here against the player (src/JohtoStory.lua, a
-- battle's `beside`), who may have somebody on their side (`ally`): the
-- engine's battle of two trainers, with the partner it has for STEVEN.
--
-- The ally brings the first of his party, some levels over the best of the
-- foes, and plays it himself.  The player brings then the first three that can
-- battle, and loses when those faint.  Without an ally, who has a single
-- POKéMON left fights the two one after the other.
local OwnDuos = {}
OwnDuos.__index = OwnDuos

local BROUGHT = 3
local OVER, TOP = 5, 100 -- levels
local WON, LOST = "win", "lose"
local GIRL = 1

-- `trainers`: src/OwnTrainers.lua; `backs`: the numbers of the allies' backs,
-- { emerald, firered }, by the ally's name.
function OwnDuos.new(trainers, engine, backs)
  return setmetatable({ trainers = trainers, engine = engine, backs = backs }, OwnDuos)
end

local function canBattle(mon) return not (mon.isEgg or mon.egg) and (tonumber(mon.hp) or 0) > 0 end

-- The places in the party of up to `most` that can battle.
local function ready(party, most)
  local out = {}
  for i, mon in ipairs(party) do
    if #out < most and canBattle(mon) then out[#out + 1] = i end
  end
  return out
end

-- Made as somebody else's, at a level that goes with the foes'.
function OwnDuos:allyMon(ally, foes)
  local best = 0
  for _, foe in ipairs(foes) do
    for _, mon in ipairs(foe.party) do best = math.max(best, mon.level) end
  end
  local row, theirs = self.trainers:party(ally)[1], { party = {}, name = ally.name }
  local _, _, mon = self.engine.Party.giveMon(theirs, row.species, math.min(best + OVER, TOP))
  return mon
end

-- The picture of the ally's back whose frames go with those of the player's.
function OwnDuos:back(id, session)
  local gender = (session.gender == "female" or session.gender == "F" or session.gender == GIRL) and GIRL or 0
  local isFireReds = self.engine.TrainerPic.backIdleFrame(gender) == 0
  return self.backs[id][isFireReds and "firered" or "emerald"]
end

-- `options` with the ally in them, who goes last in the player's party until
-- the battle is over.
function OwnDuos:join(ally, number, foes, session, options)
  local party, done = session.party, options.done
  local mon = self:allyMon(ally, foes)
  local places = ready(party, BROUGHT)
  options.partner, options.playerHalf, options.partnerTrainerId = true, #places, number
  options.partnerBackPic = ally.id
  self.engine.BattleProfile.get(session).backPics[ally.id] = self:back(ally.id, session)
  party[#party + 1], places[#places + 1] = mon, #party + 1
  options.playerPartyIndices = places
  function options.done(result)
    for i = #party, 1, -1 do
      if party[i] == mon then table.remove(party, i) end
    end
    done(result)
  end
end

function OwnDuos:begin(one, other, ally, options)
  local engine, trainers = self.engine, self.trainers
  local runtime = engine.Runtime
  local foe, second = engine.Trainers.foeFromId(one), engine.Trainers.foeFromId(other)
  options.trainerId, options.trainerIdB, options.twoOpponents, options.double = one, other, true, true
  if ally then
    local row, index = trainers:named(ally)
    self:join(row, trainers:number(index), { foe, second }, runtime.getSession(), options)
  end
  local started = engine.BattleBridge.start(runtime._mod, runtime._game, foe, options)
  if not started then options.done(LOST) end
end

-- One after the other, when the player has a single POKéMON.
function OwnDuos:inTurn(fight, adapters, options, done)
  local second = self.trainers:named(fight.beside)
  self.trainers:alone(second, adapters, options, function(result)
    if result ~= WON then return done(result) end
    self.trainers:alone(fight, adapters, options, done)
  end)
end

-- `options`: how it is lost; `done(result)`.
function OwnDuos:fight(fight, adapters, options, done)
  local trainers = self.trainers
  if not fight.ally and #ready(self.engine.Runtime.getSession().party, 2) < 2 then
    return self:inTurn(fight, adapters, options, done)
  end
  local second, other = trainers:named(fight.beside)
  local _, one = trainers:named(fight.id)
  trainers:refresh(one)
  trainers:refresh(other)
  local words, more = trainers:words(fight), trainers:words(second)
  self:begin(trainers:number(one), trainers:number(other), fight.ally, {
    wild = false, earlyRival = options.earlyRival, rivalFlags = options.rivalFlags, noWhiteout = options.noWhiteout,
    defeatText = words.defeatText, victoryText = words.victoryText,
    defeatTextB = more.defeatText, victoryTextB = more.victoryText, done = done,
  })
end

return OwnDuos
