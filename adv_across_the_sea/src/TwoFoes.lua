-- Two trainers of a story against the player: the engine's battle of two
-- trainers who see the player at once.  It is always against both.  Whoever
-- has a single POKéMON left fights them with that one, and the place beside it
-- is empty, as when the other has fainted.  Losing sends the player back to a
-- CENTER, as with anybody on the road.
local BesidePlayer = require((...):gsub("[^.]+$", "") .. "BesidePlayer")

local TwoFoes = {}
TwoFoes.__index = TwoFoes

local WON = "win"

function TwoFoes.new(engine) return setmetatable({ engine = engine }, TwoFoes) end

-- The engine does not start a battle of two against a single POKéMON, though
-- it plays one well: while ours starts, it is told that there are two.
function TwoFoes:start(foe, options)
  local party, bridge, runtime = self.engine.Party, self.engine.BattleBridge, self.engine.Runtime
  local count = party.monsStateToDoubles
  function party.monsStateToDoubles() return party.PLAYER_HAS_TWO_USABLE_MONS end
  local ran, started, why = pcall(bridge.start, runtime._mod, runtime._game, foe, options)
  party.monsStateToDoubles = count
  if not (ran and started) then error("the battle does not start: " .. tostring(why or started), 0) end
end

-- `one` and `other`: { number, defeat, victory }, the trainer's number and
-- what they say as it ends; `won()` is called when both have lost.
function TwoFoes:fight(one, other, won)
  self:start(self.engine.Trainers.foeFromId(one.number), TwoFoes.options(one, other, function(result)
    if result == WON then won() end
  end))
end

-- With somebody at the player's side (src/BesidePlayer.lua); `done(won)`.
-- Losing sends nobody away: the team rests, and the story goes on.
function TwoFoes:fightBeside(one, other, ally, done)
  local engine = self.engine
  local foe, second = engine.Trainers.foeFromId(one.number), engine.Trainers.foeFromId(other.number)
  local options = TwoFoes.options(one, other, function(result) done(result == WON) end)
  options.noWhiteout = true
  BesidePlayer.join(engine, ally, { foe, second }, engine.Runtime.getSession(), options)
  self:start(foe, options)
end

function TwoFoes.options(one, other, done)
  return {
    wild = false, twoOpponents = true, double = true,
    trainerId = one.number, defeatText = one.defeat, victoryText = one.victory,
    trainerIdB = other.number, defeatTextB = other.defeat, victoryTextB = other.victory,
    done = done,
  }
end

return TwoFoes
