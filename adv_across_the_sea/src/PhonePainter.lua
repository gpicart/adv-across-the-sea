-- The still parts of the PHONE, painted once: the POKéPAD's cover with the
-- frame of a contact's card, the window's sky, the tabs and the marks of the
-- list.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PassPainter = require(folder .. "PassPainter")
local PhoneIcons = require(folder .. "PhoneIcons")

local PhonePainter = {}

local S, C, round = PadPainter.SCREEN, PadPainter.COLORS, PadPainter.round
-- On the screen: the card, and the window in it.
PhonePainter.CARD = { x = 118, y = 33, width = 105, height = 95 }
PhonePainter.WINDOW = { x = 122, y = 37, width = 97, height = 58 }
-- The strip of the tabs, the open one and how much a closed one takes; the bar
-- with the name of an open road; and the first row of the list, without it.
PhonePainter.STRIP = { x = S.x, y = S.y + S.top + 2, width = 102, height = 16 }
PhonePainter.TAB = { x = 15, y = 31, width = 58, height = 18, closed = 20 }
PhonePainter.ROAD = { x = 16, y = 51, width = 98, height = 15 }
PhonePainter.ROW = { x = 16, y = 50, width = 98, height = 16 }

local SKY = { "96cef0", "a4d6f2", "b2def4", "c2e6f6", "d2ecf8" }
local MARKS = { news = { "3c1014", "e83c38", "ff9a8c" }, ready = { "18482c", "3ca05c", "98e0a8" },
  ask = { "5c3408", "f0a828", "ffe09c" } }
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

function PhonePainter.strip()
  local size = PhonePainter.STRIP
  local on = PassPainter.new(size.width, size.height + 1)
  on:rect(C.wave, 0, 0, size.width, size.height)
  on:rect(C.rule, 0, size.height, size.width, 1)
  return on:image()
end

-- The open tab, which goes on into the page.
function PhonePainter.tab()
  local size = PhonePainter.TAB
  local on = PassPainter.new(size.width, size.height)
  round(on, C.bronze, 0, 0, size.width, size.height + 4, 3)
  round(on, C.paper, 1, 1, size.width - 2, size.height + 4, 2)
  on:rect(C.brass, 3, 1, size.width - 6, 1)
  return on:image()
end

function PhonePainter.road()
  local size = PhonePainter.ROAD
  local on = PassPainter.new(size.width, size.height)
  round(on, C.deep, 0, 0, size.width, size.height, 3)
  round(on, C.navy, 1, 1, size.width - 2, size.height - 2, 2)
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
  local icons, marks = {}, {}
  for id, icon in pairs(PhoneIcons) do icons[id] = PadPainter.picture(icon) end
  for kind in pairs(MARKS) do marks[kind] = PhonePainter.mark(kind) end
  return {
    cover = PadPainter.cover(), sky = PhonePainter.sky(), card = PhonePainter.card(), held = PhonePainter.held(),
    strip = PhonePainter.strip(), tab = PhonePainter.tab(), road = PhonePainter.road(), icons = icons, marks = marks,
  }
end

return PhonePainter
