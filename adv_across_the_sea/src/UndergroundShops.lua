-- The stalls of the way under Goldenrod City, each with its counter seen from
-- above: the bargains, the salon of the HAIRCUT BROTHERS with its poles, and
-- the bitter herbs.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local T = require(folder .. "StudioTones")

-- `FRAMES`: pictures of a pole that turns.
local UndergroundShops = { FRAMES = 8 }

local CELL = 16
local INK, WHITE, STEEL, MAPLE, WALNUT, GOLD = T.INK, T.WHITE, T.STEEL, T.MAPLE, T.WALNUT, T.GOLD
local RED = { { 255, 165, 148 }, { 226, 82, 82 }, { 165, 49, 66 } }
local LINEN = { WHITE, { 244, 236, 238 }, { 214, 200, 212 }, { 173, 156, 178 } }
local NAVY = { { 118, 140, 206 }, { 78, 96, 164 }, { 54, 64, 120 } }
local HERBS = { { 186, 218, 126 }, { 120, 176, 92 }, { 72, 122, 78 } }

-- What lies on the counters, a letter for each pixel.
local COLORS = { o = INK, w = WHITE, s = STEEL[2], S = STEEL[3], d = STEEL[4], r = RED[2], R = RED[3], e = RED[1],
  p = T.ROSE[2], P = T.ROSE[1], q = T.ROSE[3], t = T.TEAL[2], T = T.TEAL[1], u = T.TEAL[3], y = GOLD[2],
  Y = GOLD[1], g = GOLD[3], b = T.GLASS[3], B = T.GLASS[1], n = WALNUT[2], N = WALNUT[4], m = MAPLE[1],
  M = MAPLE[3], l = HERBS[1], h = HERBS[2], H = HERBS[3], v = { 176, 132, 206 }, V = { 122, 82, 156 } }

local GOODS = {
  pearl = { "...ooo...", "..owPPo..", ".owPPPso.", ".oPPPsSo.", ".oPPsSSo.", "oroSSSoRo", "orrooorRo", ".oRRRRRo." },
  watch = { "..oddo..", "..odSo..", ".oyyyyo.", "oywwwwgo", "oywowwgo", "oywoogo.",
    ".oggggo.", "..odSo..", "..oddo.." },
  radio = { "........o.", ".......o..", "oooooooooo", "ossssssSSo", "osoowwwoSo", "osoowrwoSo", "osssssssSo",
    "oSSdSdSdSo", "oooooooooo" },
  statue = { "..oo.oo..", ".oYyoyyo.", ".oYyyygo.", "oYYoyoygo", "oYyyyyygo", ".oyyyygo.", "..oyygo..", ".onnnnNo.",
    ".oooooo.." },
  scissors = { "so.....os", ".so...os.", "..so.os..", "...sos...", "....o....", "..oo.oo..", ".op.o.po.", ".oppoppo.",
    "..oo.oo.." },
  sprays = { ".oo...oo..", "odwo.odwo.", ".oo...oo..", "oTto.oPpo.", "oTto.oPpo.", "owwo.owwo.", "otuo.opqo.",
    "oooo.oooo." },
  towels = { ".oooooooo.", "owwwwwwPpo", "oPPPPPPPpo", "owwwwwwTto", "oTTTTTTTto", "owwwwwwPpo", "opppppppqo",
    ".oooooooo." },
  mirror = { "..oooo..", ".oPPPpo.", "oPbBwbqo", "oPBwbbqo", "opwbbBqo", ".opqqqo.", "..oooo..", "...oo...",
    "...oo..." },
  jars = { ".oooo..oooo.", ".onno..onno.", "oBwBbooBwBbo", "olhhHoovvVVo",
    "ohlhHoovVvVo", "ohhHHooVvVVo", ".oooo..oooo." },
  mortar = { ".......oo.", "......ono.", ".ooooono..", "osllhnoSo.", "oshhHhSdo.", ".osSSSdo..",
    "..osSdo...", "..osSSdo..", "..ooooo..." },
  bundle = { "..l.hl.l..", ".lhlhhlhl.", ".HhlHhlhH.", "..HhhHhH..", "...oyyo...", "...oggo...", "...hHhH...",
    "..h.H..H.." },
  scales = { "....oo....", ".oooyyooo.", ".o..oo..o.", "ooo.oo.ooo", "oyyooooyyo", ".oo.oo.oo.", "...ogyo...",
    "..oggyyo..", "..oooooo.." },
}

-- A counter three cells long: its top, and its front at the end one sees.
-- `goods`: { name, y } each.
local function counter(tones, cloth, goods)
  return function()
    return Picture.draw(CELL, CELL * 3, function(c)
      c:box(INK, 0, 0, 16, 48)
      c:box(tones[2], 1, 1, 14, 38)
      c:box(tones[1], 1, 1, 14, 1)
      c:box(tones[1], 1, 1, 1, 38)
      c:box(tones[3], 14, 2, 1, 37)
      if cloth then
        c:box(cloth[2], 3, 2, 10, 36)
        c:box(cloth[1], 3, 2, 1, 36)
        c:box(cloth[3], 12, 2, 1, 36)
      end
      c:box(INK, 1, 39, 14, 1)
      c:box(tones[3], 1, 40, 14, 6)
      c:box(tones[2], 2, 41, 5, 4)
      c:box(tones[2], 9, 41, 5, 4)
      c:box(tones[4], 1, 46, 14, 1)
      for _, row in ipairs(goods) do
        local rows = GOODS[row[1]]
        T.stamp(c, rows, COLORS, math.floor((CELL - #rows[1]) / 2 + 0.5), row[2])
      end
    end)
  end
end

-- A stool, round, seen a little from above.
local function stool(tones)
  return function()
    return Picture.draw(CELL, CELL, function(c)
      T.shadow(c, 3, 5, 10, 8)
      c:box(INK, 6, 10, 5, 4)
      c:box(STEEL[3], 7, 10, 3, 3)
      c:box(STEEL[1], 7, 10, 1, 3)
      T.disc(c, { tones[3] }, 8, 8, 6, 4, INK)
      T.disc(c, { tones[1], tones[2], tones[2], tones[2] }, 8, 6, 6, 4, INK)
      c:box(WHITE, 5, 4, 3, 1)
    end)
  end
end

local STRIPES = { RED[2], RED[3], WHITE, LINEN[2], T.BLUE[4], T.BLUE[5], WHITE, LINEN[2] }

-- The pole of the salon, which turns: `frame` is from 0.
local function pole(frame)
  local turn = (frame or 0) * 16 / UndergroundShops.FRAMES
  return Picture.draw(CELL, CELL * 2, function(c)
    T.round(c, STEEL, 3, 26, 11, 5)
    c:box(INK, 6, 23, 5, 4)
    c:box(STEEL[2], 7, 23, 3, 3)
    T.round(c, { GOLD[1], GOLD[2], GOLD[3] }, 3, 0, 11, 6)
    c:box(INK, 4, 6, 9, 15)
    for y = 6, 20 do
      for x = 5, 11 do
        local tone = STRIPES[math.floor((x + y - turn) % 16 / 2) + 1]
        c:dot(x == 6 and WHITE or x == 11 and T.shade(tone, 0.8) or tone, x, y)
      end
    end
    T.round(c, { GOLD[1], GOLD[2], GOLD[3] }, 3, 20, 11, 5)
  end)
end

-- The many drawers of who sells herbs, with a scroll of what they cure.
local function herbCabinet()
  return Picture.draw(CELL, CELL * 2, function(c)
    c:box(INK, 0, 0, 16, 31)
    c:box(WALNUT[1], 1, 1, 14, 5)
    T.stamp(c, { "lh.hl.lh.", "hHlHhlHhl", "onnoonnoo" }, COLORS, 3, 0)
    c:box(WALNUT[4], 1, 6, 14, 24)
    for row = 0, 3 do
      for column = 0, 2 do
        local x, y = 1 + column * 5, 7 + row * 6
        c:box(WALNUT[2], x, y, 4, 5)
        c:box(WALNUT[1], x, y, 4, 1)
        c:box(GOLD[2], x + 1, y + 2, 2, 1)
      end
    end
  end)
end

-- What the one with bargains has not sold yet: boxes, a lamp, a guitar.
local function junk()
  return Picture.draw(CELL, CELL * 2, function(c)
    T.shadow(c, 0, 14, 15, 16)
    T.box(c, { MAPLE[1], MAPLE[2], MAPLE[3] }, 0, 13, 15, 17)
    c:box(MAPLE[4], 1, 19, 13, 1)
    c:box({ 240, 226, 178 }, 6, 14, 3, 15)
    T.box(c, { NAVY[1], NAVY[2], NAVY[3] }, 2, 4, 11, 10)
    c:box(GOLD[1], 6, 5, 2, 8)
    T.stamp(c, { ".oo..", "oYyo.", "oYyo.", ".oo.." }, COLORS, 5, 1)
    T.stamp(c, { "rR", "er" }, COLORS, 10, 21)
  end)
end

-- Pots of what the old woman grows.
local function sprouts()
  return Picture.draw(CELL, CELL, function(c)
    T.stamp(c, { "...l.....l.h.", "..lhl.o.lhlh.", ".lhHhlololHhl", ".hHlHhohHhlHh", "..HhHo..HhHh.",
      ".onnnNo.onnNo", ".onnnNo.onnNo", "..onNo...oNo.", "..oooo...ooo." }, COLORS, 1, 5)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function UndergroundShops.add(pieces)
  local solid = { "c", "c", "c" }
  pieces.bargainCounter = { high = 3, solid = solid, flat = true, draw = counter(MAPLE, NAVY,
    { { "statue", 2 }, { "watch", 11 }, { "pearl", 20 }, { "radio", 29 } }) }
  pieces.salonCounter = { high = 3, solid = solid, flat = true, draw = counter(LINEN, nil,
    { { "sprays", 2 }, { "scissors", 11 }, { "towels", 21 }, { "mirror", 30 } }) }
  pieces.herbCounter = { high = 3, solid = solid, flat = true, draw = counter(WALNUT, HERBS,
    { { "bundle", 2 }, { "mortar", 11 }, { "jars", 21 }, { "scales", 29 } }) }
  pieces.blueStool = { draw = stool(NAVY), high = 1, flat = true }
  pieces.roseStool = { draw = stool(T.ROSE), high = 1, flat = true }
  pieces.greenStool = { draw = stool(HERBS), high = 1, flat = true }
  pieces.salonPole = { draw = pole, high = 2, solid = { ".", "#" }, frames = UndergroundShops.FRAMES }
  pieces.herbCabinet = { draw = herbCabinet, high = 2, solid = { "#", "#" }, flat = true }
  pieces.junk = { draw = junk, high = 2, solid = { "#", "#" }, flat = true }
  pieces.sprouts = { draw = sprouts, high = 1, solid = { "#" }, flat = true }
  return pieces
end

return UndergroundShops
