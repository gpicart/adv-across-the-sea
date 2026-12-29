-- The room of the house of Celadon City (docs/dev/house-plan.md): boards of
-- light wood, a wall of cream paper with leaves over green panels, two windows
-- and the door to the yard.  Its furniture is in src/HomePieces.lua.
local HomeCanvas = require((...):gsub("[^.]+$", "") .. "HomeCanvas")

local HomeRoom = {}

local CELL, WALL = 16, 32
local BLACK = { 0, 0, 0 }
local INK, WHITE, RED, BOARD, OAK = HomeCanvas.INK, HomeCanvas.WHITE, HomeCanvas.RED, HomeCanvas.BOARD, HomeCanvas.OAK
local GOLD, QUILT = HomeCanvas.GOLD, HomeCanvas.QUILT
local PAPER = { { 255, 247, 222 }, { 255, 239, 198 }, { 222, 198, 148 } }
local PANEL = { { 181, 222, 173 }, { 140, 198, 148 }, { 99, 156, 123 }, { 66, 115, 99 } }
local SKY = { { 222, 247, 255 }, { 165, 222, 247 }, { 115, 189, 239 } }
local GRASS = { { 156, 222, 123 }, { 90, 173, 107 } }
local SUN = { 255, 239, 189 }

-- Boards of 8 lines; each row's ends are elsewhere, and some are lighter.
local function floor(c)
  for y = WALL, c.height - CELL - 1 do
    local row, line = math.floor(y / 8), y % 8
    local shift = row * 29 % 64
    for x = 0, c.width - 1 do
      local along = (x + shift) % 64
      local board = math.floor((x + shift) / 64) + row * 3
      local tone = board % 4 == 0 and 1 or 2
      if line == 7 or along == 0 then tone = 3 end
      if line == 0 and along > 1 then tone = 1 end
      if line == 4 and board % 3 == 1 and along > 14 and along < 24 + board % 3 * 8 then tone = 3 end
      c:dot(BOARD[tone], x, y)
    end
  end
  c:box(BOARD[4], 0, WALL, c.width, 2)
  c:box(BOARD[3], 0, WALL + 2, c.width, 2)
end

local LEAF = { ".a", "a." }

local function wall(c)
  c:boxes({ { INK, 0, 0, c.width, 1 }, { OAK[1], 0, 1, c.width, 1 }, { OAK[2], 0, 2, c.width, 1 } })
  c:box(PAPER[2], 0, 3, c.width, 17)
  c:box(PAPER[3], 0, 3, c.width, 1)
  for x = 0, c.width - 1, 8 do
    c:box(PAPER[1], x, 4, 4, 16)
    c:stamp(LEAF, { a = PANEL[1] }, x + 1, 7 + x / 8 % 2 * 6)
  end
  c:boxes({ { OAK[1], 0, 19, c.width, 1 }, { OAK[3], 0, 20, c.width, 1 }, { PANEL[2], 0, 21, c.width, 9 } })
  for x = 0, c.width - 1, 8 do c:boxes({ { PANEL[3], 0, 21, 1, 9 }, { PANEL[1], 1, 21, 1, 9 } }, x) end
  c:boxes({ { PANEL[4], 0, 29, c.width, 1 }, { OAK[2], 0, 30, c.width, 1 }, { INK, 0, 31, c.width, 1 } })
end

-- With curtains tied at their sides; as high as a cell, for what hangs below.
local function window(c, x)
  c:boxes({ { INK, 0, 2, 34, 13 }, { WHITE, 1, 3, 32, 11 }, { SKY[3], 2, 4, 30, 2 }, { SKY[2], 2, 6, 30, 3 },
    { SKY[1], 2, 9, 30, 1 }, { GRASS[1], 2, 10, 30, 1 }, { GRASS[2], 2, 11, 30, 2 }, { WHITE, 16, 3, 2, 11 },
    { OAK[1], -1, 14, 36, 1 }, { OAK[3], -1, 15, 36, 1 } }, x)
  c:boxes({ { WHITE, 9, 5, 4, 1 }, { WHITE, 8, 6, 6, 1 }, { WHITE, 21, 7, 5, 1 } }, x)
  for line = 0, 10 do
    local wide = line < 3 and 8 - line or line < 7 and 5 or 6
    for _, side in ipairs({ x + 1, x + 33 - wide }) do
      c:box(QUILT[2], side, 3 + line, wide, 1)
      for column = side, side + wide - 1, 3 do c:dot(QUILT[3], column, 3 + line) end
    end
  end
  c:boxes({ { GOLD[2], 1, 9, 5, 1 }, { GOLD[2], 28, 9, 5, 1 }, { INK, -2, 1, 38, 1 },
    { GOLD[2], -2, 0, 38, 1 } }, x)
end

-- What the sun paints on the boards under a window.
local function sun(c, x, top)
  for line = 0, 20 do
    local y = top + line
    for column = 0, 27 do
      if column ~= 13 and column ~= 14 and line ~= 10 then
        c:dot(y % 8 == 7 and BOARD[2] or SUN, x + column + math.floor(line / 2), y)
      end
    end
  end
end

-- To the yard, which is seen through its glass.
local function backDoor(c, x)
  c:boxes({ { INK, -3, 3, 22, 29 }, { OAK[1], -2, 4, 20, 28 }, { OAK[2], 16, 4, 2, 28 }, { INK, 0, 6, 16, 26 },
    { OAK[2], 1, 7, 14, 25 }, { OAK[1], 1, 7, 1, 25 }, { INK, 3, 9, 10, 13 }, { SKY[2], 4, 10, 8, 5 },
    { SKY[1], 4, 14, 8, 1 }, { GRASS[1], 4, 15, 8, 2 }, { GRASS[2], 4, 17, 8, 4 }, { OAK[2], 7, 10, 1, 11 },
    { OAK[3], 3, 24, 10, 5 }, { OAK[1], 4, 25, 8, 3 }, { GOLD[1], 13, 22, 1, 2 } }, x)
  c:boxes({ { PANEL[4], -1, 33, 18, 11 }, { PANEL[2], 0, 34, 16, 9 }, { PANEL[1], 2, 36, 12, 5 },
    { PANEL[2], 4, 38, 8, 1 } }, x)
end

-- The way out to the street, and the light on its step.
local function frontMat(c, x, y)
  c:boxes({ { INK, 0, 2, 32, 14 }, { RED, 1, 3, 30, 12 }, { { 247, 198, 165 }, 3, 5, 26, 8 },
    { RED, 4, 6, 24, 6 }, { { 231, 123, 107 }, 4, 6, 24, 1 } }, x, y)
end

-- As high as the room and one cell more, the dark before it.
function HomeRoom.draw(room)
  return HomeCanvas.picture(room.width * CELL, (room.height + 1) * CELL, function(c)
    c:box(BLACK, 0, 0, c.width, c.height)
    floor(c)
    wall(c)
    window(c, 6)
    window(c, 167)
    sun(c, 40, WALL + 12)
    sun(c, 172, WALL + 12)
    backDoor(c, 96)
    frontMat(c, 88, c.height - CELL * 2)
  end)
end

return HomeRoom
