-- What a flower shop has, drawn anew: a stand in two steps with plants in their
-- pots, each kind with a shape of its own, and buckets of cut flowers.
local folder = (...):gsub("[^.]+$", "")
local Joinery = require(folder .. "Joinery")
local Picture = require(folder .. "Picture")

local FlowerStand = {}

local INK, CHEST = Joinery.INK, Joinery.CHEST
local LEAF = { { 148, 190, 115 }, { 90, 145, 90 }, { 55, 98, 78 } }
local RED = { { 233, 138, 122 }, { 199, 76, 80 }, { 142, 50, 70 } }
local YELLOW = { { 250, 226, 141 }, { 230, 180, 82 }, { 180, 126, 62 } }
local PINK = { { 249, 211, 218 }, { 228, 150, 175 }, { 176, 96, 132 } }
local BLUE = { { 186, 203, 236 }, { 118, 144, 204 }, { 78, 94, 158 } }
local WHITE = { { 255, 255, 250 }, { 230, 230, 236 }, { 178, 182, 206 } }

-- Thirteen pixels wide: 1, 2 and 3 are the flower, from the light to the
-- shade, h its heart, and a, b and c the leaves.
local PLANTS = {
  tulips = { "..1.....1....", ".121...121...", ".1221.1221...", ".12231223.1..", "..23.1223121.", "...b..231223.",
    ".a.b.a.b1223.", ".ab.bab.b23a.", "..abbabbb.ab.", "..babbabbabb.", "...bcbbcbbc..", "....ccbccc..." },
  hydrangea = { "....1212.....", "..12121221...", ".1211212122..", "121212212212.", "212122122123.", "122123221232.",
    ".2212232232..", "ab2332232ab..", "aabb3333aabb.", ".aabbccaabbc.", "..bbcccbbcc..", "....cc.cc...." },
  camellia = { "....bab......", "..ab121ba....", ".ab12h21bab..", ".b.b121bab1b.", "ab1babab12h2.", "a12h2babb121.",
    "bb121abab1bc.", ".babbab121bc.", "..bcab12h2c..", "..cbbcb121c..", "...ccbcbcc...", ".....cccc...." },
  daisies = { "...1.........", "..121...1....", ".12h21.121...", "..121.12h21..", "a..1.1.121.a.", ".ab.121.1.ab.",
    ".ba12h21bab..", "..ab121bab.a.", "a.bab1babbab.", ".abbabbabbc..", "..bcbbcbbc...", "...cccccc...." },
  fern = { "......a......", "..a..ab..a...", ".aba.ab.aba..", "a.abababa.ab.", "ab.abbabab.b.", ".abababbabab.",
    "a.babbabab.a.", "abababbababb.", ".b.bbcbbcb.b.", "a.abccbccba..", ".b.bcccccb.b.", "....ccccc...." },
}

local function inks(tones, heart)
  return { ["1"] = tones[1], ["2"] = tones[2], ["3"] = tones[3], h = heart or tones[3], a = LEAF[1], b = LEAF[2],
    c = LEAF[3] }
end

-- What each stand has, from the back to the front: the plant, its colours, its
-- pot and the heart of its flowers.
local CLAY, CHINA, INDIGO = Joinery.CLAY, Joinery.CHINA, Joinery.INDIGO
local LEFT = {
  { { "tulips", RED, CLAY }, { "fern", WHITE, CHINA }, { "hydrangea", BLUE, CLAY } },
  { { "camellia", PINK, INDIGO, YELLOW[2] }, { "daisies", WHITE, CLAY, YELLOW[2] },
    { "tulips", YELLOW, CHINA } },
}
local RIGHT = {
  { { "hydrangea", PINK, CHINA }, { "tulips", WHITE, INDIGO }, { "fern", WHITE, CLAY } },
  { { "tulips", RED, CHINA }, { "hydrangea", BLUE, INDIGO }, { "camellia", RED, CLAY, YELLOW[2] } },
}

local function pot(c, tones, x, y)
  c:box(INK, x, y, 11, 3)
  c:box(INK, x + 1, y + 3, 9, 5)
  c:box(tones[1], x + 1, y + 1, 9, 1)
  c:box(tones[2], x + 2, y + 3, 7, 4)
  c:box(tones[1], x + 2, y + 3, 2, 4)
  c:box(tones[3], x + 8, y + 3, 1, 4)
end

-- A step of the stand with its three plants; `y` is the edge of its board.
local function row(c, plants, y, deep)
  c:box(INK, 0, y - 6, 48, 9 + deep)
  c:box(CHEST[1], 1, y - 5, 46, 6)
  c:box(CHEST[2], 1, y + 2, 46, deep)
  c:box(CHEST[3], 1, y + 1 + deep, 46, 1)
  for i, plant in ipairs(plants) do
    local x = i * 15 - 13
    c:box(CHEST[2], x + 3, y - 2, 11, 2)
    pot(c, plant[3], x + 1, y - 9)
    c:stamp(PLANTS[plant[1]], inks(plant[2], plant[4]), x, y - 19)
  end
end

local function stand(stock)
  return function()
    return Picture.draw(48, 48, function(c)
      Joinery.shadow(c, 0, 40, 48, 6)
      row(c, stock[1], 20, 3)
      c:box(INK, 0, 26, 48, 9)
      c:box(CHEST[4], 1, 26, 46, 9)
      row(c, stock[2], 41, 3)
      c:box(INK, 1, 46, 4, 2)
      c:box(INK, 43, 46, 4, 2)
    end)
  end
end

FlowerStand.left, FlowerStand.right = stand(LEFT), stand(RIGHT)

-- Cut flowers with their stems, in a bucket of wood with two hoops.
local CUT = {
  tulips = {
    "......1..1.....", ".1...121121....", "121..122122.1..", "1221.23.23.121.", "1223..b.b..1221",
    ".23.1.b.b.11223", "..b121b.b121.2.", "..b1221bb122b..", "...b23.bb23.b..", "a..bb.bbb.bb..a",
    ".ab.bbbbbbb.ab.", "..abbbbbbbbab.." },
  suns = {
    "......111......", ".111.11h11.111.", "11h111hhh111h11", "1hhh111h111hhh1", "11h11.111.11h11",
    ".111...b...111.", "..b...111...b..", "a.bb.11h11.bb..", ".abbb1hhh1bbb.a", "a.bbb11h11bbba.",
    ".ab.bb111bb.ab.", "..abbbbbbbbab.." },
  irises = {
    "...1......1....", "..121.1..121...", "..1221121122...", "...231221223...", ".1..b.2323b..1.",
    "121.b..bb.b.121", "1221b1.bb1b1223", ".23bb121121b23.", "..b.b12212b.b..", "a..bbb23b2bb..a",
    ".ab.bbbbbbb.ab.", "..abbbbbbbbab.." },
}

local function bucket(name, tones, heart)
  return Picture.draw(16, 32, function(c)
    Joinery.shadow(c, 2, 20, 12, 11)
    c:box(INK, 1, 18, 14, 3)
    c:box(INK, 2, 21, 12, 10)
    c:box(CHEST[1], 2, 19, 12, 1)
    c:box(CHEST[2], 3, 21, 10, 9)
    for x = 5, 11, 3 do c:box(CHEST[3], x, 21, 1, 9) end
    c:box(CHEST[1], 3, 21, 1, 9)
    c:box(Joinery.IRON[1], 3, 23, 10, 1)
    c:box(Joinery.IRON[1], 3, 28, 10, 1)
    c:stamp(CUT[name], inks(tones, heart), 0, 7)
  end)
end

function FlowerStand.red() return bucket("tulips", RED) end
function FlowerStand.yellow() return bucket("suns", YELLOW, { 128, 86, 66 }) end
function FlowerStand.blue() return bucket("irises", BLUE) end

return FlowerStand
