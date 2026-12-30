-- POKéMON and things of Johto on the map, drawn a pixel at a time and as bright
-- as FireRed's: nothing here is taken from any game.  Each letter is a colour
-- of COLORS and a dot is nothing.
--
--   views  three pictures: from the front, from behind and from the left.  The
--          steps are made of them (src/Strides.lua); from behind it can be
--          `false`, for who is seen from the front instead
--   still  or only one picture, for what is always seen the same way
--   dull   it lies in the ice or the water, which doesn't mirror it
--   turns  it never stops moving: how many pictures it has, all of them drawn
--          by its `draw(pixels)`
--   flat   it lies on the ground around its cell, under whoever passes by
--   wide   the sheet is two cells wide, with the drawing in the middle
--   dressed  walks as the player does when it is them (src/CharacterWalk.lua)
--   lent   who is seen as in a game of the player's own, Kanto's when `from` says
--          so and Emerald if not; `strides`, they walk here and only stand there
--   dyes   the clothes of who is `lent`, in other colours: { from, to } each
--   colors the letters of this drawing alone, instead of COLORS
--
-- The people are in src/JohtoPeople.lua, RAIKOU, ENTEI and SUICUNE in
-- src/JohtoBeasts.lua, KOGA, BRUNO and LANCE in
-- src/LeagueCast.lua, and Ethan and Lyra in src/JohtoHeroes.lua.
local folder = (...):gsub("[^.]+$", "")
local Joinery = require(folder .. "Joinery")
local WhirlpoolArt = require(folder .. "WhirlpoolArt")

local JohtoCast = {}

JohtoCast.COLORS = {
  ["#"] = { 0, 0, 0 }, a = { 74, 41, 25 }, H = { 140, 90, 49 }, h = { 197, 148, 82 }, F = { 255, 214, 181 },
  d = { 222, 148, 115 }, u = { 123, 66, 66 }, W = { 255, 255, 255 }, w = { 197, 197, 214 },
  g = { 140, 140, 148 }, G = { 66, 189, 181 }, t = { 41, 132, 132 }, B = { 132, 148, 66 },
  ["1"] = { 107, 16, 33 }, ["2"] = { 181, 33, 49 }, ["3"] = { 230, 74, 58 }, ["4"] = { 255, 140, 107 },
  N = { 66, 66, 140 }, n = { 90, 99, 173 }, e = { 33, 41, 66 }, P = { 99, 58, 132 }, p = { 49, 33, 99 },
  k = { 58, 66, 74 }, Y = { 255, 189, 41 }, y = { 206, 132, 33 }, C = { 255, 214, 107 }, r = { 148, 41, 41 },
  O = { 255, 115, 74 }, V = { 206, 148, 214 }, v = { 148, 90, 165 }, M = { 66, 148, 74 }, L = { 115, 197, 82 },
  l = { 181, 239, 123 }, x = { 107, 66, 41 }, T = { 74, 173, 198 }, i = { 255, 140, 189 }, I = { 231, 82, 140 },
  q = { 49, 123, 156 }, Q = { 24, 57, 90 }, c = { 140, 214, 222 }, S = { 206, 173, 99 }, U = { 132, 123, 66 },
  s = { 66, 66, 33 },
}

JohtoCast.rattata = {
  still = {
    "................", "..........##....", "..##.....#Vv##..", ".#v.#...#VFdVV#.",
    ".#V....##vVVVVV#", ".#V#.##VVVVV#WV#", "..#v#VVVVVVV#rVv", "...#vVVVVVVVVVV#",
    "...#vvVVVVvVFFW#", "...#vVVVVVvvFFW.", "...#vVVvvFFFFF#.", "..#CC#vv##CC##..",
    "..####..####....",
  },
}

-- Of the charcoal makers of Azalea, with its leek.
JohtoCast.farfetchd = {
  views = {
    {
      "......#..#......", "....#x##x##.....", "....#HxxH#......", "...#HhHHhH#.....", "..#H##hh##H#....",
      "..#hF#hh#Fh#....", "..#F#WYYW#F#..l.", "..#hFFYYFFh#.lL.", "...#hFyyFh#..LM.", "..##HhFFhH##Ll..",
      ".#HH#FFFF#HHW#..", ".#Hx#FFFF#xHh#..", "..##FFFFFF####..", "....##FF##......", ".....y..y.......",
      "....yy..yy......",
    },
    {
      "......#..#......", "....#x##x##.....", "....#HxxH#......", "...#HHHHHH#.....", "..#HHHHHHHH#....",
      "..#hHHHHHHh#....", ".l#hHHHHHHh#....", ".Ll#HHHHHH#.....", ".ML.#HHHH#......", "..lL#HHHH###....",
      "..#WHHxxHHHH#...", "..#hHHHHHHxH#...", "..##xHxxHx##....", "....##xx##......", ".....y..y.......",
      "....yy..yy......",
    },
    {
      "......##.#......", ".....#x##x#.....", "....##HHHx......", "...#hhHHHH#.....", "..#h#hHHHH#.....",
      "YYy#FFhHHH#.....", ".yy#FFhHH#......", "..##hFHHH###....", ".L.#hHHHHHHHH##..", ".MLxHHhhHHHHxx#.",
      "..M#WhhHHHxxx#..", "..LM#FFhhHH##...", "...M##FFFF##....", "......y..y......", ".....yy.yy......",
    },
  },
}

-- The tree of Route 36 that is not one.
JohtoCast.sudowoodo = { lent = "OBJ_EVENT_GFX_SUDOWOODO" }

-- Who teaches moves: the BLACK BELT in violet, with a golden belt, as the tutors
-- of Advance Movesets are dressed (gpicart/adv-moves, src/Tutors.lua).  Here he
-- is a drawing of this mod, so he looks the same without that one.
JohtoCast.moveTutor = {
  lent = "OBJ_EVENT_GFX_BLACK_BELT",
  dyes = {
    { { 255, 255, 255 }, { 206, 156, 255 } }, { { 206, 206, 222 }, { 156, 90, 222 } },
    { { 156, 156, 189 }, { 115, 57, 173 } }, { { 74, 74, 123 }, { 66, 24, 107 } },
    { { 16, 58, 0 }, { 123, 82, 0 } }, { { 66, 123, 0 }, { 222, 173, 33 } }, { { 115, 189, 0 }, { 255, 231, 99 } },
  },
}

JohtoCast.miltank = {
  wide = true,
  colors = { ["#"] = { 0, 0, 0 }, W = { 247, 247, 255 }, w = { 198, 189, 206 }, B = { 82, 123, 165 },
    b = { 57, 82, 115 }, k = { 41, 41, 57 }, P = { 255, 206, 222 }, p = { 239, 156, 189 }, m = { 206, 115, 148 },
    r = { 148, 66, 99 }, Y = { 231, 222, 123 }, y = { 173, 156, 82 }, v = { 82, 82, 107 } },
  still = {
    "......##....##......", ".....#WW####WW#.....", "...###Ww#BB#wW###...", "..#BBb##bBBb##bBB#..",
    ".#BBBbbkBBBBkbbBBB#.", ".#BbbbkbBBBBbkbbbB#.", "..###b#bbWWbb#b###..", "....kmPpbwwbpPmk....",
    "....kpPPppppPPpk....", "...#vpP#pppp#Ppv#...", "..#pmrP#pppp#Prmp#..", ".#pPmrppprrppprmPp#.",
    "#vpmmrrmmrrmmrrmmpv#", "#vv#mPmkyyyykmPm#vv#", ".###pPmyYYYYymPp###.", "...#prmyYYYYymrp#...",
    "...#mrmyyYYyymrm#...", "....#vr#yyyy#rv#....", "....#vv######vv#....", ".....##......##.....",
  },
}

-- AMPHY, the light of Olivine City, as tall as JASMINE.
JohtoCast.ampharos = {
  wide = true,
  colors = { ["#"] = { 41, 33, 33 }, k = { 57, 57, 82 }, Y = { 255, 239, 107 }, y = { 247, 206, 66 },
    o = { 206, 148, 41 }, W = { 255, 255, 247 }, w = { 222, 214, 214 }, R = { 239, 66, 58 },
    r = { 181, 24, 41 }, p = { 255, 140, 123 }, E = { 16, 16, 24 } },
  still = {
    "..###............###..", "..#kky#..####..#ykk#..", "...#YYk#oYYYYo#kYY#...", "...#ykkyYYrrYYykky#...",
    "....#kyYYrpRrYYyk#....", ".....#oYYrRRrYYo#.....", "......#YYYrrYYY#......", "......#YEYYYYEY#......",
    "......#yEYYYYEy#......", ".......#yYYYYy#.......", "........#yYYy#........", ".........#oo#.........",
    ".........#kk#.........", ".........kyyk.........", "........#ykky#.....rr.", "......ooYYYYYYoo..rpRr",
    ".....oYYyYWWYyYYo.rRRr", "....oYYoYWWWWYoYYo.rr.", "....oo#yWWWWWWy#oo.k#.", "....##YyWWWWWWyY###y#.",
    "...#yYoywWWWWwyoYy#k#.", "...#yyyowwWWwwoyyy##..", "....#yy#owwwwo#yy##...", ".....##..####..##.....",
  },
}

-- Of who walks with them in Ecruteak: one that sits in the sun of the morning,
-- and one that sleeps until night.
JohtoCast.espeon = {
  wide = true,
  colors = { ["#"] = { 58, 33, 74 }, V = { 222, 165, 231 }, v = { 165, 115, 189 }, k = { 74, 74, 99 },
    R = { 239, 49, 58 }, r = { 148, 24, 58 }, p = { 255, 173, 181 }, W = { 255, 255, 255 }, N = { 33, 41, 132 },
    n = { 66, 74, 189 } },
  still = {
    "....#..........#.....", "...#V#........#V#....", "...#VV#......#VV#....", "...#kVV#....#VVk#....",
    "....#kVV####VVk#.....", "....#kkvVVVVvkk#.....", ".....#vVVpRVVv#......", ".###.#VVVRrVVV#.###..",
    "#VVV#VVVVvvVVVv#VVV#.", ".#vvVVNWVVVVWNVVvv#..", "..#VVvnNVVVVNnvVV#...", "...###VVV##VVV####.#.",
    "......#vVVVVv#..#V#V#", ".....#VvvvvvvV#..#V#.", ".....#VVVVVVVV#..#V#.", "....#vVVVVVVVVv#.#v#.",
    "....#VVvVvvVvVV##vv#.", "....#vV#VvvV#Vv#vv#..", "....#VV#V##V#VV###...", ".....##.#..#.##......",
  },
}

JohtoCast.umbreon = {
  wide = true,
  colors = { ["#"] = { 28, 28, 41 }, d = { 52, 52, 72 }, k = { 72, 72, 97 }, g = { 107, 107, 132 },
    Y = { 255, 222, 82 }, y = { 214, 156, 58 } },
  still = {
    "..#...........#..........", ".#k#.........#k#.........", ".#kk#.......#kk#.........",
    ".#yYY#.....#YYy#.........", "..#yYk#...#kYy#..........", "..#dkkk###kkkd#######....",
    "...#dkkkkkkkd#kkkkkgg#...", "...#kkkkYkkkk#dkkkkkkg#..", "..#kkkkYdYkkkk#dkkkkkkk#.",
    "..#kkkkYdYkkkk#dkkYYYkk#.", ".##kkkkkYkkkkk#kkYdddYkk#", "#d#k###kkk###k#kkykkkykk#",
    "#d#kkkkkkkkkkk#kkkyyykkk#", "#dd#kkkk#kkkk###kkkkkkkd#", "#dkk#kkkkkkk#kkk#######d#",
    ".#kkk#######kkkYYkkkkkd#.", "..#gk##gg#dkkkkYYYkkdd#..", "...####gk#ddkkkyYYddd#...",
    "......################...",
  },
}

JohtoCast.hatchLeft = {
  still = {
    "################", "#WWWWWWWWWWWWWW#", "#wwwwwwwwwwwwww#", "#wwwwwwwwwwwwww#",
    "#wwwwwwwwwwwwww#", "#wwkkkkkkkkkkww#", "#wwggggggggggww#", "#wwggggggggggww#",
    "#wwggggggggggww#", "#wwggggggggggww#", "#wwggggggggggww#", "#wwggggggggggww#",
    "#wwggggggggggww#", "#wwggggggggggww#", "#wwWWWWWWWWWWww#", "#wwwwwwwwwwwwww#",
    "#Y###YYY###YYY##", "####YYY###YYY###", "#wwwwwwwwwww####", "#wwWWWWWWWWW#333",
    "#wwggggggggg#3WW", "#wwwwwwwwwww#3WW", "#wwwwwwwwwww#322", "#wwWWWWWWWWW#322",
    "#wwggggggggg#322", "#wwwwwwwwwww####", "#wwwwwwwwwwwwww#", "#wwwwwwwwwwwwww#",
    "#gggggggggggggg#", "#gggggggggggggg#", "#gggggggggggggg#", "################",
  },
}

JohtoCast.hatchRight = {
  still = {
    "################", "#WWWWWWWWWWWWWW#", "#wwwwwwwwwwwwww#", "#wwwwwwwwwwwwww#",
    "#wwwwwwwwwwwwww#", "#wwkkkkkkkkkkww#", "#wwggggggggggww#", "#wwggggggggggww#",
    "#wwggggggggggww#", "#wwggggggggggww#", "#wwggggggggggww#", "#wwggggggggggww#",
    "#wwggggggggggww#", "#wwggggggggggww#", "#wwWWWWWWWWWWww#", "#wwwwwwwwwwwwww#",
    "#YYY###YYY###YY#", "YYY###YYY###YYY#", "####wwwwwwwwwww#", "333#WWWWWWWWWww#",
    "222#gggggggggww#", "222#wwwwwwwwwww#", "222#wwwwwwwwwww#", "222#WWWWWWWWWww#",
    "222#gggggggggww#", "####wwwwwwwwwww#", "#wwwwwwwwwwwwww#", "#wwwwwwwwwwwwww#",
    "#gggggggggggggg#", "#gggggggggggggg#", "#gggggggggggggg#", "################",
  },
}

-- The wood of Johto's old houses (src/Joinery.lua), over COLORS.
local CABINET = setmetatable({ ["#"] = Joinery.INK, h = Joinery.CHEST[1], H = Joinery.CHEST[2], x = Joinery.CHEST[3],
  a = Joinery.CHEST[4], Y = Joinery.GOLD[2] }, { __index = JohtoCast.COLORS })

JohtoCast.cabinetLeft = {
  colors = CABINET,
  still = {
    "################", "#hhhhhhhhhhhhhhh", "#hhhhhhhhhhhhhhh", "#HHHHHHHHHHHHHHH",
    "#hhhhhhhhhhhhhhh", "#hxxxxxxxxxxxxxx", "#haaaaaaaaaaaaaa", "#haaaaaWYYYaaaaa",
    "#haW33aWYYYaaaaa", "#haW33aWYYYaWTTa", "#haW33aWYYYaWTTa", "#haW33aWYYYaWTTa",
    "#ha333aYYYYaTTTa", "#hhhhhhhhhhhhhhh", "#hxxxxxxxxxxxxxx", "#haaaaaaaaaaaaaa",
    "#haaaaaWccccaaaa", "#haaaaaWccccaW33", "#haWOOaWccccaW33", "#haWOOaWccccaW33",
    "#haWOOaWccccaW33", "#haOOOaccccca333", "#hhhhhhhhhhhhhhh", "#hhhhhhhhhhhhhhx",
    "#hhhhhhhhhhhhhha", "#hhhhhhhhhhhhhha", "#hhhhhhhhhhhYYha", "#hhhhhhhhhhhYYha",
    "#hhhhhhhhhhhhhha", "#hHHHHHHHHHHHHHa", "#haaaaaaaaaaaaaa", "################",
  },
}

JohtoCast.cabinetRight = {
  colors = CABINET,
  still = {
    "################", "hhhhhhhhhhhhhHH#", "hhhhhhhhhhhhhHH#", "HHHHHHHHHHHHHHH#",
    "hhhhhhhhhhhhhHH#", "xxxxxxxxxxxxxHH#", "aaaaaaaaaaaaaHH#", "WVVVVaaaaaW4aHH#",
    "WVVVVaWLLaW4aHH#", "WVVVVaWLLaW4aHH#", "WVVVVaWLLaW4aHH#", "WVVVVaWLLaW4aHH#",
    "VVVVVaLLLa44aHH#", "hhhhhhhhhhhhhHH#", "xxxxxxxxxxxxxHH#", "aaaaaaaaaaaaaHH#",
    "aWYYYaaaaaWVaHH#", "aWYYYaaaaaWVaHH#", "aWYYYaWTTaWVaHH#", "aWYYYaWTTaWVaHH#",
    "aWYYYaWTTaWVaHH#", "aYYYYaTTTaVVaHH#", "hhhhhhhhhhhhhHH#", "hhhhhhhhhhhhhHH#",
    "hhhhhhhhhhhhhHH#", "hhhhhhhhhhhhhHH#", "hYYhhhhhhhhhhHH#", "hYYhhhhhhhhhhHH#",
    "hhhhhhhhhhhhhHH#", "HHHHHHHHHHHHHHH#", "aaaaaaaaaaaaaHH#", "################",
  },
}

JohtoCast.electrode = {
  still = {
    ".....######.....", "...##WWWWWW##...", "..#WWWWWWWWWw#..", ".#WWWWWWWWWWWw#.",
    ".#WWWWWWWWWWww#.", "#W##WWWWWW##Wwg#", "#WWW##WW##WWwwg#", "#WW#W#WW#W#Wwwg#",
    "#34WWWWWWWWww32#", "#33444444433332#", "#3#WWWWWWWW#322#", ".#33#W#W#W#322#.",
    ".#333####33322#.", "..#2333333221#..", "...##222221##...", ".....######.....",
  },
}

-- A boulder that fell on the ice, and stays there.
JohtoCast.iceStone = {
  dull = true,
  still = {
    "................", ".....ssssss.....", "...ssUSSSUUss...", "..sUSSSSSUSUss..",
    "..sUSSSSSSUUUs..", ".sUUSSSSSUSUUss.", ".sUSSSUSUUUUsUs.", ".sUUUSUUSUUsUss.",
    ".#UUUUUUUUUUsUs#", "#sUUUsUUUsUUUss#", "c#sUUUsUsUUUss#c", "Wc#ssUUUUUssss#W",
    "TWcc##ssssss##WT", ".TTWWcc####ccWT.", "...TTTWWWWWTTT..", "......TTTT......",
  },
}

JohtoCast.murkrow = {
  still = {
    "......##........", "....##kN##......", "...#NkNkN#......", "..#nNkkkN##.....",
    ".##kNNNNNk##....", "#kkkkkkkkkkk#...", ".####NNNNN###...", "...#N#NNNNN#....",
    "..###WNNNNN#....", ".#YYY#NNNNkk#...", "#YyyyNNNNkkkk#..", ".####kNNkkeekk#.",
    "...#kkkkkeeekk#.", "....#kkkkkeek##.", ".....##kkkk#....", "......#y#y#.....",
  },
}

JohtoCast.whirlpool, JohtoCast.smallWhirlpool = WhirlpoolArt.whole, WhirlpoolArt.small

for _, file in ipairs({ "JohtoPeople", "JohtoBeasts", "LeagueCast", "RedGyaradosArt" }) do
  for name, one in pairs(require(folder .. file)) do JohtoCast[name] = one end
end
for name in pairs(require(folder .. "JohtoHeroes")) do JohtoCast[name] = { wide = true, dressed = true } end

return JohtoCast
