-- The hall of the sages in Ecruteak, before the way to the TIN TOWER: boards
-- that shine, a runner of red cloth up to the open gate (src/SagesGate.lua)
-- and, at both sides of it, the mats where the sages sit.
local folder = (...):gsub("[^.]+$", "")
local GymRoom = require(folder .. "GymRoom")
local HallFloor = require(folder .. "HallFloor")
local SagesGate = require(folder .. "SagesGate")

local SagesHall = {}

local CELL, WALL = 16, 48
local INK, GOLD = SagesGate.INK, GymRoom.GOLD
local BOARD = HallFloor.BOARD
local CLOTH = { { 206, 82, 74 }, { 181, 57, 66 }, { 132, 41, 57 } }
local HEM = { { 173, 82, 74 }, { 148, 66, 66 } } -- of the mats
local SEAT = { { 173, 132, 198 }, { 132, 90, 165 }, { 90, 57, 123 } }

local function nails(c)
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

local SEATS = { { 3, 7 }, { 3, 9 }, { 11, 7 }, { 11, 9 } }
local FALLEN = { { 97, 58, 1 }, { 146, 67, 2 }, { 139, 101, 1 }, { 95, 84, 2 }, { 151, 53, 1 } }

function SagesHall.draw(room)
  local c = GymRoom.new({ wide = room.width * CELL, high = (room.height + 1) * CELL })
  HallFloor.boards(c, BOARD, 0, WALL, c.width, c.height - WALL - CELL)
  nails(c)
  daylight(c)
  runner(c)
  HallFloor.mats(c, 32, 104, 0, HEM)
  HallFloor.mats(c, 144, 104, 1, HEM)
  for _, at in ipairs(SEATS) do HallFloor.cushion(c, at[1] * CELL, at[2] * CELL, SEAT) end
  SagesGate.draw(c)
  c:shade(0, WALL, SagesGate.LEFT - 8, 4)
  c:shade(c.width - SagesGate.LEFT + 8, WALL, SagesGate.LEFT - 8, 4)
  for _, at in ipairs(FALLEN) do SagesGate.leaf(c, at[1], at[2], at[3]) end
  HallFloor.step(c)
  return { width = c.width, height = c.height, pixels = c.pixels }
end

return SagesHall
