-- The shop of sweets of Mahogany Town, laid out as Crystal's: people come in
-- over stone, the goods are on stands at the edge of the straw floor, and who
-- owns the shop sits on it, behind a small counter.
local folder = (...):gsub("[^.]+$", "")
local Joinery = require(folder .. "Joinery")
local OldTables = require(folder .. "OldTables")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local SouvenirShop = {}

local INK, CHEST, BEAM, PAPER = Joinery.INK, Joinery.CHEST, Joinery.BEAM, Joinery.PAPER
local RED, GOLD, LEAF, PLUM, INDIGO = Joinery.RED, Joinery.GOLD, Joinery.LEAF, Joinery.PLUM, Joinery.INDIGO
local STONE, IRON, CLAY = Joinery.STONE, Joinery.IRON, Joinery.CLAY
local WIDE, LOW, HIGH = 160, 7, 64 -- the ground: its width, its edge above and its height

-- A letter for each pixel: a, b and c are the colours of the thing itself.
local GOODS = {
  -- The RAGECANDYBAR: GYARADOS' face on its paper, tied at both ends.
  bar = { "k.........k", "kakkkkkkkak", "kaaaaaaaaak", ".kbwbbbwbk.", ".kbkwbwkbk.", ".kbbbbbbbk.", ".kwkwkwkwk.",
    ".kbbbbbbbk.", "kccccccccck", "kckkkkkkkck", "k.........k" },
  -- A box of them, open, that shows its rows.
  box = { ".kkkkkkkkk.", "kaaaaaaaaak", "kawawawawak", "kababababak", "kkkkkkkkkkk", "kbbbwwwbbbk", "kbbwrrrwbbk",
    "kbbwrrrwbbk", "kbbbwwwbbbk", "kcccccccck.", "kkkkkkkkkkk" },
  -- Sweets in a jar of glass.
  jar = { "...kkkkk...", "..kyyyyyk..", "..kkkkkkk..", ".kwggggggk.", ".kwarbargk.", ".kwrbarabk.", ".kwbarbrgk.",
    ".kwarbarbk.", ".kwrbarbgk.", ".kggggggsk.", "..kkkkkkk.." },
  -- A MAGIKARP of clay, for luck.
  carp = { "....yk.....", "...kyyk....", ".kkaaaakk.k", "kaaaaaaakkk", "kwkaababakk", "kwwaababaak", "pkaabababkk",
    ".kkaaaakkbk", "p..kyyk..kk", "..kkkkkkk..", "..kccccck.." },
}

local function inks(tones)
  return { k = INK, a = tones[1], b = tones[2], c = tones[3], w = PAPER[1], y = GOLD[2], r = RED[2],
    g = { 206, 222, 239 }, s = STONE[2], p = GOLD[3] }
end

-- What each stand has: few things, one for each cell.
local SWEETS = { { "box", RED }, { "bar", RED }, { "bar", INDIGO }, { "box", INDIGO } }
local KEEPSAKES = { { "carp", RED }, { "jar", LEAF }, { "jar", GOLD }, { "carp", GOLD } }

-- The cloth that hangs from a stand.
local function skirt(c, y, high)
  c:box(INK, 0, y, 64, high + 1)
  c:box(RED[2], 1, y, 62, high)
  c:box(RED[3], 1, y, 62, 1)
  c:box(PAPER[1], 1, y + high - 3, 62, 1)
end

-- A low table with a single row of goods.
local function stand(goods)
  return function()
    return Picture.draw(64, 32, function(c)
      Joinery.shadow(c, 0, 2, 64, 27)
      c:box(INK, 0, 2, 64, 20)
      c:box(CHEST[1], 1, 3, 62, 1)
      c:box(CHEST[2], 1, 4, 62, 14)
      c:box(CHEST[3], 1, 18, 62, 2)
      skirt(c, 20, 10)
      for i, thing in ipairs(goods) do
        local x = i * 16 - 13
        c:box(CHEST[3], x + 1, 16, 11, 1)
        c:stamp(GOODS[thing[1]], inks(thing[2]), x, 5)
      end
    end)
  end
end

local function slab(x, y)
  local row = math.floor(y / 16)
  local isSeam = y % 16 == 0 or (x + row % 2 * 16) % 32 == 0
  local spot = Pixels.chance(x, y, 53)
  return isSeam and STONE[3] or spot < 0.025 and STONE[1] or spot > 0.975 and STONE[3] or STONE[2]
end

-- The stone where people come in, lower than the straw: the edge of that
-- floor is seen, with the shade it throws.
function SouvenirShop.ground()
  return Picture.draw(WIDE, HIGH, function(c)
    for y = LOW, HIGH - 1 do
      for x = 0, WIDE - 1 do
        local isDark = y < LOW + 5 or x < 6
        c:dot(isDark and Joinery.shade(slab(x, y), 0.84) or slab(x, y), x, y)
      end
    end
    c:box(BEAM[1], 0, 0, WIDE, 2)
    c:box(BEAM[2], 0, 2, WIDE, 1)
    c:box(BEAM[3], 0, 3, WIDE, LOW - 4)
    c:box(INK, 0, LOW - 1, WIDE, 1)
    for x = 0, WIDE - 1, 32 do c:box(INK, x, 2, 1, LOW - 2) end
  end)
end

-- A mat for the feet, and the sill past it.
function SouvenirShop.mat()
  return Picture.draw(48, 32, function(c)
    c:box(Joinery.SHADOW, 3, 4, 44, 12)
    c:box(INK, 1, 1, 46, 14)
    c:box(LEAF[3], 2, 2, 44, 12)
    for y = 3, 12, 2 do
      for x = 4 + y % 4, 43, 4 do c:box(LEAF[2], x, y, 2, 1) end
    end
    c:box(GOLD[3], 2, 2, 1, 12)
    c:box(GOLD[3], 45, 2, 1, 12)
    c:box(INK, 0, 16, 48, 8)
    c:box(STONE[1], 1, 17, 46, 1)
    c:box(STONE[3], 1, 18, 46, 4)
  end)
end

-- Seen from its short side, with who sells at its left.
function SouvenirShop.counter()
  return Picture.draw(16, 32, function(c)
    c:box(Joinery.SHADOW, 14, 7, 2, 19)
    c:box(Joinery.SHADOW, 3, 25, 11, 2)
    c:box(INK, 1, 0, 13, 25)
    c:box(CHEST[2], 2, 1, 11, 16)
    c:box(CHEST[1], 2, 1, 11, 1)
    c:box(CHEST[1], 2, 2, 1, 15)
    c:box(INK, 2, 17, 11, 1)
    c:box(CHEST[3], 2, 18, 11, 6)
    c:box(CHEST[4], 4, 19, 7, 4)
    c:box(CHEST[2], 5, 20, 5, 2)
  end)
end

-- Where the owner sits.
function SouvenirShop.cushion()
  return Picture.draw(16, 16, function(c) OldTables.cushion(c, PLUM, 1, 1) end)
end

local AERIAL = { { 12, 2 }, { 11, 3 }, { 10, 4 }, { 9, 5 }, { 8, 6 } }

-- The radio of the shop, over its chest: it is never off.
function SouvenirShop.radio()
  return Picture.draw(16, 48, function(c)
    Joinery.crate(c, CHEST, 0, 17, 15, 6, 15)
    Joinery.shadow(c, 0, 37, 15, 4)
    Joinery.drawer(c, CHEST, 1, 25, 13, 7)
    Joinery.drawer(c, CHEST, 1, 32, 13, 7)
    for _, at in ipairs(AERIAL) do c:dot(IRON[1], at[1], at[2]) end
    c:box(INK, 1, 7, 13, 13)
    Joinery.face(c, BEAM, 2, 8, 11, 11)
    c:box(CLAY[2], 3, 10, 5, 7)
    for y = 11, 15, 2 do c:box(BEAM[4], 4, y, 3, 1) end
    c:box(GOLD[1], 9, 10, 3, 2)
    c:dot(RED[2], 10, 10)
    c:box(INK, 9, 14, 3, 3)
    c:dot(STONE[1], 10, 15)
  end)
end

-- The steps of the hidden way, from the floor: each is lower than the one
-- before it, and less light gets there.  Its tread, and its edge.
local STEPS = {
  { { 206, 206, 222 }, { 247, 247, 255 } }, { { 165, 165, 189 }, { 206, 206, 222 } },
  { { 123, 123, 156 }, { 156, 156, 181 } }, { { 82, 82, 115 }, { 107, 107, 140 } },
  { { 49, 49, 74 }, { 66, 66, 99 } },
}
local DARK, DIM = { 16, 16, 33 }, { 57, 49, 74 }
local FLOOR, NEAR = 12, 30 -- where the hole begins, and its edge in front

-- A niche that the cabinet hid, with a hole for floor.
local function niche(c)
  c:box(INK, 0, 0, 32, 32)
  c:box(BEAM[2], 1, 1, 30, 31)
  c:box(BEAM[1], 1, 1, 30, 1)
  c:box(BEAM[1], 1, 1, 1, 31)
  c:box(INK, 2, 3, 28, 29)
  c:box(Joinery.shade(PAPER[2], 0.7), 3, 4, 26, FLOOR - 4)
  c:box(Joinery.shade(PAPER[2], 0.5), 3, 4, 26, 2)
  c:box(INK, 3, FLOOR - 1, 26, 1)
  c:box(DIM, 3, FLOOR, 26, NEAR - FLOOR)
  c:box(CHEST[1], 3, NEAR, 26, 1)
  c:box(CHEST[3], 3, NEAR + 1, 26, 1)
end

-- Stairs that go down to the right, into the dark, along their handrail.
function SouvenirShop.stairs()
  return Picture.draw(32, 32, function(c)
    niche(c)
    for i, step in ipairs(STEPS) do
      local x, y = i * 5 - 2, FLOOR + i * 3 - 1
      c:box(DARK, x, FLOOR + i, 29 - x, NEAR - FLOOR - i)
      c:box(step[1], x, y, 5, NEAR - y)
      c:box(step[2], x, y, 5, 2)
      c:box(Joinery.shade(step[1], 0.72), x + 4, y, 1, NEAR - y)
    end
    c:box(INK, 3, NEAR - 1, 26, 1)
    for x = 3, 28 do
      local y = FLOOR - 4 + math.floor((x - 3) * 0.6)
      c:box(CHEST[1], x, y, 1, 1)
      c:box(CHEST[3], x, y + 1, 1, 1)
      c:box(INK, x, y + 2, 1, 1)
      if x % 5 == 0 then c:box(CHEST[3], x, y + 2, 1, 4) end
    end
  end)
end

-- `pieces`: those of src/Furniture.lua.
function SouvenirShop.add(pieces)
  pieces.shopGround = { draw = SouvenirShop.ground, high = 4, flat = true }
  pieces.shopMat = { draw = SouvenirShop.mat, high = 2, flat = true }
  pieces.sweetsStand = { draw = stand(SWEETS), high = 2, solid = { "####", "####" } }
  pieces.keepsakesStand = { draw = stand(KEEPSAKES), high = 2, solid = { "####", "####" } }
  pieces.shopCounter = { draw = SouvenirShop.counter, high = 2, solid = { "c", "." }, flat = true }
  pieces.shopCushion = { draw = SouvenirShop.cushion, high = 1, flat = true }
  pieces.shopRadio = { draw = SouvenirShop.radio, high = 3, flat = true }
  pieces.hiddenStairs = { draw = SouvenirShop.stairs, high = 2, flat = true }
  return pieces
end

return SouvenirShop
