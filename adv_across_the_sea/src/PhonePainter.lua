-- The still parts of the PHONE, painted once: the POKéPAD's cover with the
-- frame of a contact's card, the window's sky and the marks of the list.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PassPainter = require(folder .. "PassPainter")

local PhonePainter = {}

local C = PadPainter.COLORS
-- On the screen: the card, and the window in it.
PhonePainter.CARD = { x = 118, y = 33, width = 105, height = 95 }
PhonePainter.WINDOW = { x = 122, y = 37, width = 97, height = 58 }
PhonePainter.ROW = { x = 16, y = 33, width = 98, height = 16 }

local SKY = { "96cef0", "a4d6f2", "b2def4", "c2e6f6", "d2ecf8" }
local MARKS = { news = { "3c1014", "e83c38", "ff9a8c" }, ready = { "18482c", "3ca05c", "98e0a8" } }
-- A mark: 1 its edge, 2 its body, 3 where it shines.
local DOT = { "0011100", "0122210", "1233221", "1232221", "1222221", "0122210", "0011100" }

function PhonePainter.sky()
  local size = PhonePainter.WINDOW
  local on = PassPainter.new(size.width, size.height)
  on:bands(SKY, 0, size.height)
  for y = 0, size.height - 1 do
    local x = 40 - math.floor(y / 2)
    on:rect("d6eefa", x, y, 3, 1)
    on:rect("d6eefa", x + 9, y, 2, 1)
  end
  return on:image()
end

function PhonePainter.card()
  local size, window = PhonePainter.CARD, PhonePainter.WINDOW
  local on = PassPainter.new(size.width, size.height)
  on:box(C.rule, 0, 0, size.width, size.height)
  on:box("f0e4c4", 1, 1, size.width - 2, size.height - 2)
  local x, y = window.x - size.x, window.y - size.y
  on:rect(C.deep, x - 1, y - 1, window.width + 2, window.height + 2)
  return on:image()
end

-- What the cursor is on.
function PhonePainter.held()
  local size = PhonePainter.ROW
  local on = PassPainter.new(size.width, size.height)
  on:box(C.bronze, 0, 0, size.width, size.height)
  on:box("fff4c8", 1, 1, size.width - 2, size.height - 2)
  return on:image()
end

function PhonePainter.mark(kind)
  local on = PassPainter.new(#DOT, #DOT)
  for line, row in ipairs(DOT) do
    for column = 1, #row do
      local color = MARKS[kind][tonumber(row:sub(column, column))]
      if color then on:rect(color, column - 1, line - 1, 1, 1) end
    end
  end
  return on:image()
end

function PhonePainter.all()
  return {
    cover = PadPainter.cover(), sky = PhonePainter.sky(), card = PhonePainter.card(), held = PhonePainter.held(),
    marks = { news = PhonePainter.mark("news"), ready = PhonePainter.mark("ready") },
  }
end

return PhonePainter
