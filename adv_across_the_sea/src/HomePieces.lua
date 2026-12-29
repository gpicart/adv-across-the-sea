-- The furniture of the houses of the player's: the bed and the desk with the PC.
local HomeCanvas = require((...):gsub("[^.]+$", "") .. "HomeCanvas")

local HomePieces = {}

local INK, WHITE, LINEN, RED = HomeCanvas.INK, HomeCanvas.WHITE, HomeCanvas.LINEN, HomeCanvas.RED
local BOARD, OAK, GOLD, QUILT = HomeCanvas.BOARD, HomeCanvas.OAK, HomeCanvas.GOLD, HomeCanvas.QUILT
local GLASS, SCREEN, LIGHT = { 66, 123, 156 }, { 140, 222, 222 }, { 99, 214, 115 }
local CASE = { { 239, 239, 247 }, { 198, 198, 214 }, { 148, 148, 173 } }

-- The wood and the quilt of each house.  A quilt has flowers, or stripes.
local STYLES = {
  city = { wood = OAK, quilt = QUILT, mark = { ".a.", "aba", ".b." } },
  beach = { wood = HomeCanvas.PAINT, quilt = HomeCanvas.SEA, isStriped = true },
}

local function stripes(c, quilt)
  for y = 28, 40, 4 do c:boxes({ { WHITE, 2, y, 27, 1 }, { quilt[1], 2, y + 1, 27, 1 } }) end
end

local function flowers(c, style)
  local quilt = style.quilt
  for row = 0, 2 do
    for column = 0, 3 - row % 2 do
      c:stamp(style.mark, { a = quilt[1], b = quilt[3] }, 4 + column * 7 + row % 2 * 3, 27 + row * 5)
    end
  end
end

local function bed(c, style)
  local wood, quilt = style.wood, style.quilt
  c:box(BOARD[4], 2, 47, 30, 2)
  c:boxes({ { INK, 0, 0, 32, 48 }, { wood[1], 1, 1, 30, 2 }, { wood[2], 1, 3, 30, 7 }, { wood[3], 1, 9, 30, 1 },
    { WHITE, 2, 10, 28, 32 }, { LINEN, 2, 19, 28, 2 }, { INK, 5, 9, 22, 10 }, { WHITE, 6, 10, 20, 8 },
    { LINEN, 6, 16, 20, 2 }, { quilt[1], 2, 21, 28, 4 }, { quilt[3], 2, 25, 28, 1 },
    { quilt[2], 2, 26, 28, 15 }, { wood[1], 1, 41, 30, 1 }, { wood[2], 1, 42, 30, 5 } })
  if style.isStriped then stripes(c, quilt) else flowers(c, style) end
  c:box(quilt[3], 29, 26, 1, 15)
end

-- A desk of two cells: the PC, a lamp and a book.
local function desk(c, style)
  local wood = style.wood
  c:box(BOARD[4], 1, 32, 31, 2)
  c:boxes({ { INK, 0, 11, 32, 21 }, { wood[1], 1, 12, 30, 8 }, { wood[2], 1, 20, 30, 1 }, { wood[3], 1, 21, 30, 10 },
    { wood[2], 2, 22, 13, 8 }, { wood[2], 17, 22, 13, 8 }, { GOLD[1], 7, 25, 3, 1 },
    { GOLD[1], 22, 25, 3, 1 } })
  c:boxes({ { INK, 1, 0, 16, 14 }, { CASE[1], 2, 1, 14, 11 }, { CASE[2], 2, 11, 14, 2 }, { INK, 3, 2, 12, 8 },
    { GLASS, 4, 3, 10, 6 }, { SCREEN, 5, 4, 5, 1 }, { SCREEN, 5, 6, 7, 1 },
    { LIGHT, 13, 11, 2, 1 }, { INK, 2, 14, 14, 4 }, { CASE[1], 3, 15, 12, 1 }, { CASE[3], 3, 16, 12, 1 } })
  c:boxes({ { INK, 21, 2, 9, 7 }, { GOLD[1], 22, 3, 7, 5 }, { GOLD[2], 22, 7, 7, 1 },
    { INK, 25, 9, 1, 5 }, { INK, 23, 13, 5, 2 }, { RED, 19, 16, 8, 3 }, { WHITE, 19, 18, 8, 1 } })
end

-- As high as they are, and the shadow at their feet; `style`: of STYLES.
function HomePieces.bed(style)
  return HomeCanvas.picture(32, 50, function(c) bed(c, STYLES[style]) end)
end

function HomePieces.desk(style)
  return HomeCanvas.picture(32, 34, function(c) desk(c, STYLES[style]) end)
end

return HomePieces
