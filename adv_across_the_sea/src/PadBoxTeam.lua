-- The team, always in sight under the BOX: its six places are one more row of
-- the box, on the line at the bottom, so that a POKéMON goes from one to the
-- other without a door between them.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")

local PadBoxTeam = {}
PadBoxTeam.__index = PadBoxTeam

local S, C, SIX = PadPainter.SCREEN, PadPainter.COLORS, 6
local FOOT = S.y + S.height - S.bottom
local ROW = { x = 91, y = FOOT, wide = 22, high = S.bottom - 1 }
local HALF = 16 -- of a POKéMON's picture, which is wider than its place
local NAME = { x = S.x + 6, y = FOOT + 1, right = ROW.x + ROW.wide / 2 - HALF - 4 }
local FEET = 3 -- of the picture, under the middle of its place

-- `screen`: src/PadBoxScreen.lua, which draws a POKéMON.
function PadBoxTeam.new(screen) return setmetatable({ screen = screen }, PadBoxTeam) end

local function placeOf(slot) return ROW.x + (slot - 1) * ROW.wide, ROW.y end

function PadBoxTeam.middleOf(slot)
  local x, y = placeOf(slot)
  return x + ROW.wide / 2, y + FEET
end

function PadBoxTeam:drawPlace(slot, isHere, isEmpty)
  local pieces = self.screen.pieces
  local x, y = placeOf(slot)
  if isHere then return love.graphics.draw(pieces:box(ROW.wide + 1, ROW.high + 1, "fffbe6", "be2c2c"), x - 1, y - 1) end
  love.graphics.setColor(1, 1, 1, isEmpty and 0.6 or 1)
  love.graphics.draw(pieces:box(ROW.wide - 1, ROW.high - 1, isEmpty and C.band or "ecdcb0", C.bronze), x, y)
  love.graphics.setColor(1, 1, 1, 1)
end

function PadBoxTeam:drawName(count)
  local font, INK = self.screen.font, self.screen.INK
  local words = ("%d/%d"):format(count, SIX)
  font.draw("PARTY", NAME.x, NAME.y, INK.chosen)
  font.draw(words, NAME.right - font.measure(words, INK.word), NAME.y, INK.word)
end

-- `view.team`: { mons, cursor }, with no cursor while it is in the box.
function PadBoxTeam:draw(view)
  local team, screen = view.team, self.screen
  self:drawName(#team.mons)
  for slot = 1, SIX do self:drawPlace(slot, slot == team.cursor, team.mons[slot] == nil) end
  for slot = 1, SIX do
    local mon = team.mons[slot]
    if mon then
      local x, y = PadBoxTeam.middleOf(slot)
      local isUp = slot == team.cursor and view.isBouncing and not view.holding
      screen:drawMon(mon, x, y - (isUp and 1 or 0), { isUp = isUp, alpha = screen.alphaOf(view, mon) })
      screen.drawLock(view, mon, x - ROW.wide / 2 + 1, ROW.y + ROW.high - 2)
      if view.isItems then screen:drawItemMark(view, mon, x + ROW.wide / 2 - 1, ROW.y + ROW.high - 1) end
    end
  end
end

return PadBoxTeam
