-- The team, beside the BOXES: the first one apart and the other five in a
-- column, which is how the engine's cursor goes among them.
local folder = (...):gsub("[^.]+$", "")
local BoxItems = require(folder .. "BoxItems")
local PadPainter = require(folder .. "PadPainter")

local PadBoxTeam = {}
PadBoxTeam.__index = PadBoxTeam

local FIRST = { x = 89, y = 33, width = 50, height = 97 }
local REST = { x = 142, y = 33, width = 83, height = 18, pitch = 20 }
local MIDDLE = { first = 44, x = 14, y = 7 } -- of the picture, from the corner of its place
local NAME, ITEM = 30, 3
local C, SIX = PadPainter.COLORS, 6

-- `screen`: src/PadBoxScreen.lua, which draws a POKéMON.
function PadBoxTeam.new(screen) return setmetatable({ screen = screen }, PadBoxTeam) end

local function placeOf(slot)
  if slot == 1 then return FIRST.x, FIRST.y, FIRST.width, FIRST.height end
  return REST.x, REST.y + (slot - 2) * REST.pitch, REST.width, REST.height
end

function PadBoxTeam.middleOf(slot)
  local x, y, width = placeOf(slot)
  if slot == 1 then return x + width / 2, y + MIDDLE.first end
  return x + MIDDLE.x, y + MIDDLE.y
end

function PadBoxTeam:drawPlace(slot, isHere, isEmpty)
  local pieces = self.screen.pieces
  local x, y, width, height = placeOf(slot)
  if isHere then return pieces:drawHeld(x, y, width, height) end
  love.graphics.setColor(1, 1, 1, isEmpty and 0.45 or 1)
  love.graphics.draw(pieces:box(width, height, "f0e4c4", C.rule), x, y)
  love.graphics.setColor(1, 1, 1, 1)
end

function PadBoxTeam:drawName(mon, slot, isHere)
  local screen = self.screen
  local look = isHere and screen.INK.chosen or screen.INK.word
  local x, y, width = placeOf(slot)
  local name = screen.engine.Pokemon.displayName(mon)
  if slot == 1 then
    return screen.frame:middle(screen.frame:fitted(name, width - 4, look), x, y + 62, width, look)
  end
  screen.font.draw(screen.frame:fitted(name, width - NAME - 2, look), x + NAME, y + 2, look)
end

function PadBoxTeam:drawItem(mon, slot)
  local item = BoxItems.of(mon)
  local image = item and self.screen.items:of(self.screen.engine.ItemsData.toNumericId(item))
  if not image then return end
  local x, y = PadBoxTeam.middleOf(slot)
  love.graphics.draw(image, x + ITEM, y + ITEM)
end

function PadBoxTeam:draw(view)
  local team = view.team
  for slot = 1, SIX do self:drawPlace(slot, slot == team.cursor, team.mons[slot] == nil) end
  for slot = 1, SIX do
    local mon, isHere = team.mons[slot], slot == team.cursor
    if mon then
      local x, y = PadBoxTeam.middleOf(slot)
      local isUp = isHere and view.isBouncing and not view.holding
      self.screen:drawMon(mon, x, y - (isUp and 1 or 0), { isUp = isUp })
      self:drawName(mon, slot, isHere)
      if view.isItems and not (view.lifted and view.lifted.mon == mon) then self:drawItem(mon, slot) end
    end
  end
end

return PadBoxTeam
