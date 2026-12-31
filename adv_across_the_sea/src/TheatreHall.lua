-- The DANCE THEATER of Ecruteak without its stage (src/TheatreStage.lua): dark
-- boards, a path of light ones from the door to the steps, and at both sides
-- of it the mats of those who come to watch.
local folder = (...):gsub("[^.]+$", "")
local GymRoom = require(folder .. "GymRoom")
local HallFloor = require(folder .. "HallFloor")
local HallWall = require(folder .. "HallWall")
local TheatreWall = require(folder .. "TheatreWall")

local TheatreHall = {}

local CELL, WALL, INK = 16, HallWall.HIGH, HallWall.INK
local LIGHT = { { 255, 231, 181 }, { 247, 214, 156 }, { 231, 189, 123 }, { 198, 148, 90 } }
local DARK = { { 206, 148, 107 }, { 189, 132, 90 }, { 165, 107, 74 } }
local HEM = { { 90, 99, 148 }, { 66, 74, 123 } } -- of the mats
local PATH = { left = 112, top = 128, wide = 48 }
local JOINTS = { 30, 34, 62, 50, 30, 34 } -- from its top, that of each board
TheatreHall.LIGHT = LIGHT

-- Its boards go the way one walks.
local function path(c)
  local left, top, wide, high = PATH.left, PATH.top, PATH.wide, c.height - CELL * 2 - PATH.top
  for i, joint in ipairs(JOINTS) do
    c:boxes({ { LIGHT[2], 0, 0, 8, high }, { LIGHT[1], 0, 0, 1, high }, { LIGHT[3], 7, 0, 1, high },
      { LIGHT[3], 0, joint, 8, 1 }, { LIGHT[3], 0, joint + 64, 8, 1 } }, left + (i - 1) * 8, top)
  end
  c:boxes({ { INK, -1, 0, 1, high }, { INK, wide, 0, 1, high }, { DARK[3], wide + 1, 0, 2, high } }, left, top)
end

function TheatreHall.draw(room)
  local c = GymRoom.new({ wide = room.width * CELL, high = (room.height + 1) * CELL })
  HallFloor.boards(c, DARK, 0, WALL, c.width, c.height - WALL - CELL)
  c:shade(0, WALL, c.width, 4)
  path(c)
  HallFloor.mats(c, 32, 136, 0, HEM)
  HallFloor.mats(c, 176, 136, 1, HEM)
  TheatreWall.draw(c)
  HallFloor.step(c)
  return { width = c.width, height = c.height, pixels = c.pixels }
end

return TheatreHall
