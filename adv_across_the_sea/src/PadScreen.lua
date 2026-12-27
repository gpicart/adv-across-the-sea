-- Draws the tiles of the POKéPAD: a page of them on the cover
-- (src/PadFrame.lua), and the line of words at the bottom.
local folder = (...):gsub("[^.]+$", "")
local PadFrame = require(folder .. "PadFrame")
local PadPages = require(folder .. "PadPages")
local PadPainter = require(folder .. "PadPainter")
local PadTiles = require(folder .. "PadTiles")
local PassPainter = require(folder .. "PassPainter")

local PadScreen = {}
PadScreen.__index = PadScreen

local S, C, INK, FOOT = PadPainter.SCREEN, PadPainter.COLORS, PadFrame.INK, PadFrame.FOOT
-- Where the first tile is and how far the next, by the columns of the page.
local ACROSS = { [5] = { first = S.x + 6, pitch = 42 }, [6] = { first = S.x + 5, pitch = 35 } }
local TOP, DOWN = S.y + 22, 48
local SHINE = 0.5 -- seconds between one look of the cursor and the other

-- `groups`: the tiles there can be, START's unless told.
function PadScreen.new(frame, groups)
  return setmetatable({ frame = frame, groups = groups }, PadScreen)
end

-- Under the middle of its tile, but never off the paper.  A tile with `room`
-- may be wider than its column.
function PadScreen:drawName(tile, x, y, look, room)
  local words = self.frame:fitted(tile.name, tile.room or room, look)
  local over = (self.frame.font.measure(words, look) - PadPainter.TILE.width) / 2
  self.frame.font.draw(words, math.max(S.x + 1, math.floor(x - over) + (tile.aside or 0)), y, look)
end

function PadScreen:drawTile(place, held, isChosen, columns)
  local art, frame, across = self.art, self.frame, ACROSS[columns]
  local x = across.first + (place - 1) % columns * across.pitch
  local y = TOP + math.floor((place - 1) / columns) * DOWN
  if not held then return love.graphics.draw(art.pocket, x, y) end
  if isChosen then
    local look, margin = art.rings[math.floor(frame.age / SHINE) % 2 + 1], PadPainter.RING.margin
    love.graphics.draw(look, x - margin, y - margin)
  end
  love.graphics.draw(art.tiles[held.tile.icon], x, y)
  self:drawName(held.tile, x, y + PadPainter.TILE.height + 1, isChosen and INK.chosen or INK.name, across.pitch)
end

-- A dot for each page, at the right of the bottom line.
local function drawPips(count, current)
  if count == 1 then return end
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
  local columns = PadPages.columnsOf(page)
  self.frame:drawTop(view.title)
  for place = 1, columns * PadTiles.LINES do
    if number == nil or number == 1 or page[place] then
      self:drawTile(place, page[place], place == chosen, columns)
    end
  end
  if view.question then return self.frame:drawQuestion(view.question) end
  if page[chosen] then self.frame:drawWords(view.words or page[chosen].tile.hint) end
  drawPips(#view.pages.pages, number)
end

-- `view`: pages (src/PadPages.lua), entry, the one under the cursor, `words`
-- in place of its hint, `title` in place of the region's name, and `question`
-- when there is one.
function PadScreen:draw(view)
  self.art = self.art or PadPainter.all(self.groups)
  self.frame:draw(function() self:paint(view) end)
end

return PadScreen
