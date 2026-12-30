-- Somebody who battles at the player's side against two: the engine's battle
-- of two trainers, with the partner it has for STEVEN.  They bring up to
-- three POKéMON, some levels over the best of the foes and as well trained as
-- it, and play them themselves.  The player chooses three
-- (src/PartnerChoice.lua), and loses when those faint.
local PartnerChoice = require((...):gsub("[^.]+$", "") .. "PartnerChoice")

local BesidePlayer = {}

local OVER, TOP = 5, 100 -- levels, for the ally's first one
local GIRL = 1
local STATS = { "hp", "atk", "def", "spe", "spa", "spd" }

local function bestOf(party)
  local best = party[1]
  for _, mon in ipairs(party) do
    if mon.level > best.level then best = mon end
  end
  return best
end

-- With the IVs of `like` and as many EVs, the same in every stat.
local function train(mon, like)
  local total = 0
  for _, stat in ipairs(STATS) do total = total + (like.evs and tonumber(like.evs[stat]) or 0) end
  for _, stat in ipairs(STATS) do
    mon.evs[stat] = math.floor(total / #STATS)
    if like.ivs then mon.ivs[stat] = tonumber(like.ivs[stat]) or mon.ivs[stat] end
  end
end

local function teach(mon, moves, pokemon)
  mon.moves, mon.pp, mon.maxPp = {}, {}, {}
  for i, move in ipairs(moves) do
    local uses = pokemon.movePp(move)
    mon.moves[i], mon.pp[i], mon.maxPp[i] = move, uses, uses
  end
end

-- The ally's POKéMON, made as somebody else's.  The levels of its team say
-- how far each is from the first.
local function teamOf(engine, ally, foe)
  local out, best = {}, bestOf(foe.party)
  for i, row in ipairs(ally.party) do
    local level = best.level + OVER + row.level - ally.party[1].level
    local _, _, mon = engine.Party.giveMon({ party = {}, name = ally.name }, row.species, math.min(level, TOP))
    train(mon, best)
    if row.moves then teach(mon, row.moves, engine.Pokemon) end
    engine.Pokemon.applyStats(mon)
    mon.hp = mon.maxHp
    out[i] = mon
  end
  return out
end

-- The picture of the ally's back whose frames go with those of the player's.
local function backOf(engine, back, session)
  local gender = (session.gender == "female" or session.gender == "F" or session.gender == GIRL) and GIRL or 0
  return back[engine.TrainerPic.backIdleFrame(gender) == 0 and "firered" or "emerald"]
end

-- Puts `theirs` last in the party and in `places`; the way back takes them out.
local function lend(party, theirs, places)
  local isTheirs = {}
  for _, mon in ipairs(theirs) do
    party[#party + 1], places[#places + 1] = mon, #party + 1
    isTheirs[mon] = true
  end
  return function()
    for i = #party, 1, -1 do
      if isTheirs[party[i]] then table.remove(party, i) end
    end
  end
end

-- `options` of the battle, with the player's at `places` and the ally's.
local function join(engine, ally, foe, session, options, places)
  local done = options.done
  options.partner, options.playerHalf, options.partnerTrainerId = true, #places, ally.number
  options.partnerBackPic = ally.id
  engine.BattleProfile.get(session).backPics[ally.id] = backOf(engine, ally.back, session)
  local giveBack = lend(session.party, teamOf(engine, ally, foe), places)
  options.playerPartyIndices = places
  function options.done(result)
    giveBack()
    done(result)
  end
end

-- Runs `start` with the two foes already made one, `both`, whose first `half`
-- are the first one's.  The engine makes the second when it starts, and
-- another mod that goes by the best of the player's party would count the
-- ally's.
local function against(bridge, both, half, start)
  local own = bridge.twoOpponentFoe
  function bridge.twoOpponentFoe() return both, half end
  local ok, wrong = pcall(start)
  bridge.twoOpponentFoe = own
  if not ok then error(wrong, 0) end
end

-- Asks who battles, puts the ally in the `options` of a battle against `foe`
-- and options.trainerIdB until it is over, and `start()`s it.  `ally`: { id,
-- number, the trainer's, name, party = { { species, level, moves } }, back =
-- { emerald, firered }, the numbers of the pictures }.  With nobody who can
-- battle there the ally stays out, and FRESH START ends it.
function BesidePlayer.bring(engine, ally, foe, options, start)
  local session = engine.Runtime.getSession()
  PartnerChoice.ask(engine, session, ally.name, function(places)
    if #places == 0 then return start() end
    local both, half = engine.BattleBridge.twoOpponentFoe(foe, options.trainerIdB)
    join(engine, ally, both, session, options, places)
    against(engine.BattleBridge, both, half, start)
  end)
end

return BesidePlayer
