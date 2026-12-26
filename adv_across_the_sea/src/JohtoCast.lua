-- Professor Elm, Silver, some POKéMON and things of the map, drawn a pixel at a time
-- after how HeartGold and SoulSilver dress them, as tall as FireRed's people
-- and as bright: nothing here is taken from any game.  Each letter is a colour
-- of COLORS and a dot is nothing.
--
--   head   three pictures: from the front, from behind and from the left
--   stand  the rest of the body in each of the three, on both feet
--   step   the same, on the left foot; from the left, first one foot and then
--          the other.  From the front and from behind the other foot is this
--          one in a mirror; who never walks has none
--   views  or all of them in one piece, in the same three views, with the steps
--          made from it (src/Strides.lua); from behind it can be `false`, for
--          who is seen from the front instead
--   still  or only one picture, for what is always seen the same way
--   dull   it lies in the ice or the water, which doesn't mirror it
--   wide   the sheet is two cells wide, with the drawing in the middle
--   dressed  walks as the player does when it is them (src/CharacterWalk.lua)
--   lent   who is seen as in a game of the player's own, Kanto's when `from` says
--          so and Emerald if not; `strides`, they walk here
--          and only stand there (src/Strides.lua)
--   colors the letters of this drawing alone, instead of COLORS
--
-- Almost everybody else is in src/JohtoPeople.lua, KOGA, BRUNO and LANCE
-- in src/LeagueCast.lua, and Ethan and Lyra in src/JohtoHeroes.lua.
local folder = (...):gsub("[^.]+$", "")

local JohtoCast = {}

JohtoCast.COLORS = {
  ["#"] = { 0, 0, 0 }, a = { 74, 41, 25 }, H = { 140, 90, 49 }, h = { 197, 148, 82 }, F = { 255, 214, 181 },
  f = { 247, 189, 148 }, d = { 222, 148, 115 }, u = { 123, 66, 66 }, W = { 255, 255, 255 },
  w = { 197, 197, 214 }, g = { 140, 140, 148 }, G = { 66, 189, 181 }, t = { 41, 132, 132 },
  B = { 132, 148, 66 }, b = { 90, 107, 49 }, ["1"] = { 107, 16, 33 }, ["2"] = { 181, 33, 49 },
  ["3"] = { 230, 74, 58 }, ["4"] = { 255, 140, 107 }, N = { 66, 66, 140 }, n = { 90, 99, 173 },
  e = { 33, 41, 66 }, P = { 99, 58, 132 }, p = { 49, 33, 99 }, K = { 74, 107, 115 }, k = { 58, 66, 74 },
  Y = { 255, 189, 41 }, y = { 206, 132, 33 }, C = { 255, 214, 107 }, R = { 230, 74, 58 }, r = { 148, 41, 41 },
  O = { 255, 115, 74 }, V = { 206, 148, 214 },
  v = { 148, 90, 165 }, m = { 33, 90, 49 }, M = { 66, 148, 74 }, L = { 115, 197, 82 }, l = { 181, 239, 123 },
  x = { 107, 66, 41 }, T = { 74, 173, 198 }, i = { 255, 140, 189 }, I = { 231, 82, 140 }, j = { 189, 57, 107 },
  q = { 49, 123, 156 }, Q = { 24, 57, 90 }, c = { 140, 214, 222 },
  Z = { 107, 197, 156 }, S = { 206, 173, 99 }, U = { 132, 123, 66 }, s = { 66, 66, 33 },
}

JohtoCast.elm = {
  head = {
    {
      ".....aa..aa.....", "...##HhHHhH##...", "..#aHhhhhhhHa#..", ".#HhHhhhhhhHhH#.",
      ".#hhdhhHHhhdhh#.", "#HdFFFFFFFFFFdH#", "#dFFhhFFFFhhFFd#", "#ddFFFFFFFFFFdd#",
      ".#daaaaFFaaaad#.", ".#aWWgaaaagWWa#.", ".#Hdg#FFFF#gdH#.", "..udFFFFFFFFdu..",
      "..#uuFFddFFuu#..",
    },
    {
      ".....aa..aa.....", "...##HhaahH##...", "..#HhhhhhhhhH#..", ".#HHhHhhhhHhHH#.",
      ".#HhhhhhhhhhhH#.", "#HhhhhhhhhhhhhH#", "#dHHHhhhhhhHHHd#", "#dHHHHHHHHHHHHd#",
      ".#aHHHHHHHHHHa#.", "..#HHHHHHHHHH#..", "..#aHHHHHHHHa#..", "...#aHHHHHHa#...",
      "...##aaaaaa##...",
    },
    {
      ".....aa.........", "...HHhhaaaa.....", "..HhhhhhhHha#...", "..#HHhhhhhhhH#..",
      "..#FhHFhhhhhhH#.", ".#FFFFFFdhhhhhH#", ".uFFFFFFdhhhhHH#", ".aaaaFaaaHHhHHH#",
      ".uaWWgaddudHHHa#", ".uF#WgFdduddHa#.", "..dFFFFddddHa#..", "..uuFFFFddua##..",
      "....uuuudd#a....",
    },
  },
  stand = {
    {
      ".#wW#uddddu#Ww#.", "#gWWgwGttGwgWWg#", "#FfgWwGGGGwWgfF#", "#FF#WWtGGtWW#FF#",
      ".##wWWtGGtWWw##.", "..#bWWBBBBWWb#..", "..#Bbbb##bbbB#..", "..#uuu#..#uuu#..",
      "...###....###...",
    },
    {
      ".#wW#uuuuuu#Ww#.", "#gWwgwwwwwwgwWg#", "#FfggggggggggfF#", "#FF#wWwwwwWw#FF#",
      ".##wWWWWWWWWw##.", "..#bwWWWWWWwb#..", "..#BbbbbbbbbB#..", "..#uuu#..#uuu#..",
      "...###....###...",
    },
    {
      "....#gwWWgw#....", "....#tGWWgww#...", "....#tGWWgWw#...", "....#tWFdugWw#..",
      ".....#WFF#wWw#..", ".....#wggwwwg#..", ".....#bBBbb##...", ".....#uuuaa#....",
      "......#####.....",
    },
  },
  step = {
    {
      ".#FW#uddddu#Ww#.", "#FfWwGttGwgWWWg#", "#Ff#wGGGGwWgWWg#", ".###WtGGtWW#FfF#",
      "..#wWtGGtWWw#FF#", "..#bWWBBBBW###..", "...#BBbb#bb#....", "...#uuu###......",
      "....###.........",
    },
    {
      ".#FW#uuuuuu#Ww#.", "#FfWwwwwwwgwWWg#", "#Ff#gggggggggWg#", ".###wWwwwwWw#fF#",
      "..#wWWWWWWWww#F#", "..#bwWWWWWWw##..", "...#Bbbb#bb#....", "...#uuu###......",
      "....###.........",
    },
    {
      "....#gwWWgw#....", "....#tGWWgww#...", "...#tGWWWgWw#...", "..#FWWwwgWWw#...",
      "..#FF#WWwWWww#..", "...##wggwwwg#...", "...#BBb##bbb#...", "..#uuu#..#uua#..",
      "...###....###...",
    },
    {
      "....#gwWWgw#....", "....#tGWWggw#...", "....#tGWWgWWw#..", "....#tWWWwgWWF#.",
      ".....#WWwww#FF#.", ".....#wggwwg##..", "....#bb#BBb#....", "...#uua##uuu#...",
      "....###..###....",
    },
  },
}

JohtoCast.silver = {
  head = {
    {
      "........11......", ".......131......", ".....113211.....", "...1133333311...",
      "..#2333443332#..", ".#234433323332#.", "#22333333323332#", "#22333133333232#",
      "122323d123332221", ".12223ddd113321.", ".1222#ddddd#321.", "#1221wPdddPw121#",
      "#121dW#FFF#Wd21#", "#121dFFFFFFFd21#",
    },
    {
      "........11......", ".......131......", ".....113211.....", "...1133433311...",
      "..#2334433332#..", ".#233333344432#.", "#22333333333322#", "#22233333333222#",
      "1222223333222221", ".12222222222221.", ".12222222222221.", "#12222222222221#",
      "#22122211222122#", ".#122122221221#.",
    },
    {
      ".....111........", ".....133111.....", "......13332211..", "....1123333332#.",
      "...#2333334433#.", "..#133324433333#", "..#2133332222221", "..#2d13332222221",
      "...#dd#332222221", "...udPW132222221", "...dF#Wd32222121", "...uFFFdd1222221",
      "....uFFdd1222111", ".....uuud#11111.",
    },
  },
  stand = {
    {
      ".#11udFFdFFdu1#.", ".#nNNeudddueNn#.", "u2NnNee2eeNNnN2u", "udd#N2Ne3eN2#ddu",
      ".uu#P222222P#uu.", "..#pPppppppPp#..", "..#111#..#111#..", "...###....###...",
    },
    {
      ".#N1211NN1121N#.", ".#nNNNNNNNNNNn#.", "u2NNNNNNNNNNNN2u", "udd#NNNNNNNN#ddu",
      ".uu#P222222P#uu.", "..#pPppppppPp#..", "..#111#..#111#..", "...###....###...",
    },
    {
      "....#N1NnNe#....", "....#N2NnNNe#...", "....#e2NNNNe#...", ".....#Ndd2N#....",
      ".....#udd2P#....", ".....#pPPpP#....", ".....#1111#.....", "......####......",
    },
  },
  step = {
    {
      ".#11udFFdFFdu1#.", "#dNNeudddueNNn#.", "#ddnNee2eeNNnNn#", ".##eN2Ne3eN2nN2#",
      "..#P222222Pe#dd#", "..#PPpppppP###..", "...#111###......", "....###.........",
    },
    {
      ".#N1211NN1121N#.", "#dNNNNNNNNNNNn#.", "#ddNNNNNNNNNNNn#", ".##NNNNNNNNNNN2#",
      "..#P222222P##dd#", "..#PPpppppP###..", "...#111###......", "....###.........",
    },
    {
      "....#N1NnNe#....", "....#N2NnNNe#...", "...#2NNNNNNe#...", "..#ddNeNNNNe#...",
      "...##222222P#...", "...#PPp##pPp#...", "..#111#..#111#..", "...###....###...",
    },
    {
      "....#N1NnNe#....", "....#N2NnNNe#...", "....#eNNNNNN2#..", ".....#NNNe#dd#..",
      ".....#22222##...", "....#pp#PPp#....", "...#111##111#...", "....###..###....",
    },
  },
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
  still = {
    "......##.#......", ".....#x##x#.....", "....##HHHx......", "...#hhHHHH#.....", "..#h#hHHHH#.....",
    "YYy#FFhHHH#.....", ".yy#FFhHH#......", "..##hFHHH###....", ".L.#hHHHHHHH##..", ".MLxHHhhHHHHxx#.",
    "..M#WhhHHHxxx#..", "..LM#FFhhHH##...", "...M##FFFF##....", "..l...y..y......", ".....yy.yy......",
  },
}

-- The tree of Route 36 that is not one.
JohtoCast.sudowoodo = { lent = "OBJ_EVENT_GFX_SUDOWOODO" }

JohtoCast.miltank = {
  still = {
    "..#..........#..", ".#Y#.######.#y#.", ".#Y##kkkkkk##y#.", "..##kkkkkkkk##..",
    "#ii#kiFkkFik#ii#", ".##iiiiiiiiI##..", "...#i#iiii#I#...", "...#iFFFFFFI#...",
    "..#iFduFFudFI#..", "..##iFFuuFFI##..", ".#kkIIIIIIIIkk#.", ".#kiFFFFFFFFik#.",
    "#iiFFiFFFFiFFIi#", "#kkFFFFFFFFFFkk#", "#kkFFiFFFFiFFkk#", ".##IFFFFFFFFI##.",
    "..#iiIFFFFIII#..", "..#iiI####iII#..", "..#kkk#..#kkk#..", "..####....####..",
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

JohtoCast.cabinetLeft = {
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

JohtoCast.whirlpool = {
  dull = true,
  still = {
    "................", "....WWWWWWWW....", "..WWccccccccWW..", ".WccTTTTTTTTccW.",
    ".WcTWWWWWWWTTcW.", "WcTWccccccTWTTcW", "WcTWcTqqqTcTWTcW", "WcTWcqWWqqTcWTcW",
    "WcTWcqWqQqTcWTcW", "WcTTWcTqqTTcWTcW", "WccTWWcccccWWTcW", ".WcTTTWWWWWTTcW.",
    ".WWccTTTTTTTccW.", "..WWWccccccWWW..", "....WWWWWWWW....", "................",
  },
}

for _, file in ipairs({ "JohtoPeople", "LeagueCast" }) do
  for name, one in pairs(require(folder .. file)) do JohtoCast[name] = one end
end
for name in pairs(require(folder .. "JohtoHeroes")) do JohtoCast[name] = { wide = true, dressed = true } end

return JohtoCast
