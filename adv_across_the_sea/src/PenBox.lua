-- A POKéMON in its box, by the small picture of the team's screen: on the
-- sign of a pen (src/PenScreen.lua) and among those that a HONEY brings
-- (src/HoneyScreen.lua).  Who was never seen is a shape, and one that is still
-- to come is faint.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")

local PenBox = { SIZE = 32 }
PenBox.__index = PenBox

local C = PadPainter.COLORS
local FRAMES_A_SECOND = 4
local SHAPE = [[vec4 effect(vec4 color, Image image, vec2 at, vec2 screen) {
  return vec4(color.rgb, color.a * Texel(image, at).a);
}]]
local GREY, FAINT = { 0.55, 0.53, 0.5, 1 }, { 0.55, 0.53, 0.5, 0.45 }

-- `engine`: Pokemon; `pieces`: src/PadPieces.lua.
function PenBox.new(engine, pieces) return setmetatable({ engine = engine, pieces = pieces }, PenBox) end

function PenBox:drawBack(x, y, isOpen, isHeld)
  local size = PenBox.SIZE
  if isHeld then return self.pieces:drawHeld(x - 1, y - 1, size + 2, size + 2) end
  love.graphics.draw(self.pieces:box(size, size, isOpen and "ffffff" or C.wave, C.rule, 4), x, y)
end

-- `mon`: { species, isSeen }; `isOpen`: whether its group comes; `age`:
-- seconds, for the one under the cursor, which moves.
function PenBox:draw(mon, isOpen, x, y, age)
  self:drawBack(x, y, isOpen, age ~= nil)
  local icon = self.engine.Pokemon.icon(mon.species)
  if not icon then return end
  local isShape = not (mon.isSeen and isOpen)
  if isShape then
    self.shape = self.shape or love.graphics.newShader(SHAPE)
    love.graphics.setShader(self.shape)
    love.graphics.setColor(isOpen and GREY or FAINT)
  end
  local frame = age and not isShape and math.floor(age * FRAMES_A_SECOND) % icon.frames or 0
  love.graphics.draw(icon.image, icon.quads[frame], x, y - 3)
  love.graphics.setShader()
  love.graphics.setColor(1, 1, 1, 1)
end

return PenBox
