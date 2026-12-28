-- Something of ours drawn over the map and its people, under the text boxes,
-- by the map's own pixels.  The engine draws there what goes with a screen of
-- 240 by 160 around the player, moved to the middle of the wider one: that is
-- taken back first.
local OverMap = {}

local PLAYER_X, PLAYER_Y = 112, 72 -- where the player stands on the small screen
local CELL, WIDTH, HEIGHT = 16, 240, 160

-- The { x, y } of the map by a corner of the screen, up on the left (`side` -1)
-- or on the right (1), `margin` pixels from both edges.  `engine`: FieldView
-- and Player.
function OverMap.corner(engine, side, margin)
  local view, player = engine.FieldView, engine.Player
  local width, height = view._viewW or WIDTH, view._viewH or HEIGHT
  return { x = player.cellX * CELL + CELL / 2 + side * (width / 2 - margin),
    y = player.cellY * CELL + CELL / 2 - height / 2 + margin }
end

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
