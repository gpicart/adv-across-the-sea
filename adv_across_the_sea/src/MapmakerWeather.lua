-- The mapmaker's party is made for one weather, and he keeps it up.  The
-- games' own AI hardly ever calls for rain, sun or sand, and never brings back
-- the one that can.  Here "the caller" is who knows that move:
--
--   on the field      calls first of all, and again when the weather passes
--   on the bench      comes back when it passes, or when another one faints
--
-- He measures the hardest hit of the player's POKéMON before each of them:
-- nobody comes in to faint, nor calls for a weather when he would faint first.
local MapmakerWeather = { ID = "across_the_sea_weather" }
MapmakerWeather.__index = MapmakerWeather

local MOVES = { "MOVE_RAIN_DANCE", "MOVE_SUNNY_DAY", "MOVE_SANDSTORM" }
local AHEAD = 3 -- of the 100 that a move starts with; one that defeats gets 4 or more
local FOE = 1 -- the mapmaker's side of the field
local HOLDS = { SHADOW_TAG = true, ARENA_TRAP = true }
local FULL_ROLL = 100

-- `isHis(trainer)`: whether a battle is one of the mapmaker's.
function MapmakerWeather.new(engine, isHis)
  local moves = engine.Constants.of(engine.GameVersion.get()).moves.byName
  local calls = {}
  for _, name in ipairs(MOVES) do calls[assert(moves[name], name)] = true end
  return setmetatable({ engine = engine, isHis = isHis, calls = calls }, MapmakerWeather)
end

function MapmakerWeather:hardestHit(battle, from, to)
  local hardest = 0
  for _, move in pairs(from.mon.moves or {}) do
    if (tonumber(move) or 0) > 0 then
      local hit = self.engine.Damage.calc(from, to, move, {
        forceCrit = false, forceRoll = FULL_ROLL, weather = battle.weather, rng = function() return FULL_ROLL end,
      })
      hardest = math.max(hardest, hit)
    end
  end
  return hardest
end

function MapmakerWeather:isFaster(battle, one, other)
  local speedOf, adapter = self.engine.BattleEngine.speedOf, self.engine.Battle._adapter
  return speedOf(one, battle, adapter) > speedOf(other, battle, adapter)
end

-- Whether `caller` gets to call after taking `hits`, and one more when the
-- player is faster.
function MapmakerWeather:getsToCall(battle, caller, player, hits)
  if not self:isFaster(battle, caller, player) then hits = hits + 1 end
  return hits == 0 or self:hardestHit(battle, player, caller) * hits < caller.mon.hp
end

local function canUse(mon, calls)
  for slot, move in pairs(mon.moves or {}) do
    if calls[tonumber(move)] and (not mon.pp or (mon.pp[slot] or 0) > 0) then return true end
  end
  return false
end

-- The place in the party of a caller that is on the bench and gets to call.
function MapmakerWeather:benched(battle, hits)
  local State = self.engine.BattleState
  local out, player = State.battler(battle, FOE), State.battler(battle, State.OPPOSITE(FOE))
  if battle.weather or not (player and player.mon) then return nil end
  for place, mon in ipairs(battle.foeParty or {}) do
    if mon.hp > 0 and place ~= (out and out.partyIndex) and canUse(mon, self.calls) then
      if self:getsToCall(battle, State.makeBattler(mon, "enemy", {}), player, hits) then return place end
    end
  end
end

local function isHeld(who, other, adapter)
  return who.expTrapped or who.escapePrevention or (tonumber(who.expTrapTurns) or 0) > 0 or who.expIngrain
    or adapter ~= nil and HOLDS[adapter:abilityOf(other)]
end

-- Who comes in instead of the one that is out, which stays when it can win.
function MapmakerWeather:returning(battle)
  if not self.isHis(battle.trainerId) or battle.weather then return nil end
  local State = self.engine.BattleState
  local out, player = State.battler(battle, FOE), State.battler(battle, State.OPPOSITE(FOE))
  if canUse(out.mon, self.calls) or isHeld(out, player, self.engine.Battle._adapter) then return nil end
  if self:hardestHit(battle, out, player) >= player.mon.hp then return nil end
  return self:benched(battle, 1)
end

-- What the engine asks of a layer of its AI: a move's new score.
function MapmakerWeather:layer()
  return { kind = "layer", score = function(view, move, score)
    if not self.calls[move.num] then return score end
    if view.battle.weather or not self:getsToCall(view.battle, view.user, view.target, 0) then return 0 end
    return score + AHEAD
  end }
end

function MapmakerWeather:install(mod)
  mod.content.ai_classes:register(self.ID, self:layer())
  mod.hooks:wrap("battle.enemy_switch_or_item", function(next, battle)
    local place = self:returning(battle)
    if place then return { kind = "switch", index = place } end
    return next(battle)
  end)
  local engine = self.engine.BattleEngine
  local suitable = engine.mostSuitableMon
  function engine.mostSuitableMon(battle, ...)
    local isDecided = battle.monToSwitchInto and battle.monToSwitchInto[FOE]
    local place = not isDecided and self.isHis(battle.trainerId) and self:benched(battle, 0)
    return place or suitable(battle, ...)
  end
end

return MapmakerWeather
