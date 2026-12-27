-- A type's badge, from the game's own sheet.  A type of another mod's, as
-- FAIRY, has the number of a contest's category there, so it is painted here
-- as the sheet's are.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PassPainter = require(folder .. "PassPainter")

local PadTypes = {}

local SHEET = "rse/summary"
local OWN = 18 -- the game's own types end here
local PLATE = { fill = "e77bad", light = "ffbdd6", dark = "a54273", top = 1, bottom = 14 }
local MARK = PadPainter.ink("ffffff", "847b73", true)

PadTypes.WIDTH, PadTypes.HEIGHT = 32, 16

-- `frame`: a type's number, or 18 and up for a contest's categories.
function PadTypes.draw(engine, frame, x, y)
  local sheet = engine.Kit.manifest(SHEET).moveTypes
  local image = engine.Kit.image(sheet.png)
  local quad = love.graphics.newQuad(0, frame * sheet.h, sheet.w, sheet.h, image:getDimensions())
  love.graphics.draw(image, quad, x, y)
end

-- Lit on top and dark at the bottom, round both ends, with its corners off.
local function plate()
  local on, width = PassPainter.new(PadTypes.WIDTH, PadTypes.HEIGHT), PadTypes.WIDTH
  on:rect(PLATE.light, 0, PLATE.top + 1, width, 1)
  on:rect(PLATE.dark, 0, PLATE.bottom - 1, width, 1)
  on:rect(PLATE.fill, 0, PLATE.top + 2, width, PLATE.bottom - PLATE.top - 3)
  on:rect(PLATE.fill, 1, PLATE.top + 1, width - 2, PLATE.bottom - PLATE.top - 1)
  on:rect(PLATE.light, 1, PLATE.top, width - 2, 1)
  on:rect(PLATE.dark, 1, PLATE.bottom, width - 2, 1)
  return on:image()
end

-- A type, whoever brought it.  `frame` is src/PadFrame.lua.
function PadTypes.drawBadge(engine, frame, number, x, y)
  if number < OWN then return PadTypes.draw(engine, number, x, y) end
  PadTypes.plate = PadTypes.plate or plate()
  love.graphics.draw(PadTypes.plate, x, y)
  frame:middle(engine.Types.name(number), x + 1, y, PadTypes.WIDTH, MARK)
end

return PadTypes
