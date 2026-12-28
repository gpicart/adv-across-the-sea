-- The wall of the great halls of Ecruteak, three cells high: plaster over red
-- boards, under a red beam and between red posts.  That of the sages is in
-- src/SagesGate.lua, and that of the DANCE THEATER in src/TheatreWall.lua.
local folder = (...):gsub("[^.]+$", "")
local GymRoom = require(folder .. "GymRoom")

local HallWall = {}

local WALL = 48
local INK, GOLD = { 66, 41, 57 }, GymRoom.GOLD
local RED = { { 239, 123, 90 }, { 206, 74, 66 }, { 156, 49, 57 }, { 115, 33, 49 } }
local PLASTER = { { 255, 239, 206 }, { 239, 214, 173 }, { 214, 181, 140 } }
HallWall.HIGH, HallWall.INK, HallWall.RED, HallWall.PLASTER = WALL, INK, RED, PLASTER

-- A post from the beam to the floor, with its two fittings of gold.
function HallWall.post(c, x, wide)
  c:boxes({ { INK, 0, 6, wide, WALL - 6 }, { RED[2], 1, 6, wide - 2, WALL - 7 }, { RED[1], 1, 6, 2, WALL - 7 },
    { RED[3], wide - 3, 6, 2, WALL - 7 } }, x)
  for _, y in ipairs({ 10, WALL - 7 }) do
    c:boxes({ { INK, -1, 0, wide + 2, 7 }, { GOLD[2], 0, 1, wide, 5 }, { GOLD[1], 1, 1, 2, 4 },
      { GOLD[3], 0, 5, wide, 1 } }, x, y)
  end
end

-- Plaster, and boards below it down to the floor.
function HallWall.plaster(c)
  c:boxes({ { PLASTER[1], 0, 8, c.width, 26 }, { PLASTER[3], 0, 8, c.width, 2 }, { PLASTER[2], 0, 10, c.width, 1 },
    { INK, 0, 34, c.width, 14 }, { RED[1], 0, 35, c.width, 1 }, { RED[2], 0, 36, c.width, 2 } })
  for x = 0, c.width - 1 do
    local at = x % 8
    c:box(RED[at == 7 and 4 or at == 0 and 2 or 3], x, 39, 1, 8)
  end
end

-- Along the top of the wall.
function HallWall.beam(c)
  c:boxes({ { INK, 0, 0, c.width, 9 }, { RED[1], 0, 1, c.width, 2 }, { RED[2], 0, 3, c.width, 3 },
    { RED[3], 0, 6, c.width, 2 } })
end

return HallWall
