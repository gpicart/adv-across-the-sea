-- A type's badge, from the game's own sheet.  Asked for each time, because
-- Advance Fairy changes the sheet while a summary is drawn.
local PadTypes = {}

local SHEET = "rse/summary"

PadTypes.WIDTH, PadTypes.HEIGHT = 32, 16

-- `frame`: a type's number, or 18 and up for a contest's categories.
function PadTypes.draw(engine, frame, x, y)
  local sheet = engine.Kit.manifest(SHEET).moveTypes
  local image = engine.Kit.image(sheet.png)
  local quad = love.graphics.newQuad(0, frame * sheet.h, sheet.w, sheet.h, image:getDimensions())
  love.graphics.draw(image, quad, x, y)
end

return PadTypes
