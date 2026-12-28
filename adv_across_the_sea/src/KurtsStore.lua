-- Where KURT keeps things (src/KurtsWorkshop.lua): the BALLS that are
-- finished, on their shelves, the APRICORNS in their baskets, and his books.
local folder = (...):gsub("[^.]+$", "")
local Crafts = require(folder .. "KurtsCrafts")
local Tones = require(folder .. "KurtsTones")

local KurtsStore = {}

local INK, WOOD, TIMBER, STRAW, STEEL = Tones.INK, Tones.WOOD, Tones.TIMBER, Tones.STRAW, Tones.STEEL

local function plank(c, x, y, w)
  c:box(WOOD[1], x, y, w, 1)
  c:box(WOOD[3], x, y + 1, w, 1)
  c:box(INK, x, y + 2, w, 1)
end

-- Four drawers with iron at their corners.
local function chest(c, x, y, w)
  for row = 0, 1 do
    for side = 0, 1 do
      local wide = math.floor(w / 2)
      local left, high = x + side * wide, y + row * 7
      c:box(INK, left, high, wide, 7)
      c:box(TIMBER[2], left + 1, high + 1, wide - 2, 5)
      c:box(TIMBER[1], left + 1, high + 1, wide - 2, 1)
      c:box(STEEL[4], left + 1, high + 1, 2, 2)
      c:box(STEEL[4], left + wide - 3, high + 1, 2, 2)
      c:box(STEEL[2], left + math.floor(wide / 2) - 1, high + 3, 4, 1)
    end
  end
end

-- Two rows of BALLS over a chest of drawers with iron at its corners.
function KurtsStore.shelves(c, x, y)
  local wide = 42
  c:box(INK, x, y, wide, 45)
  c:box(WOOD[2], x + 1, y + 1, wide - 2, 2)
  c:box(WOOD[1], x + 1, y + 1, wide - 2, 1)
  c:box(WOOD[5], x + 3, y + 4, wide - 6, 26)
  for _, side in ipairs({ 1, wide - 3 }) do c:box(WOOD[2], x + side, y + 3, 2, 27) end
  for row, kinds in ipairs({ { 1, 5, 3 }, { 7, 4, 2 } }) do
    local foot = y + 2 + row * 13
    plank(c, x + 3, foot, wide - 6)
    for i, kind in ipairs(kinds) do Crafts.ball(c, kind, x + 4 + (i - 1) * 12, foot - 11) end
  end
  chest(c, x, y + 31, wide)
end

-- A round basket seen from a little above, full of one kind.
function KurtsStore.basket(c, kind, x, y)
  for dy = 0, 9 do
    local half = 8 - math.floor(dy * dy / 34)
    for dx = -half, half - 1 do
      local isEdge = dx == -half or dx == half - 1 or dy == 9
      local weave = (math.floor((dx + 16) / 3) + math.floor(dy / 2)) % 2
      local tone = dy < 2 and 1 or weave == 0 and 2 or 3
      c:dot(isEdge and INK or STRAW[dx > 4 and math.min(4, tone + 1) or tone], x + 8 + dx, y + 11 + dy)
    end
  end
  for _, spot in ipairs({ { 4, 1 }, { 0, 4 }, { 7, 4 }, { 3, 6 } }) do
    Crafts.apricorn(c, kind, x + spot[1], y + spot[2])
  end
  c:box(INK, x + 1, y + 13, 14, 1)
  c:box(STRAW[1], x + 1, y + 14, 14, 1)
end

local SPINES = { { 214, 74, 66 }, { 74, 115, 181 }, { 239, 198, 82 }, { 82, 148, 107 }, { 140, 99, 165 },
  { 222, 214, 198 } }

local function books(c, x, y, w, seed)
  local at, i = x, seed
  while at < x + w - 3 do
    local wide, high = 3 + i % 2, 8 + (i * 5) % 3
    local tone = SPINES[(i * 5) % #SPINES + 1]
    c:box(INK, at, y - high - 1, wide + 1, high + 1)
    c:box(tone, at + 1, y - high, wide - 1, high)
    c:box(Tones.PAPER[1], at + 1, y - high + 2, wide - 1, 1)
    at, i = at + wide, i + 1
  end
end

function KurtsStore.bookcase(c, x, y)
  c:box(INK, x, y, 30, 41)
  c:box(WOOD[2], x + 1, y + 1, 28, 39)
  c:box(WOOD[1], x + 1, y + 1, 28, 1)
  c:box(WOOD[1], x + 1, y + 1, 1, 39)
  for row = 0, 2 do
    c:box(WOOD[5], x + 3, y + 4 + row * 12, 24, 11)
    books(c, x + 3, y + 15 + row * 12, 24, row * 3 + 1)
  end
  Crafts.ball(c, 4, x + 15, y + 28)
end
KurtsStore.chest = chest

return KurtsStore
