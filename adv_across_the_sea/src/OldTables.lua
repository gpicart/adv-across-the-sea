-- The low tables of Johto's old houses, four cells wide with the cushions at
-- their sides, where one sits; and the long one of its shops.  They are told
-- apart by their cushions and by what is on them.
local folder = (...):gsub("[^.]+$", "")
local Joinery = require(folder .. "Joinery")
local Picture = require(folder .. "Picture")

local OldTables = {}

local INK, CHEST, CHINA, LEAF, PAPER = Joinery.INK, Joinery.CHEST, Joinery.CHINA, Joinery.LEAF, Joinery.PAPER
local INDIGO, PLUM, RED, IRON = Joinery.INDIGO, Joinery.PLUM, Joinery.RED, Joinery.IRON

local CUSHION = {
  "..kkkkkkkkkk..", ".kaaaaaaaaaak.", "kaaaaaaaaaabbk", "kaabbbbbbbbbbk", "kabbbbbbbbbbck", "kabbbbbccbbbck",
  "kabbbbbacbbbck", "kabbbbbbbbbbck", "kabbbbbbbbbcck", "kbbbbbbbbbccck", "kcccccccccccck", ".kkkkkkkkkkkk.",
}
local function cushion(c, tones, x, y)
  c:box(Joinery.SHADOW, x + 2, y + 12, 12, 1)
  c:stamp(CUSHION, { k = INK, a = tones[1], b = tones[2], c = tones[3] }, x, y)
end
OldTables.cushion = cushion

local TEAPOT = { "...kk.....", "..kaak....", ".kaaabkkk.", "kkaabbbk.k", "kkabbbck.k", ".kbbbcckk.", "..kkkkk..." }
local CUP = { "kkkkk", "kgGgk", "kwwbk", ".kkk." }
local SWEETS = { "..r.w.g..", ".krkwkgk.", "krrwwwggk", "kwwwwwwbk", ".kkkkkkk." }

local MOSS = { { 128, 170, 140 }, { 90, 133, 115 }, { 62, 92, 88 } }
local BRICK = { { 226, 134, 114 }, { 192, 88, 80 }, { 140, 58, 70 } }

local BOWL = { ".wwwww.", "kwwwwwk", "krrrrrk", ".krrrk.", "..kkk.." }
local FISH = { "..kkkkkkkkkk..", ".kwwwwwwwwwwk.", "kwwwssssswwswk", "kwwskssssssswk", "kwwwsssttwwswk",
  ".kbbbbbbbbbbk.", "..kkkkkkkkkk.." }
local ORANGES = { "....kkk....", "...koyok...", ".kkkoookkk.", "koyokkkoyok", "koookkkoook", "kccccccccck",
  ".kdddddddk.", "..kkkkkkk.." }

local ON = {}

-- Each puts its things from the corner (x, y) of the table's top.
function ON.tea(c, x, y)
  local inks = { k = INK, a = LEAF[1], b = LEAF[2], c = LEAF[3], g = LEAF[1], G = LEAF[2], w = CHINA[1] }
  c:stamp(TEAPOT, inks, x + 10, y)
  inks.b, inks.r = CHINA[2], RED[1]
  c:stamp(CUP, inks, x + 2, y + 3)
  c:stamp(CUP, inks, x + 23, y + 8)
  c:stamp(SWEETS, inks, x + 5, y + 10)
end

-- Rice, a grilled fish and the sticks.
function ON.meal(c, x, y)
  local inks = { k = INK, w = CHINA[1], r = RED[2], b = CHINA[2], s = IRON[1], t = CHEST[2] }
  c:stamp(BOWL, inks, x + 1, y + 1)
  c:stamp(BOWL, inks, x + 22, y + 11)
  c:stamp(FISH, inks, x + 10, y + 4)
  c:box(CHEST[4], x + 2, y + 9, 7, 1)
  c:box(CHEST[4], x + 13, y + 14, 7, 1)
end

-- A game half played on its board.
function ON.game(c, x, y)
  c:box(INK, x + 6, y, 18, 17)
  c:box(PAPER[2], x + 7, y + 1, 16, 14)
  c:box(CHEST[3], x + 7, y + 15, 16, 1)
  for i = 3, 12, 3 do
    c:box(PAPER[3], x + 7, y + 1 + i, 16, 1)
    c:box(PAPER[3], x + 7 + i, y + 1, 1, 14)
  end
  for i, at in ipairs({ { 9, 3 }, { 15, 3 }, { 12, 6 }, { 18, 6 }, { 9, 9 }, { 15, 9 }, { 18, 12 } }) do
    c:box(i % 2 == 0 and INK or CHINA[1], x + at[1], y + at[2], 2, 2)
  end
  for _, left in ipairs({ 1, 25 }) do
    c:box(INK, x + left, y + 6, 4, 6)
    c:box(left == 1 and CHINA[1] or IRON[2], x + left + 1, y + 7, 2, 4)
  end
end

-- Paper, a brush and the stone for the ink.
function ON.letters(c, x, y)
  c:box(INK, x + 5, y + 1, 14, 16)
  c:box(PAPER[1], x + 6, y + 2, 12, 14)
  for i, high in ipairs({ 10, 7, 9 }) do c:box(IRON[1], x + 19 - i * 4, y + 4, 1, high) end
  c:box(RED[2], x + 7, y + 13, 2, 2)
  c:box(INK, x + 21, y + 3, 6, 8)
  c:box(IRON[1], x + 22, y + 4, 4, 2)
  c:box(IRON[3], x + 22, y + 6, 4, 4)
  c:box(CHEST[4], x + 21, y + 14, 6, 1)
  c:box(INK, x + 19, y + 14, 2, 1)
end

function ON.oranges(c, x, y)
  c:stamp(ORANGES, { k = INK, o = { 239, 156, 74 }, y = { 255, 206, 123 }, c = CHEST[1], d = CHEST[3] }, x + 9, y + 3)
  local inks = { k = INK, g = LEAF[1], G = LEAF[2], w = CHINA[1], b = CHINA[2] }
  c:stamp(CUP, inks, x + 2, y + 2)
  c:stamp(CUP, inks, x + 23, y + 11)
end

-- A length of red cloth with leaves on it, half sewn, and the scissors.
local LEAF_OF_MAPLE = { ".y.", "yyy", ".o." }
function ON.cloth(c, x, y)
  c:box(INK, x, y + 1, 21, 13)
  c:box(RED[2], x, y + 2, 20, 11)
  c:box(RED[1], x, y + 2, 20, 1)
  c:box(RED[3], x, y + 12, 20, 1)
  for _, at in ipairs({ { 2, 4 }, { 8, 8 }, { 12, 3 }, { 16, 8 } }) do
    c:stamp(LEAF_OF_MAPLE, { y = Joinery.GOLD[1], o = Joinery.GOLD[3] }, x + at[1], y + at[2])
  end
  c:box(PAPER[1], x + 20, y + 5, 3, 1)
  c:stamp({ "s...s", ".s.s.", "..k..", "kk.kk", "kk.kk" }, { s = IRON[1], k = INK }, x + 24, y + 3)
  c:stamp({ ".kkk.", "kaabk", "kaabk", ".kkk." }, { k = INK, a = Joinery.GOLD[1], b = Joinery.GOLD[2] }, x + 24, y + 12)
end

local function legs(c)
  c:box(Joinery.SHADOW, 18, 28, 32, 6)
  for _, x in ipairs({ 18, 43 }) do
    c:box(INK, x, 24, 4, 9)
    c:box(CHEST[4], x + 1, 24, 2, 8)
  end
end

-- For the cold: a quilt that hangs all around, down to the floor.
local function quilt(c, tones)
  c:box(Joinery.SHADOW, 16, 33, 36, 2)
  c:box(INK, 14, 5, 36, 28)
  c:box(tones[2], 15, 6, 34, 26)
  c:box(tones[3], 15, 29, 34, 3)
  for x = 17, 45, 7 do
    c:box(tones[1], x, 29, 3, 2)
    c:box(tones[3], x + 4, 27, 1, 5)
  end
end

local function top(c)
  c:box(INK, 16, 1, 32, 26)
  c:box(INK, 17, 0, 30, 28)
  c:box(CHEST[4], 17, 23, 30, 4)
  c:box(CHEST[3], 18, 23, 28, 2)
  c:box(CHEST[2], 17, 1, 30, 21)
  c:box(CHEST[1], 18, 1, 28, 1)
  c:box(CHEST[1], 17, 2, 1, 19)
end

-- Two cells of table and a cushion at each side of both.
local function tableOf(left, right, set, cover)
  return function()
    return Picture.draw(64, 40, function(c)
      for i, tones in ipairs({ left, right }) do
        local x = i == 1 and 0 or 50
        cushion(c, tones, x, 2)
        cushion(c, tones, x, 18)
      end
      if cover then quilt(c, cover) else legs(c) end
      top(c)
      set(c, 17, 3)
    end)
  end
end

-- A long table where things are shown, three cells by one and a half.
function OldTables.counter()
  return Picture.draw(48, 32, function(c)
    c:box(Joinery.SHADOW, 3, 22, 44, 3)
    c:box(INK, 1, 0, 46, 22)
    c:box(CHEST[2], 2, 1, 44, 12)
    c:box(CHEST[1], 2, 1, 44, 1)
    c:box(Joinery.INDIGO[2], 14, 1, 20, 12)
    c:box(Joinery.INDIGO[1], 15, 1, 1, 12)
    c:box(Joinery.INDIGO[1], 32, 1, 1, 12)
    c:box(CHEST[4], 2, 14, 44, 7)
    c:box(CHEST[3], 2, 14, 44, 5)
    c:box(Joinery.INDIGO[3], 14, 13, 20, 5)
    for x = 9, 45, 12 do c:box(CHEST[4], x, 14, 1, 7) end
  end)
end

-- `pieces`: those of src/Furniture.lua.
function OldTables.add(pieces)
  local tables = {
    lowTable = tableOf(INDIGO, PLUM, ON.tea),
    mealTable = tableOf(BRICK, BRICK, ON.meal),
    gameTable = tableOf(MOSS, MOSS, ON.game),
    letterTable = tableOf(PLUM, PLUM, ON.letters),
    sewingTable = tableOf(PLUM, INDIGO, ON.cloth),
    quiltTable = tableOf(INDIGO, INDIGO, ON.oranges, BRICK),
  }
  for name, draw in pairs(tables) do
    pieces[name] = { draw = draw, high = 3, flat = true, solid = { ".##.", ".##." } }
  end
  pieces.counter = { draw = OldTables.counter, high = 2, flat = true, solid = { "###", "..." } }
  return pieces
end

return OldTables
