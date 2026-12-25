-- The mapmaker's party is made for one weather, and he keeps it up.  The
-- games' own AI hardly ever calls for rain, sun or sand, and never brings back
-- the one that can.  Here "the caller" is who knows that move, or whose
-- ability brings it as it comes in:
--
--   on the field      calls first of all, and again when the weather passes
--                     or the player changes it
--   on the bench      comes back then, or when another one faints
--
-- He measures the hardest hit of the player's POKéMON before each of them:
-- nobody comes in to faint, nor calls for a weather when he would faint first.
local MapmakerWeather = { ID = "across_the_sea_weather" }
MapmakerWeather.__index = MapmakerWeather

local MOVES = { MOVE_RAIN_DANCE = "RAIN", MOVE_SUNNY_DAY = "SUN", MOVE_SANDSTORM = "SAND" }
local ABILITIES = { DRIZZLE = "RAIN", DROUGHT = "SUN", SAND_STREAM = "SAND" }
local AHEAD = 3 -- of the 100 that a move starts with; one that defeats gets 4 or more
local FOE = 1 -- the mapmaker's side of the field
local HOLDS = { SHADOW_TAG = true, ARENA_TRAP = true }
local FULL_ROLL = 100

-- `isHis(trainer)`: whether a battle is one of the mapmaker's.
function MapmakerWeather.new(engine, isHis)
  local moves = engine.Constants.of(engine.GameVersion.get()).moves.byName
  local calls = {}
  for name, kind in pairs(MOVES) do calls[assert(moves[name], name)] = kind end
  return setmetatable({ engine = engine, isHis = isHis, calls = calls }, MapmakerWeather)
end

function MapmakerWeather:isUp(battle, kind)
  return self.engine.BattleRules.weather.kind(battle.weather) == kind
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

function MapmakerWeather:survives(battle, who, player, hits)
  return hits == 0 or self:hardestHit(battle, player, who) * hits < who.mon.hp
end

function MapmakerWeather:isFaster(battle, one, other)
  local speedOf, adapter = self.engine.BattleEngine.speedOf, self.engine.Battle._adapter
  return speedOf(one, battle, adapter) > speedOf(other, battle, adapter)
end

-- Whether `caller` gets to call after taking `hits`, and one more when the
-- player is faster.
function MapmakerWeather:getsToCall(battle, caller, player, hits)
  if not self:isFaster(battle, caller, player) then hits = hits + 1 end
  return self:survives(battle, caller, player, hits)
end

-- The weather that one can call for with a move.
local function called(mon, calls)
  for slot, move in pairs(mon.moves or {}) do
    local kind = calls[tonumber(move)]
    if kind and (not mon.pp or (mon.pp[slot] or 0) > 0) then return kind end
  end
end

-- Whether one on the bench would bring a weather that is not there.
function MapmakerWeather:brings(battle, mon, player, hits)
  local adapter = self.engine.Battle._adapter
  local who = self.engine.BattleState.makeBattler(mon, "enemy", {})
  local own = adapter and ABILITIES[adapter:abilityOf(who)]
  if own then return not self:isUp(battle, own) and self:survives(battle, who, player, hits) end
  local kind = called(mon, self.calls)
  return kind ~= nil and not self:isUp(battle, kind) and self:getsToCall(battle, who, player, hits)
end

-- The place in the party of the one that does.
function MapmakerWeather:benched(battle, hits)
  local State = self.engine.BattleState
  local out, player = State.battler(battle, FOE), State.battler(battle, State.OPPOSITE(FOE))
  if not (player and player.mon) then return nil end
  for place, mon in ipairs(battle.foeParty or {}) do
    if mon.hp > 0 and place ~= (out and out.partyIndex) and self:brings(battle, mon, player, hits) then
      return place
    end
  end
end

local function isHeld(who, other, adapter)
  return who.expTrapped or who.escapePrevention or (tonumber(who.expTrapTurns) or 0) > 0 or who.expIngrain
    or adapter ~= nil and HOLDS[adapter:abilityOf(other)]
end

-- Who comes in instead of the one that is out, which stays when it can win.
function MapmakerWeather:returning(battle)
  if not self.isHis(battle.trainerId) then return nil end
  local State = self.engine.BattleState
  local out, player = State.battler(battle, FOE), State.battler(battle, State.OPPOSITE(FOE))
  if called(out.mon, self.calls) or isHeld(out, player, self.engine.Battle._adapter) then return nil end
  if self:hardestHit(battle, out, player) >= player.mon.hp then return nil end
  return self:benched(battle, 1)
end

-- What the engine asks of a layer of its AI: a move's new score.
function MapmakerWeather:layer()
  return { kind = "layer", score = function(view, move, score)
    local kind = self.calls[move.num]
    if not kind then return score end
    if self:isUp(view.battle, kind) or not self:getsToCall(view.battle, view.user, view.target, 0) then return 0 end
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
