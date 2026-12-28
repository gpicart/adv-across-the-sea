-- Somebody who battles at the player's side against two: the engine's battle
-- of two trainers, with the partner it has for STEVEN.  They bring one
-- POKéMON, some levels over the best of the foes, and play it themselves.  The
-- player brings then the first three that can battle, and loses when those
-- faint.
local BesidePlayer = {}

local BROUGHT = 3
local OVER, TOP = 5, 100 -- levels
local GIRL = 1

local function canBattle(mon) return not (mon.isEgg or mon.egg) and (tonumber(mon.hp) or 0) > 0 end

-- The places in the party of up to `most` that can battle.
function BesidePlayer.ready(party, most)
  local out = {}
  for i, mon in ipairs(party) do
    if #out < most and canBattle(mon) then out[#out + 1] = i end
  end
  return out
end

-- The ally's POKéMON, made as somebody else's.
local function monOf(engine, ally, foes)
  local best = 0
  for _, foe in ipairs(foes) do
    for _, mon in ipairs(foe.party) do best = math.max(best, mon.level) end
  end
  local _, _, mon = engine.Party.giveMon({ party = {}, name = ally.name }, ally.species, math.min(best + OVER, TOP))
  return mon
end

-- The picture of the ally's back whose frames go with those of the player's.
local function backOf(engine, back, session)
  local gender = (session.gender == "female" or session.gender == "F" or session.gender == GIRL) and GIRL or 0
  return back[engine.TrainerPic.backIdleFrame(gender) == 0 and "firered" or "emerald"]
end

-- Puts the ally in the `options` of a battle against `foes`, last in the
-- player's party until it is over.  `ally`: { id, number, the trainer's, name,
-- species, back = { emerald, firered }, the numbers of the pictures }.
function BesidePlayer.join(engine, ally, foes, session, options)
  local party, done = session.party, options.done
  local mon = monOf(engine, ally, foes)
  local places = BesidePlayer.ready(party, BROUGHT)
  options.partner, options.playerHalf, options.partnerTrainerId = true, #places, ally.number
  options.partnerBackPic = ally.id
  engine.BattleProfile.get(session).backPics[ally.id] = backOf(engine, ally.back, session)
  party[#party + 1], places[#places + 1] = mon, #party + 1
  options.playerPartyIndices = places
  function options.done(result)
    for i = #party, 1, -1 do
      if party[i] == mon then table.remove(party, i) end
    end
    done(result)
  end
end

return BesidePlayer
