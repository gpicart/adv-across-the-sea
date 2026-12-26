-- Draws the POKéBLOCK CASE of the POKéPAD (src/PadPokeblocks.lua): the block
-- under the cursor with its flavours on the left, and all of them beside it.
local folder = (...):gsub("[^.]+$", "")
local ConditionGraph = require(folder .. "ConditionGraph")
local PadPainter = require(folder .. "PadPainter")
local PadPieces = require(folder .. "PadPieces")
local PassPainter = require(folder .. "PassPainter")
local PokeblockPictures = require(folder .. "PokeblockPictures")

local PokeblockScreen = {}
PokeblockScreen.__index = PokeblockScreen

local C, S, ink = PadPainter.COLORS, PadPainter.SCREEN, PadPainter.ink
local TITLE, EMPTY = "POKéBLOCK CASE", "There is no POKéBLOCK in the CASE."
local CARD = { x = 17, y = 34, width = 102, height = 94 }
local LIST = { x = 123, y = 34, width = 101, pitch = 15, seen = 6 }
local BLOCK = { x = 23, y = 38, across = 58 }
local FLAVORS = { "SPICY", "DRY", "SWEET", "BITTER", "SOUR" }
local ROW = { y = 65, pitch = 12, bar = 57, width = 40, most = 60 }
local INK = { word = ink("383c54", nil, true), chosen = ink("be2c2c", nil, true), soft = ink("5c5c6c", nil, true),
  name = ink("be2c2c", "e4d4ac", true), moving = ink("a0988c", nil, true) }
local KEYS = {
  list = { { "A", "Choose" }, { "SELECT", "Move" }, { "B", "Back" } },
  swap = { { "A", "Put it here" }, { "B", "Cancel" } },
  none = { { "B", "Back" } },
}

function PokeblockScreen.new(frame)
  return setmetatable({ frame = frame, pieces = PadPieces.new(frame.font), pictures = PokeblockPictures.new() },
    PokeblockScreen)
end

-- Without the word all of them end with.
function PokeblockScreen.short(name) return (name:gsub("%s*POK[^%s]*BLOCK$", "")) end

function PokeblockScreen:drawFlavor(index, value)
  local side, font = ConditionGraph.SIDES[index], self.frame.font
  local y, x = ROW.y + (index - 1) * ROW.pitch, CARD.x + 5
  self.looks = self.looks or {}
  self.looks[index] = self.looks[index] or ink(side.color, nil, true)
  local look = value > 0 and self.looks[index] or INK.moving
  font.draw(FLAVORS[index], x, y, look)
  love.graphics.draw(self.pieces:box(ROW.width, 5, "fff8e0", C.rule, 2), CARD.x + 41, y + 4)
  if value > 0 then
    love.graphics.setColor(PassPainter.color(side.color))
    local width = math.ceil((ROW.width - 2) * math.min(value, ROW.most) / ROW.most)
    love.graphics.rectangle("fill", CARD.x + 42, y + 5, width, 3)
    love.graphics.setColor(1, 1, 1, 1)
  end
  local text = tostring(value)
  font.draw(text, CARD.x + CARD.width - 4 - font.measure(text, look), y, look)
end

-- `block`: { name, color, level, feel, flavors }.
function PokeblockScreen:drawBlock(block)
  local font = self.frame.font
  self.pieces:drawCard(CARD.x, CARD.y, CARD.width, CARD.height)
  self.pictures:drawBig(block.color, BLOCK.x, BLOCK.y)
  font.draw(self.frame:fitted(PokeblockScreen.short(block.name), 60, INK.name), BLOCK.across, BLOCK.y - 2, INK.name)
  font.draw("Lv" .. block.level, BLOCK.across, BLOCK.y + 9, INK.word)
  font.draw("FEEL " .. block.feel, BLOCK.across + 26, BLOCK.y + 9, INK.soft)
  for index = 1, #FLAVORS do self:drawFlavor(index, block.flavors[index]) end
end

function PokeblockScreen:drawRow(view, index, y, right, isChosen)
  local block, font = view.blocks[index], self.frame.font
  local look = index == view.moving and INK.moving or isChosen and INK.chosen or INK.word
  self.pictures:drawSmall(block.color, LIST.x + 4, y + 3)
  font.draw(PokeblockScreen.short(block.name), LIST.x + 17, y + 1, look)
  local level = "Lv" .. block.level
  font.draw(level, right - 4 - font.measure(level, look), y + 1, look)
end

function PokeblockScreen:paint(view)
  local pieces, count = self.pieces, #view.blocks
  pieces:drawTitle(TITLE)
  if count == 0 then
    self.frame:middle(EMPTY, S.x, 74, S.width, INK.word)
    return pieces:drawKeys(KEYS.none)
  end
  pieces:drawTabs({ { name = ("%d/%d"):format(count, view.most) } }, 0)
  self:drawBlock(view.blocks[view.moving or view.chosen])
  pieces:drawList(LIST, count, view.chosen, function(...) self:drawRow(view, ...) end)
  pieces:drawKeys(view.moving and KEYS.swap or KEYS.list)
  if view.said then pieces:drawSaid(view.said, self.frame.age) end
end

function PokeblockScreen:draw(view)
  self.frame:draw(function() self:paint(view) end)
end

return PokeblockScreen
