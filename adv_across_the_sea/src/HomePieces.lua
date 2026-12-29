-- The furniture of a house of the player's: the bed and the desk with the PC.
local HomeCanvas = require((...):gsub("[^.]+$", "") .. "HomeCanvas")

local HomePieces = {}

local INK, WHITE, LINEN, RED = HomeCanvas.INK, HomeCanvas.WHITE, HomeCanvas.LINEN, HomeCanvas.RED
local BOARD, OAK, GOLD, QUILT = HomeCanvas.BOARD, HomeCanvas.OAK, HomeCanvas.GOLD, HomeCanvas.QUILT
local GLASS, SCREEN, LIGHT = { 66, 123, 156 }, { 140, 222, 222 }, { 99, 214, 115 }
local CASE = { { 239, 239, 247 }, { 198, 198, 214 }, { 148, 148, 173 } }

local function bed(c)
  c:box(BOARD[4], 2, 47, 30, 2)
  c:boxes({ { INK, 0, 0, 32, 48 }, { OAK[1], 1, 1, 30, 2 }, { OAK[2], 1, 3, 30, 7 }, { OAK[3], 1, 9, 30, 1 },
    { WHITE, 2, 10, 28, 32 }, { LINEN, 2, 19, 28, 2 }, { INK, 5, 9, 22, 10 }, { WHITE, 6, 10, 20, 8 },
    { LINEN, 6, 16, 20, 2 }, { QUILT[1], 2, 21, 28, 4 }, { QUILT[3], 2, 25, 28, 1 },
    { QUILT[2], 2, 26, 28, 15 }, { OAK[1], 1, 41, 30, 1 }, { OAK[2], 1, 42, 30, 5 } })
  for row = 0, 2 do
    for column = 0, 3 - row % 2 do
      c:stamp({ ".a.", "aba", ".b." }, { a = QUILT[1], b = QUILT[3] }, 4 + column * 7 + row % 2 * 3, 27 + row * 5)
    end
  end
  c:box(QUILT[3], 29, 26, 1, 15)
end

-- A desk of two cells: the PC, a lamp and a book.
local function desk(c)
  c:box(BOARD[4], 1, 32, 31, 2)
  c:boxes({ { INK, 0, 11, 32, 21 }, { OAK[1], 1, 12, 30, 8 }, { OAK[2], 1, 20, 30, 1 }, { OAK[3], 1, 21, 30, 10 },
    { OAK[2], 2, 22, 13, 8 }, { OAK[2], 17, 22, 13, 8 }, { GOLD[1], 7, 25, 3, 1 },
    { GOLD[1], 22, 25, 3, 1 } })
  c:boxes({ { INK, 1, 0, 16, 14 }, { CASE[1], 2, 1, 14, 11 }, { CASE[2], 2, 11, 14, 2 }, { INK, 3, 2, 12, 8 },
    { GLASS, 4, 3, 10, 6 }, { SCREEN, 5, 4, 5, 1 }, { SCREEN, 5, 6, 7, 1 },
    { LIGHT, 13, 11, 2, 1 }, { INK, 2, 14, 14, 4 }, { CASE[1], 3, 15, 12, 1 }, { CASE[3], 3, 16, 12, 1 } })
  c:boxes({ { INK, 21, 2, 9, 7 }, { GOLD[1], 22, 3, 7, 5 }, { GOLD[2], 22, 7, 7, 1 },
    { INK, 25, 9, 1, 5 }, { INK, 23, 13, 5, 2 }, { RED, 19, 16, 8, 3 }, { WHITE, 19, 18, 8, 1 } })
end

-- As high as they are, and the shadow at their feet.
function HomePieces.bed() return HomeCanvas.picture(32, 50, bed) end
function HomePieces.desk() return HomeCanvas.picture(32, 34, desk) end

return HomePieces
