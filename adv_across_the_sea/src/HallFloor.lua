-- What the floors of the great halls of Ecruteak are made of (src/SagesHall.lua
-- and src/TheatreHall.lua): long boards, mats of straw on a low step, cushions
-- to kneel on, and the step down to the door.
local folder = (...):gsub("[^.]+$", "")
local GymRoom = require(folder .. "GymRoom")
local HallWall = require(folder .. "HallWall")
local Joinery = require(folder .. "Joinery")

local HallFloor = {}

local CELL = 16
local MATS = CELL * 4 -- the side of a square of them
local INK, STRAW, GOLD = HallWall.INK, Joinery.STRAW, GymRoom.GOLD
local BOARD = { { 239, 206, 148 }, { 231, 189, 123 }, { 214, 165, 99 }, { 181, 132, 82 } }
local SEAMS = { 24, 88, 56, 104 }
HallFloor.BOARD = BOARD

-- Boards that go across, in three `tones`: their lit edge, the wood, a seam.
function HallFloor.boards(c, tones, left, top, wide, high)
  for y = top, top + high - 1 do
    local row, line = math.floor(y / 8), y % 8
    for x = left, left + wide - 1 do
      local isSeam = (x + SEAMS[row % 4 + 1]) % 112 == 0
      c:dot(tones[(line == 7 or isSeam) and 3 or line == 0 and 1 or 2], x, y)
    end
  end
end

local function straw(along, across, hem)
  if across == 0 or across == 15 then return hem[along % 4 < 2 and 1 or 2] end
  if along == 0 then return STRAW[3] end
  return STRAW[across % 4 == 2 and 2 or 1]
end

-- Mats two cells long, that go one way and the other by turns, on a low step.
-- `turn`: which way the first ones go, 0 or 1; `hem`: its two tones.
function HallFloor.mats(c, left, top, turn, hem)
  local wide, high = MATS, MATS
  c:shade(left + 1, top + high + 5, wide + 1, 3)
  c:box(INK, left - 1, top - 1, wide + 2, high + 6)
  for y = 0, high - 1 do
    for x = 0, wide - 1 do
      local isAcross = (math.floor(x / 32) + math.floor(y / 32)) % 2 == turn
      c:dot(isAcross and straw(x % 32, y % CELL, hem)
        or straw(y % 32, x % CELL, hem), left + x, top + y)
    end
  end
  c:boxes({ { BOARD[1], 0, 0, wide, 1 }, { BOARD[3], 0, 1, wide, 2 }, { BOARD[4], 0, 3, wide, 1 } }, left, top + high)
end

-- A cushion, of which one sees the edge around who kneels on it.
function HallFloor.cushion(c, left, top, tones)
  c:box(INK, left + 1, top + 2, 14, 13)
  c:box(INK, left, top + 3, 16, 11)
  c:box(tones[2], left + 1, top + 3, 14, 10)
  c:box(tones[1], left + 2, top + 3, 12, 1)
  c:box(tones[1], left + 1, top + 4, 1, 7)
  c:box(tones[3], left + 1, top + 12, 14, 2)
  c:box(GOLD[2], left + 7, top + 7, 2, 2)
end

-- The end of the floor, higher than the ground outside.
function HallFloor.step(c)
  local red = HallWall.RED
  c:boxes({ { BOARD[1], 0, -1, c.width, 1 }, { INK, 0, 0, c.width, 9 }, { red[1], 0, 1, c.width, 1 },
    { red[2], 0, 2, c.width, 5 }, { red[3], 0, 6, c.width, 1 }, { GymRoom.BLACK, 0, 8, c.width, 8 } }, 0,
    c.height - CELL)
end

return HallFloor
