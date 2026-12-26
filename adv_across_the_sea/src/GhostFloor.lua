-- The floor of Ecruteak's GYM: boards around the dark, and a way over it
-- that is not seen.  Who steps anywhere else falls, and comes
-- back in by the door.
--
--   I  boards   p  the way   .  the dark
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local GhostFloor = {}

GhostFloor.TOP = 2 -- the first row, below the wall
GhostFloor.ROWS = {
  "IIIIIIIIII",
  "IIIIIIIIII",
  "IIIIIIIIII",
  "II...p..II",
  "IIpp.pIpII",
  "II....p.II",
  "IIIpppp.II",
  "II.p....II",
  "II.ppppIII",
  "II.p..p.II",
  "II.pppp.II",
  "II....p.II",
  "IIpIppp.II",
  "IIIIIIIIII",
  "IIIIIIIIII",
  "IIIIIIIIII",
  "IIIIIIIIII",
}

local NIGHT = { { 41, 33, 74 }, { 57, 49, 99 }, { 74, 66, 123 }, { 99, 90, 156 } }
local DEPTH = { 24, 16, 49 }
local LIP = { { 90, 66, 82 }, { 57, 41, 66 } }
local GLINT = { 140, 132, 198 }
local FLAME = { { 255, 255, 231 }, { 255, 222, 115 }, { 247, 148, 66 } }
local WAX, IRON = { { 255, 247, 222 }, { 206, 189, 189 } }, { { 140, 132, 165 }, { 74, 66, 107 } }

function GhostFloor.letter(x, y)
  local row = GhostFloor.ROWS[y - GhostFloor.TOP + 1]
  return row and row:sub(x + 1, x + 1) or ""
end

-- Every cell where the player falls.
function GhostFloor.falls()
  local out = {}
  for line, row in ipairs(GhostFloor.ROWS) do
    for column = 1, #row do
      if row:sub(column, column) == "." then out[#out + 1] = { column - 1, GhostFloor.TOP + line - 1 } end
    end
  end
  return out
end

-- Mist that goes round, darker or lighter.
local function mist(x, y)
  local wave = math.sin(x / 19 + Pixels.rough(y, 4, 40) * 2.4) + math.sin(y / 13 + Pixels.rough(x, 7, 52) * 2.2)
  return Pixels.tone(NIGHT, (wave + 2) / 4, x, y, 0.5)
end

-- What is seen on a cell of the dark; the way has a glint or two.
local function dark(c, x, y, letter, above)
  for line = 0, 15 do
    for column = 0, 15 do
      local tone = mist(x * 16 + column, y * 16 + line)
      if above == "I" then tone = line < 4 and LIP[1] or line < 6 and LIP[2] or line < 9 and DEPTH or tone end
      c:dot(tone, x * 16 + column, y * 16 + line)
    end
  end
  if letter == "p" then
    local at = math.floor(Pixels.chance(x, y, 6) * 9)
    c:box(GLINT, x * 16 + 3 + at, y * 16 + 6, 1, 3)
    c:box(GLINT, x * 16 + 2 + at, y * 16 + 7, 3, 1)
  end
end

function GhostFloor.draw()
  local rows = GhostFloor.ROWS
  return Picture.draw(#rows[1] * 16, #rows * 16, function(c)
    for line, row in ipairs(rows) do
      for x = 0, #row - 1 do
        local letter = row:sub(x + 1, x + 1)
        if letter ~= "I" then dark(c, x, line - 1, letter, line > 1 and rows[line - 1]:sub(x + 1, x + 1)) end
      end
    end
  end)
end

-- A tall candle on an iron foot, a cell wide.
function GhostFloor.candle()
  return Picture.draw(16, 32, function(c)
    c:box(IRON[2], 3, 28, 10, 3)
    c:box(IRON[1], 4, 28, 7, 1)
    c:box(IRON[2], 6, 21, 4, 8)
    c:box(IRON[1], 7, 21, 1, 7)
    c:box(IRON[2], 3, 19, 10, 3)
    c:box(IRON[1], 4, 19, 7, 1)
    c:box(WAX[2], 5, 11, 6, 8)
    c:box(WAX[1], 5, 11, 4, 8)
    c:box(WAX[1], 4, 12, 1, 3)
    c:box(FLAME[3], 6, 3, 4, 7)
    c:box(FLAME[3], 7, 1, 2, 2)
    c:box(FLAME[2], 7, 4, 2, 6)
    c:box(FLAME[1], 7, 6, 2, 3)
  end)
end

return GhostFloor
