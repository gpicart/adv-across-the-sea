-- A scene of ours that lasts some frames, while the script that asked for it
-- waits (the step `watch` of src/OwnScripts.lua).
local SceneFrames = {}

-- Runs `each(frame)` from 1 to `frames`, and then `finish()`.  `engine`:
-- Natives and Task.
function SceneFrames.play(engine, ctx, frames, each, finish)
  local frame, isOver = 0, false
  engine.Natives.awaitState(ctx, function() return isOver end)
  engine.Task.spawn(function()
    frame = frame + 1
    each(frame)
    if frame < frames then return false end
    finish()
    isOver = true
    return true
  end)
  return false
end

return SceneFrames
