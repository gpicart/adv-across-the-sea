-- The page of a pen's sign, with the look of the POKéPAD: two groups at a
-- time, each POKéMON in its box (src/PenBox.lua).
local folder = (...):gsub("[^.]+$", "")
local PadFrame = require(folder .. "PadFrame")
local PadPainter = require(folder .. "PadPainter")
local PadPieces = require(folder .. "PadPieces")
local PenBox = require(folder .. "PenBox")

local PenScreen = {}
PenScreen.__index = PenScreen

PenScreen.SEEN = 2 -- groups in sight

local S, C, ink = PadPainter.SCREEN, PadPainter.COLORS, PadPainter.ink
local HEAD, NOTE, RARE = ink("383c54", nil, true), ink("8c8468", nil, true), ink("be2c2c", nil, true)
local GRID = { x = 16, y = 31, width = 197, pitch = 33, group = 50, top = 14 }
local BAR = { x = S.x + S.width - 5, y = 34, height = 90 }

function PenScreen.new(engine)
  local frame = PadFrame.new(engine.Font, nil, function(share) engine.Renderer.battleDim = share end)
  local pieces = PadPieces.new(frame.font)
  return setmetatable({ frame = frame, pieces = pieces, boxes = PenBox.new(engine, pieces) }, PenScreen)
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
    self.boxes:draw(mon, group.isOpen, GRID.x + (slot - 1) * GRID.pitch, y + GRID.top,
      slot == held and self.frame.age or nil)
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
