-- The fourteen BOXES at once, to choose one: each with its wallpaper, a dot
-- for every POKéMON in it and its number.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PadPieces = require(folder .. "PadPieces")

local PadBoxPicker = {}
PadBoxPicker.__index = PadBoxPicker

local COLUMNS, SLOTS, ACROSS = 5, 30, 6
local CELL = { x = 90, y = 34, wide = 27, high = 32, width = 25, height = 30 }
local VIEW = { x = 2, y = 2, width = 21, height = 17 }
local DOT = { x = 4, y = 4, pitch = 3, size = 2 }
local C = PadPainter.COLORS

-- `screen`: src/PadBoxScreen.lua, which draws a wallpaper.
function PadBoxPicker.new(screen) return setmetatable({ screen = screen }, PadBoxPicker) end

-- The one over or under another, round to the other end of the column.
function PadBoxPicker.beside(chosen, by, total)
  local column, rows = (chosen - 1) % COLUMNS, math.ceil(total / COLUMNS)
  local row = math.floor((chosen - 1) / COLUMNS)
  repeat row = (row + by) % rows until row * COLUMNS + column + 1 <= total
  return row * COLUMNS + column + 1
end

-- White with a dark side, to be seen on every wallpaper.
local function drawDots(box, x, y)
  for slot = 1, SLOTS do
    if box.mons[slot] then
      local left = x + DOT.x + (slot - 1) % ACROSS * DOT.pitch
      local top = y + DOT.y + math.floor((slot - 1) / ACROSS) * DOT.pitch
      love.graphics.setColor(0.13, 0.14, 0.23, 1)
      love.graphics.rectangle("fill", left, top, DOT.size, DOT.size)
      love.graphics.setColor(1, 0.95, 0.6, 1)
      love.graphics.rectangle("fill", left, top, 1, 1)
    end
  end
  love.graphics.setColor(1, 1, 1, 1)
end

function PadBoxPicker:drawBox(box, index, isChosen)
  local screen, line = self.screen, math.floor((index - 1) / COLUMNS)
  local x, y = CELL.x + (index - 1) % COLUMNS * CELL.wide, CELL.y + line * CELL.high
  if isChosen then screen.pieces:drawHeld(x, y, CELL.width, CELL.height)
  else screen.pieces:drawCard(x, y, CELL.width, CELL.height) end
  love.graphics.draw(screen.pieces:box(VIEW.width, VIEW.height, C.rule, isChosen and C.bronze or "8c8468", 2),
    x + VIEW.x, y + VIEW.y)
  PadPieces.within(x + VIEW.x + 1, y + VIEW.y + 1, VIEW.width - 2, VIEW.height - 2, function()
    screen:drawWallpaper(box.wallpaper, x + VIEW.x - 40, y + VIEW.y - 40)
  end)
  drawDots(box, x, y)
  local look = isChosen and screen.INK.chosen or screen.INK.word
  screen.frame:middle(tostring(index), x, y + VIEW.y + VIEW.height - 2, CELL.width, look)
end

function PadBoxPicker:draw(picker)
  for index, box in ipairs(picker.boxes) do self:drawBox(box, index, index == picker.chosen) end
end

return PadBoxPicker
