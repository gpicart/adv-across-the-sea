-- Emerald's screen hides the cursor of PUT AWAY while it asks about a
-- decoration, with the player drawn beside it.  The engine shows it again after
-- a NO but not after a YES, and the next one is looked for without a cursor.
local PutAwayCursor = {}

-- `screen`: the engine's screen of decorations.
function PutAwayCursor.install(screen)
  local update = screen.update
  function screen.update(...)
    local mode = screen.mode
    if mode and screen.state == "putaway" then
      mode.hideCursor, mode.avatarDX, mode.avatarDY = false, nil, nil
    end
    return update(...)
  end
end

return PutAwayCursor
