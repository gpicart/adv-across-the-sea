-- The hall of the sages in Ecruteak, before the way to the TIN TOWER: boards
-- that shine, a runner of red cloth up to the open gate (src/SagesGate.lua)
-- and, at both sides of it, the mats where the sages sit.
local folder = (...):gsub("[^.]+$", "")
local GymRoom = require(folder .. "GymRoom")
local Joinery = require(folder .. "Joinery")
local SagesGate = require(folder .. "SagesGate")

local SagesHall = {}

local CELL, WALL = 16, 48
local INK, STRAW, GOLD = SagesGate.INK, Joinery.STRAW, GymRoom.GOLD
local BOARD = { { 239, 206, 148 }, { 231, 189, 123 }, { 214, 165, 99 }, { 181, 132, 82 } }
local CLOTH = { { 206, 82, 74 }, { 181, 57, 66 }, { 132, 41, 57 } }
local HEM = { { 173, 82, 74 }, { 148, 66, 66 } } -- of the mats
local SEAT = { { 173, 132, 198 }, { 132, 90, 165 }, { 90, 57, 123 } }

local SEAMS = { 24, 88, 56, 104 }

local function boards(c)
  for y = WALL, c.height - CELL - 1 do
    local row, line = math.floor(y / 8), y % 8
    for x = 0, c.width - 1 do
      local isSeam = (x + SEAMS[row % 4 + 1]) % 112 == 0
      c:dot(BOARD[(line == 7 or isSeam) and 3 or line == 0 and 1 or 2], x, y)
    end
  end
  for _, nail in ipairs({ { 20, 187 }, { 84, 195 }, { 158, 187 }, { 216, 203 }, { 36, 91 }, { 206, 91 } }) do
    c:dot(BOARD[4], nail[1], nail[2])
    c:dot(BOARD[4], nail[1] + 4, nail[2])
  end
end

-- The day that comes in by the gate, wider the farther it gets.
local function daylight(c)
  for line = 0, 27 do
    local left = SagesGate.LEFT - 3 - math.floor(line / 3)
    for x = left, c.width - 1 - left do
      local tone = (WALL + line) % 8 == 7 and BOARD[2] or { 255, 231, 173 }
      c:dot(tone, x, WALL + line)
    end
  end
end

local LEAF = { "...a...", ".a.a.a.", "..aaa..", "aaaaaaa", ".aabaa.", "..aba..", "...b..." }

-- The cloth, with a leaf of gold at each stretch of it.
local function runner(c)
  local left, wide, top, bottom = 104, 32, WALL + 4, c.height - CELL * 2
  for y = top, bottom - 1 do
    for x = 0, wide - 1 do
      c:dot((x + y) % 8 == 0 and CLOTH[1] or CLOTH[2], left + x, y)
    end
  end
  c:box(INK, left - 1, top - 1, wide + 2, 1)
  for _, x in ipairs({ left, left + wide - 3 }) do
    c:box(GOLD[2], x, top, 3, bottom - top)
    c:box(GOLD[3], x + 2, top, 1, bottom - top)
  end
  c:box(INK, left - 1, top, 1, bottom - top)
  c:box(INK, left + wide, top, 1, bottom - top)
  for y = top + 14, bottom - 8, 32 do
    c:stamp(LEAF, { a = GOLD[2], b = CLOTH[3] }, left + 12, y)
  end
end

local function straw(along, across)
  if across == 0 or across == 15 then return HEM[along % 4 < 2 and 1 or 2] end
  if along == 0 then return STRAW[3] end
  return STRAW[across % 4 == 2 and 2 or 1]
end

-- Mats two cells long, that go one way and the other by turns, on a low step.
-- `turn`: which way the first ones go, 0 or 1.
local function mats(c, left, top, wide, high, turn)
  c:shade(left + 1, top + high + 5, wide + 1, 3)
  c:box(INK, left - 1, top - 1, wide + 2, high + 6)
  for y = 0, high - 1 do
    for x = 0, wide - 1 do
      local isAcross = (math.floor(x / 32) + math.floor(y / 32)) % 2 == turn
      c:dot(isAcross and straw(x % 32, y % CELL) or straw(y % 32, x % CELL), left + x, top + y)
    end
  end
  c:boxes({ { BOARD[1], 0, 0, wide, 1 }, { BOARD[3], 0, 1, wide, 2 }, { BOARD[4], 0, 3, wide, 1 } }, left, top + high)
end

-- A cushion, of which one sees the edge around who kneels on it.
local function cushion(c, x, y)
  local left, top = x * CELL, y * CELL
  c:box(INK, left + 1, top + 2, 14, 13)
  c:box(INK, left, top + 3, 16, 11)
  c:box(SEAT[2], left + 1, top + 3, 14, 10)
  c:box(SEAT[1], left + 2, top + 3, 12, 1)
  c:box(SEAT[1], left + 1, top + 4, 1, 7)
  c:box(SEAT[3], left + 1, top + 12, 14, 2)
  c:box(GOLD[2], left + 7, top + 7, 2, 2)
end

-- The end of the floor, higher than the ground outside.
local function step(c)
  local red = SagesGate.RED
  c:boxes({ { BOARD[1], 0, -1, c.width, 1 }, { INK, 0, 0, c.width, 9 }, { red[1], 0, 1, c.width, 1 },
    { red[2], 0, 2, c.width, 5 }, { red[3], 0, 6, c.width, 1 }, { GymRoom.BLACK, 0, 8, c.width, 8 } }, 0,
    c.height - CELL)
end

local SEATS = { { 3, 7 }, { 3, 9 }, { 11, 7 }, { 11, 9 } }
local FALLEN = { { 97, 58, 1 }, { 146, 67, 2 }, { 139, 101, 1 }, { 95, 84, 2 }, { 151, 53, 1 } }

function SagesHall.draw(room)
  local c = GymRoom.new({ wide = room.width * CELL, high = (room.height + 1) * CELL })
  boards(c)
  daylight(c)
  runner(c)
  mats(c, 32, 104, 64, 64, 0)
  mats(c, 144, 104, 64, 64, 1)
  for _, at in ipairs(SEATS) do cushion(c, at[1], at[2]) end
  SagesGate.draw(c)
  c:shade(0, WALL, SagesGate.LEFT - 8, 4)
  c:shade(c.width - SagesGate.LEFT + 8, WALL, SagesGate.LEFT - 8, 4)
  for _, at in ipairs(FALLEN) do SagesGate.leaf(c, at[1], at[2], at[3]) end
  step(c)
  return { width = c.width, height = c.height, pixels = c.pixels }
end

return SagesHall
