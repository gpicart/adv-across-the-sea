-- The furniture of the houses of the player's: the bed and the desk with the PC.
local HomeCanvas = require((...):gsub("[^.]+$", "") .. "HomeCanvas")

local HomePieces = {}

local INK, WHITE, LINEN, RED = HomeCanvas.INK, HomeCanvas.WHITE, HomeCanvas.LINEN, HomeCanvas.RED
local BOARD, OAK, GOLD, QUILT = HomeCanvas.BOARD, HomeCanvas.OAK, HomeCanvas.GOLD, HomeCanvas.QUILT
local GLASS, SCREEN, LIGHT = { 66, 123, 156 }, { 140, 222, 222 }, { 99, 214, 115 }
local CASE = { { 239, 239, 247 }, { 198, 198, 214 }, { 148, 148, 173 } }

-- The seam of a pillow, softer than INK, and the leaves of the city's quilt.
local SEAM, LEAF = { 140, 148, 181 }, { ".a", "a." }

-- The wood and the quilt of each house, which has leaves or stripes.
local STYLES = {
  city = { wood = OAK, quilt = QUILT, dots = { { 6, 28 }, { 14, 28 }, { 22, 28 }, { 10, 32 }, { 18, 32 }, { 6, 36 },
    { 14, 36 }, { 22, 36 } } },
  beach = { wood = HomeCanvas.PAINT, quilt = HomeCanvas.SEA, isStriped = true },
}

-- A line of a shape with round corners: `corner` lists how much shorter the
-- first lines are at each side; the last ones too, unless it is `open` below.
local function rounded(c, tone, box, corner, isOpen)
  local x, y, wide, high = unpack(box)
  for line = 0, high - 1 do
    local cut = corner[line + 1] or not isOpen and corner[high - line] or 0
    c:box(tone, x + cut, y + line, wide - cut * 2, 1)
  end
end

-- The board at the head, with a panel, seen from the front.
local function headboard(c, wood)
  rounded(c, INK, { 3, 3, 26, 19 }, { 4, 2, 1, 1 }, true)
  rounded(c, wood[2], { 4, 4, 24, 18 }, { 4, 2, 1 }, true)
  rounded(c, wood[1], { 5, 4, 22, 2 }, { 3, 2 }, true)
  rounded(c, wood[3], { 7, 7, 18, 11 }, { 2, 1 }, true)
  rounded(c, wood[2], { 8, 8, 16, 10 }, { 2, 1 }, true)
end

-- Puffed, on the sheet.
local function pillow(c)
  c:boxes({ { INK, 3, 17, 26, 6 }, { WHITE, 4, 17, 24, 6 }, { LINEN, 24, 17, 4, 6 } })
  rounded(c, SEAM, { 7, 10, 18, 11 }, { 2, 1 })
  rounded(c, LINEN, { 8, 11, 16, 9 }, { 2, 1 })
  rounded(c, WHITE, { 8, 11, 14, 6 }, { 2, 1 })
end

-- Over the sides of the mattress: the light comes from the left, and it hangs
-- at the feet.  Its upper edge is turned back.
local function cover(c, style)
  local quilt = style.quilt
  rounded(c, INK, { 2, 21, 28, 23 }, { 1 })
  rounded(c, quilt[2], { 3, 22, 26, 21 }, { 1 })
  c:boxes({ { WHITE, 4, 22, 24, 3 }, { LINEN, 25, 22, 3, 3 }, { LINEN, 3, 24, 26, 1 }, { quilt[3], 3, 25, 26, 1 } })
  for _, dot in ipairs(style.dots or {}) do c:stamp(LEAF, { a = quilt[1] }, dot[1], dot[2]) end
  if style.isStriped then c:boxes({ { WHITE, 3, 29, 26, 1 }, { quilt[1], 3, 31, 26, 2 }, { WHITE, 3, 34, 26, 1 } }) end
  c:boxes({ { quilt[1], 3, 26, 1, 14 }, { quilt[3], 26, 26, 3, 16 }, { quilt[3], 4, 40, 24, 3 },
    { quilt[2], 4, 40, 21, 1 } })
  if style.isStriped then c:boxes({ { LINEN, 26, 29, 3, 1 }, { quilt[2], 26, 31, 3, 2 }, { LINEN, 26, 34, 3, 1 } }) end
end

local function bed(c, style)
  local wood = style.wood
  c:boxes({ { BOARD[4], 3, 47, 27, 2 }, { BOARD[4], 30, 27, 1, 20 } })
  headboard(c, wood)
  pillow(c)
  for _, x in ipairs({ 4, 24 }) do c:boxes({ { INK, x, 42, 4, 6 }, { wood[2], x + 1, 43, 2, 4 } }) end
  c:boxes({ { INK, 3, 42, 26, 4 }, { wood[2], 4, 43, 24, 2 } })
  cover(c, style)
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
