-- The drawings that stand for the places of the map: one for each city, and
-- those of a cave, a forest and a POKéMON CENTER on the way.
--
-- A shape is letters, one a pixel, as in src/PadIcons.lua: "s" is its shadow
-- on the ground, and a capital from A to G takes the colours of the place, so
-- that towns of the same shape have roofs of their own.  `x` and `y`: its
-- corner from the middle of the square.
local MapMarks = { SHAPES = {} }

MapMarks.SHAPES.village = {
  x = -8, y = -6,
  colors = {
    a = "2c2030", b = "fff4d8", c = "7c4c30", d = "dcc49c",
  },
  rows = {
    "..........aaa....",
    ".........aAABa...",
    "...aaa..aAAACCa..",
    "..aDDEa.aAAACCa..",
    ".aDDDFFaAAABBCCa.",
    "aDDDEEFAAABBBBCCa",
    ".abccddabbbbbdda.",
    ".abccddabbccbddas",
    ".abccddabbccbddas",
    "..aaaaaabbccbddas",
    "...sssssaaaaaaass",
    ".........sssssss.",
  },
}

MapMarks.SHAPES.city = {
  x = -10, y = -10,
  colors = {
    a = "2c2030", b = "f4f4fc", c = "6cb4ec", d = "c4cce0", e = "fcecc0", f = "d8bc88", g = "fff4d8",
    h = "7c4c30", i = "dcc49c",
  },
  rows = {
    "......aaaaa........",
    ".....aGGGGGa.......",
    ".....aGGGGGa.......",
    ".....abcccda.......",
    ".....abbbbda.......",
    ".....abbbbdaaaaaa..",
    "...aaabcccdaeeeefa.",
    "..aAABbbbbdaeeeefa.",
    ".aAAACCbbbdaecccfa.",
    ".aAAACCcccdaeeeefa.",
    "aAAABBCCbbdaeeeefa.",
    ".aghhiibbbdaecccfas",
    ".aghhiibbbdaeeeefas",
    ".aghhiiaaaaaeeeefas",
    "..aaaaasssssaaaaass",
    "...sssss.....sssss.",
  },
}

MapMarks.SHAPES.lighthouse = {
  x = -9, y = -13,
  colors = {
    a = "2c2030", b = "d84c3c", c = "fce878", d = "fcfcf4", e = "c8ccd8", f = "a83434", g = "7cd0cc",
    h = "40a0a4", i = "2c747c", j = "fff4d8", k = "7c4c30", l = "dcc49c",
  },
  rows = {
    "..........aaaa..",
    ".........abbbba.",
    ".........acccca.",
    ".........acccca.",
    ".........acccca.",
    ".........adddea.",
    ".........adddea.",
    ".........abbbfa.",
    ".........abbbfa.",
    "....aaa..adddea.",
    "...aggha.adddea.",
    "..agggiiaadddea.",
    ".aggghhiiabbbfa.",
    "aggghhhhiibbbfa.",
    ".ajjkkllaadddeas",
    ".ajjkkllaadddeas",
    ".ajjkkllaadddeas",
    "..aaaaaassaaaass",
    "...ssssss..ssss.",
  },
}

MapMarks.SHAPES.volcano = {
  x = -9, y = -9,
  colors = {
    a = "2c2030", b = "f88040", c = "a87858", d = "f8d060", e = "7c5440", f = "f47c60", g = "d84c3c",
    h = "a83434", i = "fff4d8", j = "dcc49c", k = "7c4c30",
  },
  rows = {
    "..........aaa........",
    ".........abbba.......",
    "........accdeea......",
    "........accceea......",
    "....aaaaccccceea.....",
    "...affgccccccceea....",
    "..afffhhccccccceea...",
    ".afffgghhcccccceea...",
    "afffgggghhcccccceea..",
    ".aiiiiijjcccccccceea.",
    ".aiikkijjcccccccceeas",
    ".aiikkijjaaaaaaaaaass",
    ".aiikkijjassssssssss.",
    "..aaaaaaass..........",
    "...sssssss...........",
  },
}

MapMarks.SHAPES.factory = {
  x = -9, y = -10,
  colors = {
    a = "2c2030", b = "e8e4dc", c = "b0a8a4", d = "d84c3c", e = "d0d0d8", f = "a0a0ac", g = "747484",
    h = "fff4d8", i = "dcc49c", j = "7c4c30",
  },
  rows = {
    "............aaaa..",
    "...........abbbca.",
    "...........abbbca.",
    "...........abddca.",
    "...........abbbca.",
    ".....aaa...abbbca.",
    "....aeefa..abddca.",
    "..aaeeeggaaabbbca.",
    ".aeeeffffggabbbca.",
    "aeeeffffffggbddca.",
    ".ahhhhhhhiiabbbca.",
    ".ahhhjjhhiiabbbcas",
    ".ahhhjjhhiiabbbcas",
    ".ahhhjjhhiiabbbcas",
    "..aaaaaaaaasaaaass",
    "...sssssssss.ssss.",
  },
}

MapMarks.SHAPES.indigo = {
  x = -11, y = -10,
  colors = {
    a = "2c2030", b = "fcfcf4", c = "c4ccc4", d = "f4f8ec", e = "d4dcc0", f = "a4b090", g = "e8cc58",
    h = "c87838", i = "58a4ec", j = "3c4c60", k = "3468b0", l = "98541c", m = "c8d8ec", n = "98acc8",
  },
  rows = {
    "...........a...........",
    "..........aba..........",
    ".aaaaaaa.abbca.aaaaaaa.",
    "adedededabbbccadededefa",
    "adedededbbgggccdededefa",
    "adededebbgggggccededefa",
    "afffffbbbbbbcccccfffffa",
    ".abhhhhhbiijkkchhhhlca.",
    ".abhiihhbiijkkchiihlca.",
    ".abhiihhbiijkkchiihlca.",
    ".abhhhhhbiijkkchhhhlca.",
    ".abllllhbiijkkclllllcas",
    "..aaaammmmmmmmmmmaaaass",
    "...sssannnnnnnnnasssss.",
    ".......aaaaaaaaass.....",
    "........sssssssss......",
  },
}

MapMarks.SHAPES.everGrande = {
  x = -11, y = -9,
  colors = {
    a = "2c2030", b = "fff4dc", c = "f0985c", d = "c86838", e = "84d0ec", f = "fcf4d4", g = "d4cc9c",
    h = "fcd848", i = "e04c3c", j = "984824", k = "545870", l = "e8e0c0",
  },
  rows = {
    ".a...................a..",
    "aba.................aba.",
    "abcaaaaaaaaaaaaaaaaacda.",
    "abccececececececececcda.",
    "abccdddddddddddddddccda.",
    "abccdffffffffffffgdccda.",
    "abccffffffhihffffggccda.",
    "abccdggggghhhgggggdccda.",
    "abccdjkeekeeekeekjdccda.",
    "abccdjkeekeeekeekjdccda.",
    ".abcdjkeekeeekeekjdcdass",
    "..aaalllllllllllllaaass.",
    "...ssaalllllllllaassss..",
    "......saaaaaaaaasss.....",
    "........sssssssss.......",
  },
}

MapMarks.SHAPES.sprout = {
  x = -5, y = -12,
  colors = {
    a = "2c2030", b = "fce070", c = "c8a8f0", d = "9c74d0", e = "6c4ca4", f = "fff4d8", g = "dcc49c",
    h = "7c4c30",
  },
  rows = {
    ".....a.....",
    "....aba....",
    "....aba....",
    "..aacdeaa..",
    ".acccddeea.",
    "accddddddea",
    ".aaffffgaa.",
    ".accddddea.",
    "accddddddea",
    ".aaffffgaa.",
    ".accddddea.",
    "accddddddea",
    ".aaffffgaa.",
    "..afhffgass",
    "..afhhhfas.",
    "..afhhhfas.",
    "...aaaaass.",
    "....sssss..",
  },
}

MapMarks.SHAPES.maples = {
  x = -11, y = -13,
  colors = {
    a = "2c2030", b = "fce070", c = "fcc05c", d = "e8743c", e = "a8442c", f = "fff4d8", g = "dcc090",
    h = "fcd070", i = "f8a040", j = "7c4030", k = "d8642c", l = "7c5030",
  },
  rows = {
    "...........a...........",
    "..........aba..........",
    "..........aba..........",
    "........aacdeaa........",
    ".......accdddeea.......",
    "........aaffgaa........",
    ".......aacdddeaa.......",
    "......accdddddeea......",
    ".......aafffgaaa.......",
    "......aacdddddeaa......",
    "...aaaccdddddddeeaa....",
    "..ahiaaaffjffgaaahia...",
    ".ahiikacddddddeahiika..",
    "ahiiikkcdddddddehiiika.",
    "ahiikkkaffjjffgahiikkas",
    ".aikkkaaffjjffgaaikkass",
    "..alaasaffjjffgasalass.",
    "...asss.aaaaaaass.ass..",
    "....s....sssssss...s...",
  },
}

MapMarks.SHAPES.stoneTower = {
  x = -5, y = -11,
  colors = {
    a = "2c2030", b = "ece0fc", c = "c8b4e0", d = "8c74b0", e = "4c3468",
  },
  rows = {
    "...aaaaa....",
    "..abbbbba...",
    "..acccdda...",
    "..acecdda...",
    "..acccdda...",
    ".abbbbbbba..",
    ".acccccdda..",
    ".acececdda..",
    ".acccccdda..",
    ".acccccdda..",
    "abbbbbbbbba.",
    "acccccccdda.",
    "aceceeecddas",
    "accceeccddas",
    "accceeccddas",
    ".aaaaaaaaass",
    "..sssssssss.",
  },
}

MapMarks.SHAPES.treeHuts = {
  x = -10, y = -12,
  colors = {
    a = "2c2c28", b = "a0dc70", c = "64b454", d = "3c8848", e = "2c6440", f = "e07034", g = "a84828",
    h = "f8a05c", i = "fff0cc", j = "dcbc8c", k = "5c3420", l = "e8c888", m = "74482c", n = "a87044",
  },
  rows = {
    "...aaa.........aaa...",
    "..abbca.......abcda..",
    ".abcccda.....abcccda.",
    "abccccdda...abccccdda",
    "abcccddea...abcccddea",
    ".acdfgea....addfgdea.",
    "..ahfffga...ahfffga..",
    ".ahfffffga.ahfffffga.",
    "..aiiiija...aiiiija..",
    "..aikkijaaaaaikkija..",
    "..aikkijlllllikkija..",
    ".ammmmmmmaaammmmmmma.",
    "..aannmalalalannmaa..",
    "...annmaasasaannmass.",
    "...annmass.s.annmas..",
    "..annnmma...annnmma..",
    "...aaaaass...aaaaass.",
    "....sssss.....sssss..",
  },
}

MapMarks.SHAPES.crater = {
  x = -12, y = -12,
  colors = {
    a = "34405c", b = "7c98d8", c = "4c64a8", d = "fcfcf8", e = "c8d0e4", f = "4870b0", g = "ece8d8",
    h = "58a8e8", i = "e8bc60", j = "b48838", k = "c0bca4", l = "b4e4fc", m = "74c060", n = "489048", o = "3478c8",
    p = "8c8c78",
  },
  rows = {
    "........aa....aa.........",
    ".......abca..abca........",
    "...aa.abbccaabbcca.aa....",
    "..abcaadddeaadddeaabca...",
    ".abbccadfdeaadfdeabbcca..",
    ".adddeggggggggggggdddea..",
    ".adfdehhhhiiijhhhhdfdea..",
    ".aggghhhhhiiijhhhhhggka..",
    "agggghllhhdfdehhllhggkka.",
    "agggghhhhmmmmnnhhhhggkka.",
    "aggkggohhhllhhhhhoggkkpa.",
    "aggkggggoooooooogggkkkpa.",
    "aggkgggggggggggggkgkkppa.",
    ".agkkggkggggkggggkkkppass",
    "..akkkgkkggkkggkkkkppass.",
    "...aakkkkkkkkkkkkppaass..",
    "....saaaaaaaaaaaaaasss...",
    "......ssssssssssssss.....",
  },
}

MapMarks.SHAPES.snowPeak = {
  x = -11, y = -10,
  colors = {
    a = "2c2030", b = "fcfcfc", c = "b8cce8", d = "a89c98", e = "c4b8b0", f = "746c7c", g = "5c5468", h = "2c2028",
  },
  rows = {
    "...........aa...........",
    "..........abba..........",
    ".........abbbca.........",
    "........abbbbcca........",
    "........abbbbcca..aa....",
    "..aa...abbdbcfccaabca...",
    ".abba.abbddbcffcabbcca..",
    ".abbcaabdddddfffabdfcca.",
    "abdbccaddddddffffaddffa.",
    "addbfcaddeddffgffaddffa.",
    "adddffadeddddffffadgffa.",
    "adedffaddddddfgfffaddffa",
    "adddfaddddhhhhffffaddfga",
    "addffaddehhhhhhffgfadffa",
    "adddfadddhhhhhhffffaddfa",
    "aaaaaaaaaaaaaaaaaaaaaaaa",
    ".sssssssssssssssssssssss",
  },
}

MapMarks.SHAPES.center = {
  x = -6, y = -4,
  colors = {
    a = "2c2030", b = "e85444", c = "a83434", d = "fca08c", e = "fcfcf4", f = "c8ccd8", g = "6cb4ec",
    h = "3c6cb0",
  },
  rows = {
    "...aaaaaaa....",
    "..abbbbbbca...",
    ".abddbbbbbca..",
    "abbbbeeebbcca.",
    "accccebecccca.",
    ".aeeeeeeeefass",
    ".aeggehhegfas.",
    ".aeeeehheefas.",
    "..aaaaaaaaass.",
    "...sssssssss..",
  },
}

MapMarks.SHAPES.cave = {
  x = -5, y = -6,
  colors = {
    a = "5c4430", b = "e4cca4", c = "b89870", d = "2c2028",
  },
  rows = {
    "....aaa.....",
    "...abbca....",
    "..abcccca...",
    ".abcccccca..",
    "abcccdcccca.",
    "acccdddccca.",
    "accdddddccas",
    "accdddddccas",
    "accdddddccas",
    ".aaaaaaaaass",
    "..sssssssss.",
  },
}

MapMarks.SHAPES.forest = {
  x = -6, y = -5,
  colors = {
    a = "24503c", b = "88d078", c = "4ca058", d = "7c5030",
  },
  rows = {
    "...a.....a...",
    "..aba...aba..",
    ".abccaaabcca.",
    ".abccababcca.",
    "abcccbcccccca",
    "abcccbcccccca",
    ".aadbccccdaa.",
    "..adbccccdass",
    "...aaadaaass.",
    "....sadasss..",
    "......ass....",
    ".......s.....",
  },
}

-- Light, middle and dark.
local ROOFS = {
  red = { "f47c60", "d84c3c", "a83434" }, blue = { "80b0f0", "4c80d0", "345ca4" },
  green = { "84cc80", "4ca058", "347844" }, purple = { "b89ce0", "8c68c0", "64489c" },
  brown = { "c89464", "a06c40", "74482c" }, teal = { "7cd0cc", "40a0a4", "2c747c" },
  gold = { "fce48c", "e8b840", "b88428" }, gray = { "d0d0d8", "a0a0ac", "747484" },
}

local function mark(shape, colors)
  return setmetatable({ colors = colors }, { __index = MapMarks.SHAPES[shape] })
end

local function painted(shape, own)
  local colors = {}
  for letter, hex in pairs(MapMarks.SHAPES[shape].colors) do colors[letter] = hex end
  for letter, hex in pairs(own) do colors[letter] = hex end
  return mark(shape, colors)
end

-- A small house behind a larger one.
local function village(roof, behind)
  local front, back = ROOFS[roof], ROOFS[behind or roof]
  return painted("village", { A = front[1], B = front[2], C = front[3], D = back[1], E = back[2], F = back[3] })
end

local function city(roof)
  local colors = ROOFS[roof]
  return painted("city", { A = colors[1], B = colors[2], C = colors[3], G = colors[2] })
end

local function own(shape) return mark(shape, MapMarks.SHAPES[shape].colors) end

MapMarks.CAVE, MapMarks.FOREST, MapMarks.CENTER = own("cave"), own("forest"), own("center")

-- By the number each game gives to its places.
MapMarks.CITIES = {
  kanto = {
    [88] = village("red"), [89] = village("green"), [90] = village("gray"), [91] = village("blue"),
    [92] = own("stoneTower"), [93] = own("lighthouse"), [94] = city("green"), [95] = village("purple"),
    [96] = own("volcano"), [97] = own("indigo"), [98] = city("gold"),
    -- The Sevii Islands.
    [143] = village("teal", "red"), [144] = village("red", "gray"), [145] = village("green"),
    [146] = village("blue", "gray"), [147] = village("brown"), [148] = village("green", "brown"),
    [149] = village("purple", "gray"),
  },
  hoenn = {
    [0] = village("red"), village("green"), village("blue"), own("volcano"), village("gray", "brown"),
    village("green", "brown"), village("teal"), village("red", "gray"), own("lighthouse"), city("gold"),
    own("factory"), own("treeHuts"), city("teal"), village("blue", "gray"), own("crater"), own("everGrande"),
    [58] = city("purple"),
  },
  -- Johto's are told by their names (src/JohtoPlaces.lua).
  johto = {
    ["NEW BARK TOWN"] = village("teal"), ["CHERRYGROVE CITY"] = village("red"), ["VIOLET CITY"] = own("sprout"),
    ["AZALEA TOWN"] = village("brown"), ["GOLDENROD CITY"] = city("gold"), ["ECRUTEAK CITY"] = own("maples"),
    ["OLIVINE CITY"] = own("lighthouse"), ["CIANWOOD CITY"] = village("blue"),
    ["MAHOGANY TOWN"] = village("green", "brown"), ["BLACKTHORN CITY"] = village("purple", "gray"),
    ["INDIGO PLATEAU"] = own("indigo"), ["MT. SILVER"] = own("snowPeak"),
  },
}

local LINE = 52 -- a colour darker than this is of the outline, and stays

-- The same drawing in grey, for a city nobody has been to.
function MapMarks.dull(one)
  local colors = {}
  for letter, hex in pairs(one.colors) do
    local r, g, b = tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
    local light = r * 0.3 + g * 0.5 + b * 0.2
    local grey = light * 0.72 + 42
    colors[letter] = light < LINE and hex or ("%02x%02x%02x"):format(grey, grey, math.min(255, grey * 1.06))
  end
  return setmetatable({ colors = colors }, { __index = one })
end

return MapMarks
