-- The page of a pen's sign, with the look of the POKéPAD: two groups at a
-- time, each POKéMON in its box by the small picture of the team's screen.
-- Who was never seen is a shape, and a group that is still to come is faint.
local folder = (...):gsub("[^.]+$", "")
local PadFrame = require(folder .. "PadFrame")
local PadPainter = require(folder .. "PadPainter")
local PadPieces = require(folder .. "PadPieces")

local PenScreen = {}
PenScreen.__index = PenScreen

PenScreen.SEEN = 2 -- groups in sight

local S, C, ink = PadPainter.SCREEN, PadPainter.COLORS, PadPainter.ink
local HEAD, NOTE, RARE = ink("383c54", nil, true), ink("8c8468", nil, true), ink("be2c2c", nil, true)
local GRID = { x = 16, y = 31, width = 197, pitch = 33, group = 50, box = 32, top = 14 }
local BAR = { x = S.x + S.width - 5, y = 34, height = 90 }
local FRAMES_A_SECOND = 4
local SHAPE = [[vec4 effect(vec4 color, Image image, vec2 at, vec2 screen) {
  return vec4(color.rgb, color.a * Texel(image, at).a);
}]]
local GREY, FAINT = { 0.55, 0.53, 0.5, 1 }, { 0.55, 0.53, 0.5, 0.45 }

function PenScreen.new(engine)
  local frame = PadFrame.new(engine.Font, nil, function(share) engine.Renderer.battleDim = share end)
  return setmetatable({ engine = engine, frame = frame, pieces = PadPieces.new(frame.font) }, PenScreen)
end

function PenScreen:drawMon(mon, group, x, y, isHeld)
  if isHeld then
    self.pieces:drawHeld(x - 1, y - 1, GRID.box + 2, GRID.box + 2)
  else
    love.graphics.draw(self.pieces:box(GRID.box, GRID.box, group.isOpen and "ffffff" or C.wave, C.rule, 4), x, y)
  end
  local icon = self.engine.Pokemon.icon(mon.species)
  if not icon then return end
  local isShape = not (mon.isSeen and group.isOpen)
  if isShape then
    self.shape = self.shape or love.graphics.newShader(SHAPE)
    love.graphics.setShader(self.shape)
    love.graphics.setColor(group.isOpen and GREY or FAINT)
  end
  local frame = isHeld and not isShape and math.floor(self.frame.age * FRAMES_A_SECOND) % icon.frames or 0
  love.graphics.draw(icon.image, icon.quads[frame], x, y - 3)
  love.graphics.setShader()
  love.graphics.setColor(1, 1, 1, 1)
end

function PenScreen:drawRight(text, x, y, look)
  local font = self.frame.font
  font.draw(text, x - font.measure(text, look), y, look)
end

function PenScreen:drawGroup(group, y, held)
  self.frame.font.draw(group.name, GRID.x + 1, y, HEAD)
  local note = not group.isOpen and "NOT YET" or group.isRare and "RARE" or "COMMON"
  self:drawRight(note, GRID.x + GRID.width, y, note == "RARE" and RARE or NOTE)
  for slot, mon in ipairs(group.mons) do
    self:drawMon(mon, group, GRID.x + (slot - 1) * GRID.pitch, y + GRID.top, slot == held)
  end
end

-- `view`: { groups, chance, above, group, slot, word }.
function PenScreen:draw(view)
  self.frame:draw(function()
    local right = S.x + S.width - 6
    self.pieces:drawTitle("THE PEN")
    self:drawRight("RARE " .. view.chance .. " in 100", right, S.y + 1, PadFrame.INK.time)
    for line = 1, PenScreen.SEEN do
      local index = view.above + line
      self:drawGroup(view.groups[index], GRID.y + (line - 1) * GRID.group, index == view.group and view.slot)
    end
    PadPieces.drawBar(BAR.x, BAR.y, BAR.height, #view.groups, PenScreen.SEEN, view.above)
    self.pieces:drawKeys({ { "B", "Back" } })
    self:drawRight(view.word, right, PadFrame.FOOT + 1, HEAD)
  end)
end

return PenScreen
