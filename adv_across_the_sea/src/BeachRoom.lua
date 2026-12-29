-- The room of the house of Route 40 (docs/dev/house-plan.md): white boards
-- over waves of blue tiles, a rope between them, a floor of pale wood with
-- some sand by the door, and the sea in its windows.  Its furniture is in
-- src/HomePieces.lua.
local folder = (...):gsub("[^.]+$", "")
local HomeCanvas = require(folder .. "HomeCanvas")
local Pixels = require(folder .. "Pixels")

local BeachRoom = {}

local CELL = 16
local BLACK = { 0, 0, 0 }
local INK, WHITE, RED, PAINT, SEA = HomeCanvas.INK, HomeCanvas.WHITE, HomeCanvas.RED, HomeCanvas.PAINT, HomeCanvas.SEA
local GOLD, OAK = HomeCanvas.GOLD, HomeCanvas.OAK
local BOARD = { { 255, 239, 206 }, { 239, 214, 173 }, { 214, 181, 140 }, { 181, 148, 115 } }
local SKY = { { 239, 251, 255 }, { 189, 231, 255 }, { 140, 206, 247 } }
local GRASS = { { 156, 222, 123 }, { 90, 173, 107 } }
local PINK = { 247, 165, 148 }

local WAVE = { "..aa....", ".abba..a", "abbbbaab" }
local ROPE = { "ab.a", "b.ab" }

local function wall(c)
  c:boxes({ { INK, 0, 0, c.width, 1 }, { SEA[2], 0, 1, c.width, 1 }, { SEA[3], 0, 2, c.width, 1 },
    { PAINT[1], 0, 3, c.width, 15 }, { PAINT[3], 0, 3, c.width, 1 } })
  for x = 0, c.width - 1, 8 do
    c:boxes({ { PAINT[3], 7, 4, 1, 14 }, { PAINT[2], 6, 4, 1, 14 } }, x)
    c:dot(PAINT[3], x + 3, 5)
  end
  c:boxes({ { OAK[2], 0, 18, c.width, 2 }, { INK, 0, 20, c.width, 1 }, { SEA[1], 0, 21, c.width, 4 },
    { SEA[2], 0, 25, c.width, 5 }, { SEA[4], 0, 30, c.width, 1 }, { INK, 0, 31, c.width, 1 } })
  for x = 0, c.width - 1, 4 do c:stamp(ROPE, { a = GOLD[1], b = OAK[1] }, x, 18) end
  for x = 0, c.width - 1, 8 do
    c:stamp(WAVE, { a = WHITE, b = SEA[2] }, x, 22)
    c:box(SEA[3], x + x / 8 % 2 * 3 + 1, 27, 4, 1)
  end
end

local SAIL = { "...a..", "..aa..", ".aaa.b", "aaaa.b", ".cccc." }
local STAR = { "..a..", "aaaaa", ".aaa.", ".a.a." }
local SHELL = { ".aba.", "ababa", ".aaa." }

-- What is seen through a window: the beach, the sea and somebody's sail.
local function view(c, x, sail)
  c:boxes({ { SKY[3], 2, 3, 30, 2 }, { SKY[2], 2, 5, 30, 2 }, { SKY[1], 2, 7, 30, 1 }, { SEA[3], 2, 8, 30, 1 },
    { SEA[2], 2, 9, 30, 2 }, { SEA[1], 2, 11, 30, 1 }, { WHITE, 2, 12, 30, 1 }, { BOARD[1], 2, 13, 30, 1 },
    { WHITE, 9, 4, 5, 1 }, { WHITE, 8, 5, 8, 1 } }, x)
  c:stamp(SAIL, { a = WHITE, b = RED, c = OAK[3] }, x + sail, 4)
end

-- With striped curtains, and what the sea left on its sill.
local function window(c, x, sail)
  c:boxes({ { INK, 0, 1, 34, 14 }, { WHITE, 1, 2, 32, 12 } }, x)
  view(c, x, sail)
  c:box(WHITE, x + 16, 2, 2, 12)
  for line = 0, 11 do
    local wide = line < 3 and 7 - line or line < 8 and 4 or 5
    for column = 0, wide - 1 do
      local ink = column % 2 == 0 and SEA[3] or WHITE
      c:dot(ink, x + 1 + column, 2 + line)
      c:dot(ink, x + 32 - column, 2 + line)
    end
  end
  c:boxes({ { INK, -2, 0, 38, 1 }, { PAINT[1], -1, 14, 36, 1 }, { PAINT[3], -1, 15, 36, 1 }, { INK, -1, 16, 36, 1 } },
    x)
  c:stamp(STAR, { a = PINK }, x + 7, 11)
  c:stamp(SHELL, { a = WHITE, b = PINK }, x + 22, 12)
end

-- To the yard, which is seen through its round glass.
local PORTHOLE = { "..iiiiii..", ".iggggggi.", "iggssssggi", "igssssssgi", "igssssssgi", "igeeeeeegi", "igeeffeegi",
  "iggffffggi", ".iggggggi.", "..iiiiii.." }

local function backDoor(c, x)
  c:boxes({ { INK, -3, 3, 22, 29 }, { PAINT[1], -2, 4, 20, 28 }, { PAINT[3], 16, 4, 2, 28 }, { INK, 0, 6, 16, 26 },
    { SEA[2], 1, 7, 14, 25 }, { SEA[1], 1, 7, 1, 25 }, { SEA[3], 5, 7, 1, 25 }, { SEA[3], 10, 7, 1, 25 },
    { SEA[3], 1, 30, 14, 2 }, { GOLD[1], 13, 22, 1, 2 } }, x)
  c:stamp(PORTHOLE, { i = INK, g = GOLD[2], s = SKY[2], e = GRASS[1], f = GRASS[2] }, x + 3, 9)
  c:boxes({ { SEA[4], -1, 33, 18, 11 }, { SEA[2], 0, 34, 16, 9 }, { WHITE, 0, 36, 16, 1 }, { WHITE, 0, 40, 16, 1 } }, x)
end

local ANCHOR = {
  "...aaa...",
  "...a.a...",
  "...aaa...",
  "..aaaaa..",
  "a...a...a",
  "aa..a..aa",
  ".aaaaaaa.",
  "...aaa...",
}

-- The way out to the beach, whose sand comes in with whoever does.
local function frontMat(c, x, y)
  for i = 0, 46 do
    local side, up = Pixels.chance(i, 3, 9), Pixels.chance(i, 7, 4)
    c:dot(i % 3 == 0 and WHITE or BOARD[4], x - 14 + math.floor(side * 60), y - 6 + math.floor(up * 21))
  end
  c:boxes({ { INK, 0, 2, 32, 14 }, { SEA[3], 1, 3, 30, 12 }, { WHITE, 2, 4, 28, 10 }, { SEA[3], 3, 5, 26, 8 },
    { SEA[2], 3, 5, 26, 1 } }, x, y)
  c:stamp(ANCHOR, { a = WHITE }, x + 12, y + 5)
end

-- As high as the room and one cell more, the dark before it.
function BeachRoom.draw(room)
  return HomeCanvas.picture(room.width * CELL, (room.height + 1) * CELL, function(c)
    c:box(BLACK, 0, 0, c.width, c.height)
    HomeCanvas.floor(c, BOARD)
    wall(c)
    window(c, 6, 21)
    window(c, 167, 8)
    HomeCanvas.sun(c, 36, BOARD)
    HomeCanvas.sun(c, 140, BOARD)
    backDoor(c, 96)
    frontMat(c, 88, c.height - CELL * 2)
  end)
end

return BeachRoom
