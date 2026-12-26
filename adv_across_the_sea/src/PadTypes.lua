-- A type's badge, from the game's own sheet.  Asked for each time, because
-- Advance Fairy changes the sheet while a summary is drawn.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")

local PadTypes = {}

local SHEET = "rse/summary"
local OWN = 18 -- the game's own types end here
local PLATE, MARK = "e77bad", PadPainter.ink("ffffff", nil, true)

PadTypes.WIDTH, PadTypes.HEIGHT = 32, 16

-- `frame`: a type's number, or 18 and up for a contest's categories.
function PadTypes.draw(engine, frame, x, y)
  local sheet = engine.Kit.manifest(SHEET).moveTypes
  local image = engine.Kit.image(sheet.png)
  local quad = love.graphics.newQuad(0, frame * sheet.h, sheet.w, sheet.h, image:getDimensions())
  love.graphics.draw(image, quad, x, y)
end

-- A move's type.  One the game did not have is not on its sheet: it goes on
-- a plate.  `frame` is src/PadFrame.lua and `pieces` src/PadPieces.lua.
function PadTypes.drawBadge(engine, frame, pieces, number, x, y)
  if number < OWN then return PadTypes.draw(engine, number, x, y) end
  love.graphics.draw(pieces:box(PadTypes.WIDTH, 14, PLATE, PadPainter.shaded(PLATE, 0.7), 3), x, y + 1)
  frame:middle(engine.Types.name(number), x, y + 2, PadTypes.WIDTH, MARK)
end

return PadTypes
