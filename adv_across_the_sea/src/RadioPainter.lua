-- The still parts of the RADIO, painted once: the dial and, by region, the
-- studio with its desk and its microphone.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PassPainter = require(folder .. "PassPainter")
local TodayPainter = require(folder .. "TodayPainter")

local RadioPainter = {}

local S, C, round = PadPainter.SCREEN, PadPainter.COLORS, PadPainter.round
-- On the screen: the strip of the dial, and the window of the studio, whose
-- desk covers what is under it.
RadioPainter.DIAL = { x = S.x, y = S.y + S.top, width = S.width, height = 24, first = 4, last = 21, left = 11,
  pitch = 11.4 }
RadioPainter.STUDIO = { x = 19, y = 56, width = 68, height = 70, desk = 57 }
RadioPainter.LIVE = { x = 24, y = 115, width = 29, height = 8 }
RadioPainter.QUIET = "8c8064" -- the studio where nobody is

local GLASS = { edge = "101a38", shine = "1c2c5c", tick = "607cbe", long = "f8dc82" }
local WALL, FOAM = { 1.28, 1.12, 1, 0.88 }, 0.8 -- the light of each quarter of the wall, and of its foam
local WOOD = { edge = "543614", top = "b87c34", front = "8a5a20" }
local STEEL = { edge = "24223a", light = "e8eef8", body = "a8b4cc", dark = "6c7894" }

-- Where a number is on the dial, from its left.
function RadioPainter.at(number)
  local size = RadioPainter.DIAL
  return math.floor(size.left + (number - size.first) * size.pitch)
end

function RadioPainter.dial()
  local size = RadioPainter.DIAL
  local on = PassPainter.new(size.width, size.height + 1)
  on:rect(C.wave, 0, 0, size.width, size.height)
  on:rect(C.rule, 0, size.height, size.width, 1)
  round(on, C.brown, 5, 2, size.width - 10, 20, 4)
  round(on, C.brass, 6, 3, size.width - 12, 18, 3)
  round(on, GLASS.edge, 7, 4, size.width - 14, 16, 2)
  on:rect(GLASS.shine, 9, 5, size.width - 18, 6)
  for half = size.first * 2, size.last * 2 do
    local isLong = half % 10 == 0
    on:rect(isLong and GLASS.long or GLASS.tick, RadioPainter.at(half / 2), isLong and 6 or 8, 1, isLong and 5 or 3)
  end
  return on:image()
end

local function microphone(on, x, y)
  on:rect(STEEL.edge, x, y, 10, 13)
  on:rect(STEEL.edge, x + 1, y - 1, 8, 15)
  on:rect(STEEL.body, x + 1, y + 1, 8, 11)
  on:rect(STEEL.light, x + 2, y + 1, 2, 9)
  for line = 0, 4 do on:rect(STEEL.dark, x + 1, y + 2 + line * 2, 8, 1) end
  on:rect(STEEL.edge, x + 3, y + 14, 4, 5)
  on:rect(STEEL.edge, x, y + 19, 11, 3)
  on:rect(STEEL.dark, x + 4, y + 14, 1, 5)
end

-- The wall behind who speaks, with its brass frame.
function RadioPainter.wall(hex)
  local size = RadioPainter.STUDIO
  local on = PassPainter.new(size.width + 4, size.height + 4)
  round(on, C.brown, 0, 0, size.width + 4, size.height + 4, 4)
  round(on, C.brass, 1, 1, size.width + 2, size.height + 2, 3)
  round(on, C.deep, 2, 2, size.width, size.height, 2)
  for quarter, light in ipairs(WALL) do
    on:rect(PadPainter.shaded(hex, light), 3, 3 + (quarter - 1) * 17, size.width - 2, 17)
  end
  for line = 0, 16 do
    for column = line % 2, 15, 2 do on:rect(PadPainter.shaded(hex, FOAM), 4 + column * 4, 4 + line * 3, 3, 2) end
  end
  return on:image()
end

-- What is in front of them.
function RadioPainter.desk()
  local size = RadioPainter.STUDIO
  local on = PassPainter.new(size.width, size.height)
  on:rect(WOOD.edge, 1, size.desk, size.width - 2, 1)
  on:rect(WOOD.top, 1, size.desk + 1, size.width - 2, 3)
  on:rect(WOOD.front, 1, size.desk + 4, size.width - 2, size.height - size.desk - 5)
  microphone(on, 51, 40)
  on:rect(STEEL.edge, 4, size.desk + 1, 31, 10)
  return on:image()
end

function RadioPainter.all()
  local walls = { quiet = RadioPainter.wall(RadioPainter.QUIET) }
  for id, region in pairs(TodayPainter.REGIONS) do walls[id] = RadioPainter.wall(region.color) end
  return { dial = RadioPainter.dial(), desk = RadioPainter.desk(), walls = walls }
end

return RadioPainter
