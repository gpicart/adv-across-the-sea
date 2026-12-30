-- Two of a story written here against the player (src/JohtoStory.lua, a
-- battle's `beside`), who may have somebody on their side (`ally`, with his
-- party: src/BesidePlayer.lua).  Without an ally, who has a single POKéMON
-- left fights the two one after the other.
local folder = (...):gsub("[^.]+$", "")
local BesidePlayer = require(folder .. "BesidePlayer")
local PartnerChoice = require(folder .. "PartnerChoice")

local OwnDuos = {}
OwnDuos.__index = OwnDuos

local WON, LOST = "win", "lose"

-- `trainers`: src/OwnTrainers.lua; `backs`: the numbers of the allies' backs,
-- { emerald, firered }, by the ally's name.
function OwnDuos.new(trainers, engine, backs)
  return setmetatable({ trainers = trainers, engine = engine, backs = backs }, OwnDuos)
end

function OwnDuos:begin(one, other, ally, options)
  local engine, trainers = self.engine, self.trainers
  local runtime = engine.Runtime
  local foe = engine.Trainers.foeFromId(one)
  options.trainerId, options.trainerIdB, options.twoOpponents, options.double = one, other, true, true
  local function start()
    local started = engine.BattleBridge.start(runtime._mod, runtime._game, foe, options)
    if not started then options.done(LOST) end
  end
  if not ally then return start() end
  local row, index = trainers:named(ally)
  BesidePlayer.bring(engine, { id = row.id, number = trainers:number(index), name = row.name,
    party = trainers:party(row), back = self.backs[row.id] }, foe, options, start)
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
  if not fight.ally and #PartnerChoice.ready(self.engine.Runtime.getSession().party, 2) < 2 then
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
