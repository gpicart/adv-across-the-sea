-- What a long run costs: goes round the same maps of Kanto and Hoenn several
-- times and prints the memory after each lap.  The first lap fills what the
-- engine keeps; after it, it has to stop growing.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/memory.lua
--
-- LAPS (default 4), STRIDE (default 9: one map of every nine), ONLY (EM_ or
-- FR_: the maps whose name starts so).
local U = require("tests.drivers.util")

local LAPS, STRIDE = tonumber(os.getenv("LAPS")) or 4, tonumber(os.getenv("STRIDE")) or 9
local ONLY = os.getenv("ONLY") or ""
local ALLOWED = 1.03 -- the last lap against the second

local function waitFor(test, frames)
  for _ = 1, frames do
    if test() then return true end
    coroutine.yield()
  end
  return false
end

-- By name only: asking a map for its layout makes the engine keep it.
local function route(maps)
  local ids = {}
  for id in pairs(maps) do
    if id:sub(1, #ONLY) == ONLY then ids[#ids + 1] = id end
  end
  table.sort(ids)
  local out = {}
  for i = 1, #ids, STRIDE do out[#out + 1] = ids[i] end
  return out
end

local function megabytes()
  collectgarbage()
  collectgarbage()
  return collectgarbage("count") / 1024, love.graphics.getStats().texturememory / 1048576
end

local function lap(game, field, ids)
  for _, id in ipairs(ids) do
    if field.vm:isRunning() then field.vm:halt(true) end
    field.Map.load(field.mod, game, id, { x = 1, y = 1, facing = "down", depth1Connections = true })
    U.wait(10)
  end
end

return function(game)
  local Runtime = require("src.core.game3.runtime")
  waitFor(function() return game.phase == "boot" and game.boot end, 2500)
  game:_handleBootAction({ action = "new_game", name = "MAY", gender = 1 })
  waitFor(function() return Runtime.getSession() and game.phase == "field" end, 2500)
  U.wait(60)
  local field = { Map = require("src.core.game3.map"), mod = Runtime._mod,
    vm = require("src.core.game3.scripting.space").vm }
  local ids, lua, textures = route(game.data.maps), {}, {}
  lua[0], textures[0] = megabytes()
  print(("[memory] %d maps a lap; at the start %.0f MB of data, %.0f MB of pictures"):format(#ids, lua[0], textures[0]))
  for i = 1, LAPS do
    lap(game, field, ids)
    lua[i], textures[i] = megabytes()
    print(("[memory] lap %d: %.1f MB of data, %.1f MB of pictures"):format(i, lua[i], textures[i]))
  end
  local steady = lua[LAPS] <= lua[2] * ALLOWED and textures[LAPS] <= textures[2] * ALLOWED
  print("[memory]", steady and "passed" or "FAILED: it keeps growing")
  os.exit(steady and 0 or 1)
end
