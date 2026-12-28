-- The stage of Ecruteak's DANCE THEATER, thirteen cells wide, with three steps
-- up to it, and what goes with it: the cushions of those who watch and the
-- big drum the KIMONO GIRLS dance to.
local folder = (...):gsub("[^.]+$", "")
local GymRoom = require(folder .. "GymRoom")
local HallFloor = require(folder .. "HallFloor")
local HallWall = require(folder .. "HallWall")
local Picture = require(folder .. "Picture")
local TheatreHall = require(folder .. "TheatreHall")

local TheatreStage = {}

local CELL = 16
local INK, RED, GOLD, LIGHT = HallWall.INK, HallWall.RED, GymRoom.GOLD, TheatreHall.LIGHT
local SHADOW = Picture.SHADOW
local WIDE, BACK, FRONT = 208, CELL, 80 -- its first cells are of the wall; where its boards begin and end
local STEPS = { left = 80, wide = 48 }

local function painted(wide, high, draw)
  local c = GymRoom.new({ wide = wide, high = high })
  draw(c)
  return { width = wide, height = high, pixels = c.pixels }
end

-- Red panels with a stud of gold, below a lip of light wood.
local function front(c)
  c:boxes({ { SHADOW, 2, 12, WIDE + 2, 4 }, { LIGHT[1], 0, -3, WIDE, 2 }, { LIGHT[4], 0, -1, WIDE, 1 },
    { INK, 0, 0, WIDE, 13 }, { RED[3], 1, 1, WIDE - 2, 11 }, { RED[4], 1, 1, WIDE - 2, 1 } }, 0, FRONT)
  for x = 0, WIDE - 1, CELL do
    c:boxes({ { RED[2], 2, 3, 13, 7 }, { RED[1], 2, 3, 13, 1 }, { GOLD[3], 7, 5, 3, 3 }, { GOLD[1], 7, 5, 2, 2 } }, x,
      FRONT)
  end
end

local function steps(c)
  local left, wide = STEPS.left, STEPS.wide
  c:box(INK, left - 1, FRONT - 3, wide + 2, 19)
  for i = 0, 2 do
    c:boxes({ { LIGHT[1], 0, 0, wide, 1 }, { LIGHT[2], 0, 1, wide, 3 }, { LIGHT[4], 0, 4, wide, 2 } }, left,
      FRONT - 3 + i * 6)
  end
end

function TheatreStage.stage()
  return painted(WIDE + 4, FRONT + CELL, function(c)
    local deep = FRONT - BACK
    c:box(SHADOW, WIDE, BACK + 4, 4, deep + 8)
    HallFloor.boards(c, LIGHT, 0, BACK, WIDE, deep)
    c:shade(0, BACK, WIDE, 4)
    c:boxes({ { INK, 0, BACK, 1, deep }, { INK, WIDE - 1, BACK, 1, deep } })
    front(c)
    steps(c)
  end)
end

function TheatreStage.seat()
  return painted(CELL, CELL, function(c) HallFloor.cushion(c, 0, 0, RED) end)
end

local HIDE = { { 255, 247, 222 }, { 206, 181, 140 } }
local PLUM = { "...aaa...", "...aaa...", ".aa.a.aa.", "aaaa.aaaa", "aaa.b.aaa", ".aaa.aaa.", ".aaa.aaa.",
  "..aa.aa.." }

-- Two posts on their feet, and the bar between them.
local function drumStand(c)
  c:box(SHADOW, 4, 44, 26, 2)
  for _, x in ipairs({ 5, 22 }) do
    c:boxes({ { INK, 0, 28, 5, 17 }, { RED[2], 1, 28, 3, 16 }, { RED[1], 1, 28, 1, 16 }, { INK, -2, 41, 9, 4 },
      { GOLD[2], -1, 42, 7, 2 } }, x)
  end
  c:boxes({ { INK, 8, 36, 16, 4 }, { RED[2], 8, 37, 16, 2 }, { RED[1], 8, 37, 16, 1 } })
end

function TheatreStage.drum()
  return painted(32, 48, function(c)
    drumStand(c)
    c:rings(16, 21, 14, 14, { { INK, 1 }, { RED[3], 0.93 } })
    c:oval(RED[2], 15.5, 20.5, 12.5, 12.5)
    c:rings(16, 21, 11, 11, { { INK, 1 }, { HIDE[2], 0.91 } })
    c:oval(HIDE[1], 15.5, 20.5, 9.5, 9.5)
    for i = 0, 11 do
      local turn = i * math.pi / 6
      c:dot(GOLD[1], 16 + 12 * math.cos(turn), 21 + 12 * math.sin(turn))
    end
    c:stamp(PLUM, { a = RED[2], b = GOLD[2] }, 12, 17)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function TheatreStage.add(pieces)
  pieces.stage = { draw = TheatreStage.stage, high = 6, flat = true,
    solid = { "#############", "", "", "", "", "#####...#####" } }
  pieces.seat = { draw = TheatreStage.seat, high = 1, flat = true }
  pieces.stageDrum = { draw = TheatreStage.drum, high = 3, flat = true, solid = { "..", "##", "##" } }
  return pieces
end

return TheatreStage
