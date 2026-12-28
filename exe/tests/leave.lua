-- exe/driver.sh <out> exe/tests/leave.lua
-- An icon of each of the engine's sheets is drawn (they are ours in the
-- package), then the game asks for the launcher: the program has to end,
-- with exit code 0, and not go on.
return function(game)
  for _ = 1, 120 do coroutine.yield() end
  local Icons = require("src.ui.kit.Icons")
  love.graphics.push("all")
  Icons.draw("settings", 0, 0, 24, { 255, 255, 255 }, 1)
  Icons.draw("undo-2", 0, 0, 24, { 255, 255, 255 }, 1)
  love.graphics.pop()
  print("[leave] icons drawn from " .. Icons.ATLASES[1].path)
  game.returnToLauncher()
  for _ = 1, 600 do coroutine.yield() end
  print("[leave] STILL RUNNING")
  love.event.quit(1)
end
