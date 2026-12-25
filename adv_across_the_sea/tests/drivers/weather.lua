-- The mapmaker keeps his weather up, in a battle against a POKéMON that can not
-- hurt him, and does not try against one that would defeat who brings it.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=2 tools/driver.sh adv_across_the_sea/tests/drivers/weather.lua
--
-- The first copy plays the harmless one, the second the other.  HORSEA, who
-- brings the rain, waits on the bench in both.
local U = require("tests.drivers.util")
local S = require("tests.drivers.em_story_util")
local Play = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_across_the_sea/tests/drivers/lib/play.lua")
local M = Play.M

local IS_HARMLESS = (os.getenv("SHARD") or "0/2"):sub(1, 1) == "0"
local TRAINER, HORSEA, TURNS = 15003, 116, 14 -- Route 4's battle, with the rain party
local d = S.new("weather " .. (IS_HARMLESS and 1 or 2), "/tmp")
local calls, returns, isOver = {}, {}, {}

local function begin(game)
  Play.must(Play.waitFor(function() return game.phase == "boot" and game.boot end), "the game starts")
  game:_handleBootAction({ action = "new_game", name = "AAA", gender = 0 })
  Play.must(Play.waitFor(function() return S.session() and game.phase == "field" end), "a new game")
  U.wait(60)
  if IS_HARMLESS then S.giveMon("SPECIES_WAILORD", 50, { "MOVE_SPLASH" })
  else S.giveMon("SPECIES_RAICHU", 30, { "MOVE_THUNDERBOLT" }) end
  S.setFlag("FLAG_SYS_POKEMON_GET")
end

local function watch()
  local ai = require("src.core.game3.battle.ai")
  local choose = ai.chooseAction
  function ai.chooseAction(battle, ...)
    local action = choose(battle, ...)
    if action.kind == "switch" and battle.foeParty[action.slot].species == HORSEA then
      returns[#returns + 1] = battle.turn
    elseif action.move == S.move("MOVE_RAIN_DANCE") then
      calls[#calls + 1] = battle.turn
      d.check(battle.weather == nil, "he calls when there is none, on turn " .. battle.turn)
    end
    return action
  end
end

local function battle(game)
  local trainers = require("src.core.game3.scripting.trainers")
  local party = trainers.pack().trainers[TRAINER].party
  party[1], party[2] = party[2], party[1]
  M.Bridge.start(require("src.core.game3.runtime")._mod, game, trainers.foeFromId(TRAINER), { trainerId = TRAINER })
  Play.must(Play.waitFor(M.Battle.isActive), "the battle starts")
  local ok, why = pcall(S.fight, game, { onFrame = function(state)
    if (state.turn or 0) >= TURNS then error(isOver, 0) end
  end })
  if not ok and why ~= isOver then error(why, 0) end
end

local function journey(game)
  begin(game)
  watch()
  battle(game)
  d.shot(game, "weather" .. (IS_HARMLESS and 1 or 2))
  if IS_HARMLESS then
    d.check(#returns >= 1, "HORSEA comes in for the rain")
    d.check(#calls >= 2, "and calls again when it passes: " .. table.concat(calls, ", "))
  else
    d.check(#returns == 0 and #calls == 0, "HORSEA would faint, and nobody calls")
  end
end

return function(game)
  Play.start(d)
  local ok, why = xpcall(function() journey(game) end, debug.traceback)
  if not ok then d.check(false, why) end
  d.finish()
end
