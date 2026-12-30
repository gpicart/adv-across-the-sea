-- The furniture of the houses of the player's: the bed and the desk with the PC.
local HomeCanvas = require((...):gsub("[^.]+$", "") .. "HomeCanvas")

local HomePieces = {}

local INK, WHITE, LINEN, RED = HomeCanvas.INK, HomeCanvas.WHITE, HomeCanvas.LINEN, HomeCanvas.RED
local BOARD, OAK, GOLD, QUILT = HomeCanvas.BOARD, HomeCanvas.OAK, HomeCanvas.GOLD, HomeCanvas.QUILT
local GLASS, SCREEN, LIGHT = { 66, 123, 156 }, { 140, 222, 222 }, { 99, 214, 115 }
local CASE = { { 239, 239, 247 }, { 198, 198, 214 }, { 148, 148, 173 } }

-- The wood of each house, and its cover: the sheet is of a pale tint of it,
-- in the light and in the shade.
local STYLES = {
  city = { wood = OAK, quilt = QUILT, sheet = { { 247, 255, 239 }, { 222, 239, 214 }, { 181, 214, 181 } } },
  beach = { wood = HomeCanvas.PAINT, quilt = HomeCanvas.SEA,
    sheet = { { 255, 255, 255 }, { 222, 239, 255 }, { 173, 206, 239 } } },
}

-- As large as those of the games: 24 pixels wide.  A board at the head, a
-- pillow, and a cover that is turned back and falls over the sides.
local BED = {
  "...kkkkkkkkkkkkkkkkkk...",
  "..kwwwwwwwwwwwwwwwwwWk..",
  ".kwwWWWWWWWWWWWWWWWWWDk.",
  ".kwWDDDDDDDDDDDDDDDDWDk.",
  ".kwWDDDDDDDDDDDDDDDDWDk.",
  ".kwWDkkkkkkkkkkkkkkDWDk.",
  ".kwWkppppppppppppPPkWDk.",
  ".kwWkppppppppppppPPkWDk.",
  ".kwWkpppppppppppPPPkWDk.",
  ".kwWkPppppppppPPPPPkWDk.",
  ".kwkkkkkkkkkkkkkkkkkkDk.",
  "..kqllllllllllllllqqQk..",
  ".kqlllllllllllllllqqQQk.",
  "kqqllllllllllllllqqqQQQk",
  "kqffffffffffffffffssssQk",
  "kfqqqqqqqqqqqqqqqqQQQQsk",
  "=",
  "kfffffffffffffffsssssSSk",
  "kssssssssssssssssssssSSk",
  "kSkkkkkkkkkkkkkkkkkkkkSk",
  ".kkwwwwwwwwwwwwwwwwWWkk.",
  ".kkkkkkkkkkkkkkkkkkkkkk.",
  "..kWk..............kWk..",
  "..kkk..............kkk..",
}
local SHEET, SHEETS = "kffffffffffffffffssssSSk", 11 -- where "=" is
local LEFT = 4 -- in the middle of its two cells

local function bed(c, style)
  local wood, quilt, sheet = style.wood, style.quilt, style.sheet
  local inks = { k = INK, w = wood[1], W = wood[2], D = wood[3], p = WHITE, P = LINEN, l = quilt[1], q = quilt[2],
    Q = quilt[3], f = sheet[1], s = sheet[2], S = sheet[3] }
  c:boxes({ { BOARD[4], LEFT + 24, 16, 2, 17 }, { BOARD[4], LEFT + 3, 32, 20, 2 } })
  local y = 0
  for _, row in ipairs(BED) do
    for _ = 1, row == "=" and SHEETS or 1 do
      c:stamp({ row == "=" and SHEET or row }, inks, LEFT, y)
      y = y + 1
    end
  end
end

-- The shade of the desk's lamp, that shines at night (src/HomeLight.lua).
HomePieces.LAMP = { x = 22, y = 3, w = 7, h = 5 }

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
  return HomeCanvas.picture(32, 34, function(c) bed(c, STYLES[style]) end)
end

function HomePieces.desk(style)
  return HomeCanvas.picture(32, 34, function(c) desk(c, STYLES[style]) end)
end

return HomePieces
