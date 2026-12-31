-- The walls of Mahogany Town's GYM (src/IceFloor.lua): bricks of ice under the
-- snow, with icicles, and a waterfall that froze.
local folder = (...):gsub("[^.]+$", "")
local GymRoom = require(folder .. "GymRoom")

local IceWall = {}

local CELL, HIGH = 16, 48
local INK = { 49, 82, 148 }
local SNOW = { { 255, 255, 255 }, { 206, 222, 247 } }
local BRICK = { { 189, 231, 255 }, { 148, 198, 239 }, { 107, 165, 222 }, { 82, 132, 198 } }
local FALL = { { 222, 247, 255 }, { 173, 222, 247 }, { 123, 181, 231 }, { 90, 140, 206 } }

local CRYSTAL = { "....kk......", "...kWak.....", "...kWak.kk..", "..kWaabkWak.", "..kWaabkWabk", ".kWWaabkWabk",
  "kakWaabkabbk", "kakWabbkabck", "kabkabbkbbck", "kabkabckbcck", ".kbkbbckcck.", "..kkkkkkkk.." }

function IceWall.crystals(c, x, y, isTurned)
  c:placed(CRYSTAL, { k = INK, W = SNOW[1], a = { 148, 206, 239 }, b = BRICK[3], c = BRICK[4] }, x, y, isTurned)
end

-- How far down the snow of the top comes at each column.
local FRINGE = { 3, 5, 7, 6, 4, 3, 4, 7, 10, 8, 5, 3, 2, 4, 5, 4 }

local function bricks(c)
  local wide = c.width
  c:box(FALL[3], 0, 0, wide, HIGH)
  for row = 1, 4 do
    for x = -8, wide - 1, CELL do
      c:boxes({ { BRICK[2], 1, 1, 14, 6 }, { BRICK[1], 1, 1, 14, 1 }, { BRICK[4], 0, 7, 16, 1 },
        { BRICK[4], 0, 0, 1, 8 } },
        x + row % 2 * 8, row * 8)
    end
  end
  c:box(SNOW[1], 0, 0, wide, 7)
  for x = 0, wide - 1 do
    local long = FRINGE[x % CELL + 1]
    c:box(SNOW[1], x, 6, 1, long)
    c:dot(SNOW[2], x, 6 + long)
  end
  c:boxes({ { SNOW[1], 0, 40, wide, 7 }, { SNOW[2], 0, 44, wide, 3 }, { BRICK[4], 0, 47, wide, 1 } })
end

local function icicles(c)
  for x = 20, c.width - 17, 10 do
    if x < 156 or x > 261 then
      local long = 6 + GymRoom.pick(x, 3, 8)
      for line = 0, long - 1 do
        local wide = math.max(1, 3 - math.floor(line * 3 / long))
        c:box(FALL[line < long - 2 and 1 or 2], x, 8 + line, wide, 1)
        c:dot(FALL[4], x + wide, 8 + line)
      end
    end
  end
end

local ENDS = { 40, 42, 44, 45, 44, 42, 40, 38, 39, 43, 46, 41 } -- of its columns of ice
local CAP = { 1, 2, 3, 2, 1, 1, 2, 4, 3, 1 } -- of the snow on it
local LEFT, RIGHT = 164, 251

local function frozenFall(c)
  for x = LEFT, RIGHT do
    local at = (x - LEFT) % #ENDS
    for y = 2, ENDS[at + 1] - 1 do
      local tone = (at == 11 or x == LEFT or x == RIGHT) and 4 or (at == 2 or at == 3) and 1
        or at > 7 and at < 11 and 3 or (y + at * 3) % 17 == 0 and 1 or 2
      c:dot(FALL[tone], x, y)
    end
    c:dot(INK, x, ENDS[at + 1])
  end
  c:box(SNOW[1], LEFT - 6, 0, 100, 5)
  for x = LEFT - 6, RIGHT + 6 do c:box(SNOW[1], x, 5, 1, CAP[x % #CAP + 1]) end
  c:oval(SNOW[2], 208, 45, 52, 4)
  c:oval(SNOW[1], 208, 44, 50, 3)
end

local function sides(c)
  c:cells("K", function(x, _, left, top)
    c:boxes({ { BRICK[2], 0, 0, 16, 16 }, { BRICK[1], 1, 1, 14, 2 }, { BRICK[3], 1, 10, 14, 5 },
      { BRICK[4], 0, 15, 16, 1 },
      { BRICK[4], x == 0 and 15 or 0, 0, 1, 16 } }, left, top)
  end)
  c:box(GymRoom.BLACK, 0, c.height - CELL, c.width, CELL)
  c:box({ 99, 132, 189 }, 0, c.height - 17, c.width, 2)
end

function IceWall.draw(c)
  bricks(c)
  c:shade(7 * CELL, HIGH, 12 * CELL, 5, { 0.82, 0.88, 0.95 })
  sides(c)
  icicles(c)
  frozenFall(c)
  for i, x in ipairs({ 30, 76, 138, 264, 320, 372 }) do IceWall.crystals(c, x, 32, i % 2 == 0) end
end

return IceWall
