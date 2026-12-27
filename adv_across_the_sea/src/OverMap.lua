-- Something of ours drawn over the map and its people, under the text boxes,
-- by the map's own pixels.  The engine draws there what goes with a screen of
-- 240 by 160 around the player, moved to the middle of the wider one: that is
-- taken back first.
local OverMap = {}

local PLAYER_X, PLAYER_Y = 112, 72 -- where the player stands on the small screen

-- `engine`: FieldSheets and Player; `draw(camX, camY)`.
function OverMap.install(engine, draw)
  local sheets, player = engine.FieldSheets, engine.Player
  local drawOverlay = sheets.drawOverlay
  function sheets.drawOverlay(camX, camY, ...)
    love.graphics.push()
    love.graphics.translate(PLAYER_X - (player.px - camX), PLAYER_Y - (player.py - camY))
    draw(camX, camY)
    love.graphics.pop()
    return drawOverlay(camX, camY, ...)
  end
end

return OverMap
