-- The plants of the RADIO TOWER and the stations, a letter for each pixel:
-- leaf by leaf, each with its own outline and its light, as the plants of the
-- host's Centers are.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local T = require(folder .. "StudioTones")

local PottedPlants = {}

local CELL = 16
-- o the outline; L m d k the leaves from the light to the shade; t s a stem;
-- W w g q the pot; b B its earth; p P r a rose, y Y a yellow one, i I a white one.
local TONES = { o = { 58, 62, 82 }, L = { 201, 241, 152 }, m = { 140, 208, 90 }, d = { 82, 164, 74 },
  k = { 50, 116, 78 }, t = { 190, 132, 82 }, s = { 128, 82, 66 }, b = { 122, 82, 64 }, B = { 88, 60, 62 },
  p = { 255, 196, 208 }, P = { 238, 118, 146 }, r = { 180, 70, 108 }, y = { 255, 240, 160 }, Y = { 246, 196, 74 },
  i = { 255, 255, 255 }, I = { 206, 212, 232 } }
local POTS = {
  white = { W = { 255, 255, 255 }, w = { 226, 228, 238 }, g = { 178, 182, 204 }, q = { 128, 132, 162 } },
  clay = { W = { 255, 206, 162 }, w = { 232, 144, 98 }, g = { 192, 98, 74 }, q = { 142, 66, 66 } },
  blue = { W = { 214, 232, 255 }, w = { 134, 170, 232 }, g = { 92, 122, 196 }, q = { 66, 84, 148 } },
}

local POT = {
  "...ooooooooo...",
  "..oWobBBBboWo..",
  "..oWWobbboWwo..",
  "..owWWWWWWwgo..",
  "..owWwwwwwggo..",
  "...oWwwwwggo...",
  "...owwwwggqo...",
  "....ogggqqo....",
  ".....ooooo.....",
}

local LEAVES = {
  -- Long leaves that open to all sides.
  fern = {
    ".......o.......",
    "......oLo......",
    "..ooo.oLmo.ooo.",
    ".oLLLooLmooLLmo",
    ".odmLLoLdoLLmdo",
    "..oodmLmdmLdoo.",
    ".ooooodmdmooooo",
    "oLLLLmodmoLLLmo",
    "omLLLLmodmLLmdo",
    "odmmoomLmmoommo",
    ".odo.oLLmdo.odo",
    "..o.oLLomLmo.o.",
    "...oLLmodoLmo..",
    "...omdoodkomo..",
    "...oddo.odoo...",
    "....oo.odo.....",
  },
  -- A round top, bunch over bunch.
  tree = {
    ".....oooo......",
    "...ooLLLmoo....",
    "..oLLLmmLLmoo..",
    ".oLLmLLmdLLLmo.",
    ".omLLmdmLLmLmdo",
    "oLLmmdLLmmdmmdo",
    "oLmLLmLmdLLmddo",
    "omLLmmmdLLmmdo.",
    "oLLmdmLLmmdmmdo",
    "omdmLLmmdLmmddo",
    ".odLLmmdmmdmdko",
    ".odmmdkmmddmkko",
    "..oddmmddkmdko.",
    "...okkddkkkoo..",
    "....oookoto....",
    "......oto......",
    "......oto......",
    "......oso......",
  },
  -- Leaves like swords, with a pale edge.
  blades = {
    ".......oo......",
    "...o..oLmo.....",
    "..oLo.oLmo.oo..",
    "..oLmooLdooLmo.",
    "..oLmooLdooLdo.",
    "..omLooLmooLdo.",
    "oooLmooLmooLmoo",
    "oLooLmoLdoLmooL",
    "oLmoLdoLdoLmoLo",
    "oLmoLdoLmoLdoLo",
    "omLooLmLmoLdomo",
    ".oLmoLmLdLmoLdo",
    ".oLdomoLdLdoLo.",
    ".omLoLoLmLooLo.",
    "..omdLmLmdodo..",
    "...omdmLdmdo...",
  },
}

local function potted(leaves, pot)
  return Picture.draw(CELL, CELL * 2, function(c)
    local colors = {}
    for letter, tone in pairs(TONES) do colors[letter] = tone end
    for letter, tone in pairs(POTS[pot]) do colors[letter] = tone end
    T.shadow(c, 3, 22, 11, 8)
    T.stamp(c, POT, colors, 0, 22)
    T.stamp(c, leaves, colors, 0, 23 - #leaves)
  end)
end

-- What grows in a flower box: a piece of 16 pixels, again and again.
local HEDGE = {
  ["rose white"] = {
    "...oo......oo...",
    "..oPpo....oiio..",
    ".oPpPPo..oiYiIo.",
    ".oPPPro..oiiIIo.",
    "..orroo..ooIIo..",
    "oooddoLoooodoooo",
    "LmookoLmLmokoLmL",
    "mLLmkLmdLLmkmLLd",
    "dmmdmmdkdmmdmmdk",
  },
  ["yellow white"] = {
    "...oo......oo...",
    "..oyyo....oiio..",
    ".oyrYYo..oiYiIo.",
    ".oyYYYo..oiiIIo.",
    "..oYYoo..ooIIo..",
    "oooddoLoooodoooo",
    "LmookoLmLmokoLmL",
    "mLLmkLmdLLmkmLLd",
    "dmmdmmdkdmmdmmdk",
  },
}

local function box(kind)
  local CREAM, W = T.CREAM, CELL * 3
  return Picture.draw(W, CELL * 2, function(c)
    T.shadow(c, 0, 20, 48, 10)
    for x = 0, 2 do T.stamp(c, HEDGE[kind], TONES, x * CELL, 12) end
    c:box(T.INK, 0, 15, 1, 6) c:box(T.INK, W - 1, 15, 1, 6)
    c:box(T.INK, 0, 20, W, 11)
    c:box(T.WHITE, 1, 21, W - 2, 2) c:box(CREAM[3], 1, 23, W - 2, 1)
    c:box(CREAM[1], 1, 24, W - 2, 3) c:box(CREAM[2], 1, 27, W - 2, 2) c:box(CREAM[3], 1, 29, W - 2, 1)
    for x = 0, 32, CELL do
      c:box(CREAM[3], x + 3, 25, 10, 3) c:box(T.GOLD[2], x + 4, 26, 9, 2) c:box(T.GOLD[1], x + 4, 26, 9, 1)
      if x > 0 then c:box(CREAM[4], x, 24, 1, 6) end
    end
  end)
end

local POT_OF = { palm = { "fern", "white" }, tree = { "tree", "clay" }, blades = { "blades", "blue" } }

-- `pieces`: those of src/Furniture.lua.  A `Pot` stands in the room, a `Wall`
-- against it.
function PottedPlants.add(pieces)
  for name, of in pairs(POT_OF) do
    local function draw() return potted(LEAVES[of[1]], of[2]) end
    pieces[name .. "Pot"] = { draw = draw, high = 2, solid = { ".", "#" } }
    pieces[name .. "Wall"] = { draw = draw, high = 2, solid = { ".", "#" }, flat = true }
  end
  for name, kind in pairs({ flowerBox = "rose white", goldBox = "yellow white" }) do
    pieces[name] = { draw = function() return box(kind) end, high = 2, solid = { "...", "###" }, flat = true }
  end
  return pieces
end

return PottedPlants
