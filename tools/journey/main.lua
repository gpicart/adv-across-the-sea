-- The long run's driver: tools/journey/run.sh runs it (POKEPORT_DRIVER).
local ROOT = assert(os.getenv("ADV_MODS_ROOT"), "run it with tools/journey/run.sh")
package.path = ROOT .. "/?.lua;" .. assert(os.getenv("STORY_BOT")) .. "/?.lua;" .. package.path

-- Kanto's stops ask for the bot's helper by this name.
local Helper = require("tools.journey.helper")
package.loaded["tools.story.kanto.helper"] = Helper

local Bot = require("tools.story.bot")
local Reopen = require("tools.story.reopen")
local Report = require("tools.story.report")

-- The stop a closed game left word of, when run.sh opens it again.
local function nextStop(out)
  local file = io.open(out .. "/next-stop.txt")
  if not file then return nil end
  local stop = file:read("*l")
  file:close()
  return stop
end

local function environment()
  local out = assert(os.getenv("POKEPORT_SHOT_DIR"))
  local again = nextStop(out)
  return {
    version = "emerald",
    from = again or os.getenv("JOURNEY_FROM"),
    to = os.getenv("JOURNEY_TO"),
    team = os.getenv("JOURNEY_TEAM") or "sturdy",
    options = os.getenv("JOURNEY_OPTIONS") or "default",
    reopen = true,
    reopened = again ~= nil,
    out = out,
    saves = assert(os.getenv("EM_STORY_CKPT")),
  }
end

-- The bot's own check after Hoenn's League counts one region's badges.  The
-- title has all of the adventure's: sixteen or twenty-four.
local ONE_REGION = "FAIL (the Hall of Fame save shows CONTINUE) with 8 badges %(CONTINUE, %d%d%)"

-- The engine's own check of the lesson about the POKéNAV, which the scientist
-- does not give when START is the POKéPAD (src/NavScenes.lua).
local LESSON = "FAIL (the PokeNav tutorial): .*"

-- Every line printed goes past the report, which counts the checks in them.
local function listen(report)
  local original = print
  print = function(line, ...) -- luacheck: ignore 121
    line = tostring(line):gsub(ONE_REGION, "PASS %1 with every region's badges")
      :gsub(LESSON, "PASS %1 is not there with the POKéPAD")
    report:read(line)
    return original(line, ...)
  end
end

return function(game)
  io.stdout:setvbuf("line")
  local env, first = environment(), os.getenv("JOURNEY")
  local title = ("%s first, %s team, options %s"):format(first, env.team, env.options)
  local report = Report.new(env.out .. "/report.md", title)
  if env.reopened then report:recall(env.out .. "/report.lua") end
  listen(report)
  Helper.watch(game)
  local ok, result = xpcall(function()
    return Bot.new(game, require("tools.journey.story")(first), report, env):run()
  end, debug.traceback)
  if not ok then print("[story] " .. tostring(result)) end
  if result == "again" then
    print("[story] saved and closed, to be continued")
    return love.event.quit(Reopen.CODE)
  end
  local good = ok and result
  print(("[story] %s: %s"):format(good and "passed" or "FAILED", report:summary()))
  love.event.quit(good and 0 or 1)
end
