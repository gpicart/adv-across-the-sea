-- What there is in Goldenrod City's GAME CORNER: the counters, the rows of
-- machines with their seats and the plants of Celadon's, on the plan of
-- Crystal's room, and a table that we draw.
local Picture = require((...):gsub("[^.]+$", "") .. "Picture")

local CasinoPieces = {}

CasinoPieces.PAIR = "building__game_corner"
CasinoPieces.wall = { pair = CasinoPieces.PAIR, rows = { 0x281, 0x289, 0x292 }, floor = 0x291, shade = 0x292 }

local FLOOR = 0x291
local LEFT_SEATS, RIGHT_SEATS = { 0x2B2, 0x2BA }, { 0x2B3, 0x2BB }
-- The machines of VOLTORB FLIP are green, and their screens red.
local FLIP = { [{ 165, 74, 33 }] = { 33, 107, 74 }, [{ 214, 115, 58 }] = { 49, 156, 99 },
  [{ 239, 148, 99 }] = { 90, 198, 132 }, [{ 255, 189, 99 }] = { 132, 222, 156 },
  [{ 165, 255, 181 }] = { 239, 99, 82 } }
local SEATS = 6 -- to a side

local function piece(rows, solid) return { pair = CasinoPieces.PAIR, whole = true, rows = rows, solid = solid } end

-- A row of machines seen from its end; without its right half at the wall.
local function machines(atWall)
  local rows, solid = { { FLOOR, 0x2A8, 0x2A9, FLOOR } }, { "...." }
  for seat = 1, SEATS do
    local last = seat == SEATS
    rows[seat + 1] = { seat == 1 and 0x2AA or LEFT_SEATS[seat % 2 + 1], last and 0x2C0 or 0x2B8,
      last and 0x2C1 or 0x2B9, seat == 1 and 0x2AB or RIGHT_SEATS[seat % 2 + 1] }
    solid[seat + 1] = ".##."
  end
  rows[#rows + 1], solid[#solid + 1] = { FLOOR, 0x2C8, 0x2C9, 0x288 }, "...."
  if atWall then
    for i, row in ipairs(rows) do row[4], solid[i] = nil, solid[i]:sub(1, 3) end
  end
  return piece(rows, solid)
end

local function dyes()
  local out = {}
  for from, to in pairs(FLIP) do out[Picture.color(from)] = Picture.color(to) end
  return out
end

-- Where coins are sold: shelves on both sides of who sells them.
local function coinDesk()
  return piece({
    { 0x285, 0x286, 0x281, 0x281, 0x281, 0x285, 0x286, 0x281, 0x281 },
    { 0x28D, 0x28E, 0x289, 0x289, 0x289, 0x28D, 0x28E, 0x287, 0x289 },
    { 0x2C4, 0x2C7, 0x2B4, 0x2B5, 0x2B6, 0x2C6, 0x314, 0x28F, 0x292 },
    { 0x2A1, 0x2A2, 0x2BC, 0x2BD, 0x2BE, 0x2A0, 0x2A1, 0x2A3, 0x293 },
    { 0x292, 0x290, 0x290, 0x290, 0x290, 0x290, 0x290, 0x290, 0x288 },
  }, { "#########", "#########", ".......#.", "##ccc###.", "........." })
end

-- And where they are changed for prizes.
local function prizeDesk()
  return piece({
    { 0x281, 0x281, 0x281, 0x281, 0x281, 0x281 },
    { 0x287, 0x289, 0x289, 0x289, 0x289, 0x289 },
    { 0x297, 0x2B4, 0x2B5, 0x2B5, 0x2B5, 0x2B6 },
    { 0x29B, 0x2BC, 0x2BD, 0x2BD, 0x2BD, 0x2BE },
    { 0x2AC, 0x290, 0x290, 0x290, 0x290, 0x290 },
  }, { "######", "######", "#.....", "#ccccc", "......" })
end

-- The shelves on the wall behind it, down to their feet.
local function shelves()
  return { pair = CasinoPieces.PAIR, cut = { 0, 0, 32, 40 },
    rows = { { 0x285, 0x286 }, { 0x28D, 0x28E }, { 0x2C4, 0x2C7 } } }
end

local INK, WHITE = { 82, 82, 107 }, { 255, 255, 255 }
local TOP = { { 214, 255, 222 }, { 165, 255, 181 }, { 123, 214, 148 } }
local FRONT = { { 173, 173, 165 }, { 132, 132, 132 } }
local SHADOW = { 181, 99, 0 }
local DRINKS = { { { 255, 173, 90 }, { 222, 107, 66 } }, { { 140, 198, 255 }, { 74, 132, 198 } } }

local function glass(c, tones, x, y)
  c:box(INK, x, y, 6, 9)
  c:box(WHITE, x + 1, y + 1, 4, 1)
  c:box(tones[1], x + 1, y + 2, 4, 5)
  c:box(tones[2], x + 3, y + 3, 2, 4)
  c:box(WHITE, x + 1, y + 2, 1, 3)
end

local function drawTable()
  return Picture.draw(32, 32, function(c)
    c:box(SHADOW, 3, 29, 29, 3)
    c:box(INK, 1, 9, 30, 21)
    c:box(WHITE, 2, 10, 28, 13)
    c:box(TOP[2], 4, 12, 24, 9)
    c:box(TOP[1], 4, 12, 24, 1)
    c:box(TOP[3], 4, 20, 24, 1)
    c:box(FRONT[1], 2, 23, 28, 1)
    c:box(FRONT[2], 2, 25, 28, 4)
    glass(c, DRINKS[1], 7, 11)
    glass(c, DRINKS[2], 19, 12)
  end)
end

function CasinoPieces.add(pieces)
  pieces.coinDesk, pieces.prizeDesk, pieces.prizeShelves = coinDesk(), prizeDesk(), shelves()
  pieces.machineRow, pieces.machinesAtWall = machines(false), machines(true)
  pieces.machinesAtWall.dyes = dyes()
  pieces.casinoPlant = piece({ { 0x2D5 }, { 0x2D6 } }, { ".", "#" })
  pieces.casinoMat = piece({ { 0x2D0, 0x2D1, 0x2D2 }, { 0x01A, 0x01B, 0x01C } })
  pieces.casinoSeatLeft = { pair = CasinoPieces.PAIR, rows = { { 0x2B2 } } }
  pieces.casinoSeatRight = { pair = CasinoPieces.PAIR, rows = { { 0x2B3 } } }
  pieces.drinksTable = { draw = drawTable, high = 2, solid = { "##", "##" } }
end

return CasinoPieces
