-- RETRY BOSSES: after losing to a boss, YES goes back to the moment before the
-- scene with them: same tile, HP, PP, bag and money; only the time played
-- goes on.  NO is the game's own loss.
--
-- The moment is kept when a script of the map starts, which is before anybody
-- says a word; it is offered when a battle with a boss starts inside that
-- script.  Where losing does not send the player to a POKéMON CENTER, as with
-- ATLAS, who heals the party himself, there is nothing to go back from, and it
-- does not ask.
local RetryBosses = {}
RetryBosses.__index = RetryBosses

-- By what the game calls them, which is the same in every region.
local CLASSES = {
  LEADER = true, ["ELITE FOUR"] = true, CHAMPION = true, RIVAL = true, BOSS = true, EXECUTIVE = true,
  ["AQUA LEADER"] = true, ["AQUA ADMIN"] = true, ["MAGMA LEADER"] = true, ["MAGMA ADMIN"] = true,
}
-- These share their class with others.
local NAMES = { MAY = true, BRENDAN = true, WALLY = true, STEVEN = true, SILVER = true, RED = true, LEAF = true,
  EUSINE = true }
-- And these their name too: a BUG CATCHER is called JAMES.  JESSIE is always
-- the first of the two (src/RocketScenes.lua).
local TITLES = { ["TEAM ROCKET JESSIE"] = true }
local WAITING = "sea_retry" -- a phase the engine's battle has nothing to do in

-- `gameCopy`: src/GameCopy.lua.
function RetryBosses.new(engine, gameCopy, isOn)
  return setmetatable({ engine = engine, gameCopy = gameCopy, isOn = isOn }, RetryBosses)
end

function RetryBosses.isBoss(foe)
  local class, name = foe.trainerClassName or "", foe.trainerName or ""
  return CLASSES[class] or NAMES[name] or TITLES[class .. " " .. name] or false
end

-- What losing costs nothing: Oak's lab, the Frontier, a battle meant to be lost.
local function isFree(opts)
  return opts.wild or opts.link or opts.noWhiteout or opts.scriptedLoss or opts.firstBattleKind
    or opts.earlyRival and (tonumber(opts.rivalFlags) or 0) % 2 == 1
end

-- Whether the script is of the cell the player has just stepped on.
local function isStepped(game, save, script)
  local map = game.data.maps[save.map]
  for _, event in ipairs(map and map.coordEvents or {}) do
    if event.x == save.x and event.y == save.y and event.scriptKey == script then return true end
  end
  return false
end

-- One who went on from that cell would walk past a scene that bars the way:
-- they go back to the cell before it.
function RetryBosses:stepBack(save)
  local player = self.engine.Player
  local x, y = player.prevCellX, player.prevCellY
  if math.abs(x - save.x) + math.abs(y - save.y) == 1 then save.x, save.y = x, y end
end

-- The boxes cannot change in a battle with a trainer, and they are most of a
-- save: they stay as they are, and the rest is written down.
function RetryBosses:remember(script)
  local game = self.engine.Runtime._game
  local save = game and game.phase == "field" and self.gameCopy:take(game)
  if not save then return nil end
  local kept = self.gameCopy.withoutOptions(save)
  kept.storage = nil
  if isStepped(game, kept, script) then self:stepBack(kept) end
  return { bytes = self.engine.SaveData.encode(kept), storage = save.storage }
end

function RetryBosses:battleStarts(foe, opts)
  local vm = self.engine.Space.vm
  local isInside = vm and vm:isRunning()
  local isOffered = self.isOn() and isInside and foe and not isFree(opts or {}) and RetryBosses.isBoss(foe)
  self.before = isOffered and self.moment or nil
  self.held, self.isAsked, self.isAnswered = {}, false, false
end

-- What the battle says of the loss waits for the answer.
function RetryBosses:holds(text)
  local battle = self.engine.Battle
  if not self.before or battle._pendingEnd ~= "lose" or self.isAnswered then return false end
  self.held[#self.held + 1] = text
  battle._phase = WAITING
  return true
end

function RetryBosses:answer(isYes)
  local fade, battle, ui = self.engine.Fade, self.engine.Battle, self.engine.BattleUi
  self.isAnswered = true
  if isYes then
    return fade.begin(fade.MODE.TO_BLACK, 1, function() self.isGoing = true end)
  end
  self.before = nil
  battle._phase = "ending"
  for _, text in ipairs(self.held) do ui.push(text) end
end

-- One name, or both of a battle against two.
local function winners(state)
  local second = state.trainerB and state.trainerB.name
  return second and state.trainerName .. " and " .. second or state.trainerName
end

-- In place of the engine's steps, once all is said, while the loss waits.
function RetryBosses:step(game)
  local battle, ui = self.engine.Battle, self.engine.BattleUi
  if battle._phase ~= WAITING then return end
  if ui.choiceActive() then return ui.handleInput(game.input) end
  if self.isAsked or not ui.pump() then return end
  self.isAsked = true
  local question = winners(battle._st) .. " won this time.\nGo back to before the battle?"
  ui.askYesNo(question, function(isYes) self:answer(isYes) end)
end

function RetryBosses:goBack(game)
  local engine, before = self.engine, self.before
  self.isGoing, self.before, self.moment = false, nil, nil
  local save = engine.SaveData.decode(before.bytes)
  save.storage, save.playTime = before.storage, game.session.playtime or game.session.playTime
  engine.Battle.reset()
  engine.BattleBridge.reset()
  game:_tearDownField()
  self.gameCopy:from(save, function() game:_handleBootAction({ action = "continue" }) end)
end

-- A script of the map that starts by the player's button, by a step or by
-- itself; the ones that prepare a map on the way in do not come this way.
function RetryBosses:watchScripts()
  local space, vm = self.engine.Space, self.engine.Vm
  local isField = false
  for _, name in ipairs({ "startScript", "runOnFrame" }) do
    local own = space[name]
    space[name] = function(...)
      isField = true
      local ok, result = pcall(own, ...)
      isField = false
      if not ok then error(result, 0) end
      return result
    end
  end
  local start = vm.start
  vm.start = function(machine, script, ...)
    if isField and self.isOn() and not machine:isRunning() then self.moment = self:remember(script) end
    isField = false
    return start(machine, script, ...)
  end
end

function RetryBosses:watchBattles()
  local bridge, battle, ui = self.engine.BattleBridge, self.engine.Battle, self.engine.BattleUi
  local start, update, push = bridge.start, battle.update, ui.push
  function bridge.start(mod, game, foe, opts, ...)
    self:battleStarts(foe, opts)
    return start(mod, game, foe, opts, ...)
  end
  function battle.update(dt, game, ...)
    local result = update(dt, game, ...)
    self:step(game)
    return result
  end
  function ui.push(text, ...)
    if self:holds(text) then return end
    return push(text, ...)
  end
end

function RetryBosses:install(hooks)
  self:watchScripts()
  self:watchBattles()
  hooks:wrap("input.step", function(next, game, ...)
    if self.isGoing then self:goBack(game) end
    return next(game, ...)
  end)
end

return RetryBosses
