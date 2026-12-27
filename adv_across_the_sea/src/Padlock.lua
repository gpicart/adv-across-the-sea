-- The padlock of REGION LOCK: a small one for lists, a big one for over a
-- picture, and Emerald's team with it on whom it keeps out.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PassPainter = require(folder .. "PassPainter")

local Padlock = {}

local SMALL = { colors = { k = "3c2010", s = "d4dcec", b = "f8cc58", d = "c08828", h = "543614" }, rows = {
  "..kkkkk..", ".ksssssk.", ".ksk.ksk.", ".ksk.ksk.", "kkkkkkkkk", "kbbbbbbdk", "kbbbhbbdk", "kbbbhbbdk", "kbddddddk",
  "kkkkkkkkk" } }
local BIG = { width = 32, height = 36, body = 15 } -- where the body starts
local STEEL = { "2c3448", "aebad0", "e8eef8", "76849e" }
local BRASS = { "4c2c0c", "daa640", "f8dc82", "b07c28", "8c5c18" }
-- Emerald's six places: the middle of each POKéMON's picture.
local PLACES = { { 16, 40 }, { 104, 18 }, { 104, 42 }, { 104, 66 }, { 104, 90 }, { 104, 114 } }
local VEIL = { 0.10, 0.12, 0.24, 0.55 }

local function clear(on, x, y, width, height)
  for column = x, x + width - 1 do
    for line = y, y + height - 1 do on.data:setPixel(column, line, 0, 0, 0, 0) end
  end
end

-- A ring with its light on the left, open below.
local function shackle(on)
  PadPainter.round(on, STEEL[1], 6, 0, 20, 24, 10)
  PadPainter.round(on, STEEL[2], 7, 1, 18, 23, 9)
  on:rect(STEEL[3], 8, 8, 1, 10)
  on:rect(STEEL[3], 12, 2, 6, 1)
  on:rect(STEEL[4], 23, 8, 2, 10)
  PadPainter.round(on, STEEL[1], 10, 4, 12, 20, 6)
  for line = 0, 19 do
    local inset = line < 5 and 5 - line or 1
    if line > 0 then clear(on, 10 + inset, 4 + line, 12 - inset * 2, 1) end
  end
end

local function body(on)
  local top, height = BIG.body, BIG.height - BIG.body
  PadPainter.round(on, BRASS[1], 1, top, 30, height, 4)
  PadPainter.round(on, BRASS[2], 2, top + 1, 28, height - 2, 3)
  on:rect(BRASS[3], 4, top + 1, 24, 2)
  on:rect(BRASS[3], 2, top + 4, 1, height - 9)
  on:rect(BRASS[4], 4, top + height - 6, 24, 3)
  on:rect(BRASS[5], 4, top + height - 3, 24, 1)
  PadPainter.round(on, BRASS[1], 12, top + 5, 8, 7, 3)
  on:rect(BRASS[1], 14, top + 11, 4, 5)
  on:rect(BRASS[5], 13, top + 6, 2, 1)
end

function Padlock.small()
  Padlock.little = Padlock.little or PadPainter.picture(SMALL)
  return Padlock.little
end

function Padlock.big()
  if not Padlock.large then
    local on = PassPainter.new(BIG.width, BIG.height)
    shackle(on)
    body(on)
    Padlock.large = on:image()
  end
  return Padlock.large
end

-- Over a picture, which goes dark.
function Padlock.over(x, y, width, height)
  love.graphics.setColor(VEIL)
  love.graphics.rectangle("fill", x, y, width, height)
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(Padlock.big(), x + math.floor((width - BIG.width) / 2), y + math.floor((height - BIG.height) / 2))
end

-- After Emerald has drawn its team.
function Padlock.onTeam(team, limit)
  for place, mon in ipairs(team) do
    if PLACES[place] and limit:locks(mon) then
      love.graphics.draw(Padlock.small(), PLACES[place][1] + 6, PLACES[place][2] + 4)
    end
  end
end

return Padlock
