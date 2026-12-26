-- Draws the tiles of the POKéPAD: a page of them on the cover
-- (src/PadFrame.lua), and the line of words at the bottom.
local folder = (...):gsub("[^.]+$", "")
local PadFrame = require(folder .. "PadFrame")
local PadPainter = require(folder .. "PadPainter")
local PadTiles = require(folder .. "PadTiles")
local PassPainter = require(folder .. "PassPainter")

local PadScreen = {}
PadScreen.__index = PadScreen

local S, C, INK, FOOT = PadPainter.SCREEN, PadPainter.COLORS, PadFrame.INK, PadFrame.FOOT
local FIRST, PITCH = { x = S.x + 6, y = S.y + 22 }, { x = 42, y = 48 }
local SHINE = 0.5 -- seconds between one look of the cursor and the other

function PadScreen.new(frame)
  return setmetatable({ frame = frame }, PadScreen)
end

function PadScreen:drawTile(place, held, isChosen)
  local art, frame = self.art, self.frame
  local x = FIRST.x + (place - 1) % PadTiles.COLUMNS * PITCH.x
  local y = FIRST.y + math.floor((place - 1) / PadTiles.COLUMNS) * PITCH.y
  if not held then return love.graphics.draw(art.pocket, x, y) end
  if isChosen then
    local look, margin = art.rings[math.floor(frame.age / SHINE) % 2 + 1], PadPainter.RING.margin
    love.graphics.draw(look, x - margin, y - margin)
  end
  love.graphics.draw(art.tiles[held.tile.icon], x, y)
  frame:middle(frame:fitted(held.tile.name, PITCH.x, INK.name), x, y + PadPainter.TILE.height + 1,
    PadPainter.TILE.width, isChosen and INK.chosen or INK.name)
end

-- A dot for each page, at the right of the bottom line.
local function drawPips(count, current)
  for number = 1, count do
    local x = S.x + S.width - 6 - (count - number + 1) * 7
    love.graphics.setColor(PassPainter.color(number == current and C.brass or C.rule))
    love.graphics.rectangle("fill", x + 1, FOOT + 5, 3, 5)
    love.graphics.rectangle("fill", x, FOOT + 6, 5, 3)
  end
  love.graphics.setColor(1, 1, 1, 1)
end

function PadScreen:paint(view)
  local number, chosen = view.pages:find(view.entry)
  local page = view.pages.pages[number or 1]
  self.frame:drawTop()
  for place = 1, PadTiles.COLUMNS * PadTiles.LINES do
    if number == nil or number == 1 or page[place] then self:drawTile(place, page[place], place == chosen) end
  end
  if view.question then return self.frame:drawQuestion(view.question) end
  if page[chosen] then self.frame:drawWords(view.words or page[chosen].tile.hint) end
  drawPips(#view.pages.pages, number)
end

-- `view`: pages (src/PadPages.lua), entry, the one under the cursor, `words`
-- in place of its hint, and `question` when there is one.
function PadScreen:draw(view)
  self.art = self.art or PadPainter.all()
  self.frame:draw(function() self:paint(view) end)
end

return PadScreen
