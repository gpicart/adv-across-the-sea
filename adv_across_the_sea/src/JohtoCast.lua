-- Professor Elm, Silver, Gold and Kris on the map, drawn a pixel at a time
-- after how HeartGold and SoulSilver dress them, as tall as FireRed's people
-- and as bright: nothing here is taken from any game.  Each letter is a colour
-- of COLORS and a dot is nothing.
--
--   head   three pictures: from the front, from behind and from the left
--   stand  the rest of the body in each of the three, on both feet
--   step   the same, on the left foot; from the left, first one foot and then
--          the other.  From the front and from behind the other foot is this
--          one in a mirror
local JohtoCast = {}

JohtoCast.COLORS = {
  ["#"] = { 0, 0, 0 }, a = { 74, 41, 25 }, H = { 140, 90, 49 }, h = { 197, 148, 82 }, F = { 255, 214, 181 },
  f = { 247, 189, 148 }, d = { 222, 148, 115 }, u = { 123, 66, 66 }, W = { 255, 255, 255 },
  w = { 197, 197, 214 }, g = { 140, 140, 148 }, G = { 66, 189, 181 }, t = { 41, 132, 132 },
  B = { 132, 148, 66 }, b = { 90, 107, 49 }, ["1"] = { 107, 16, 33 }, ["2"] = { 181, 33, 49 },
  ["3"] = { 230, 74, 58 }, ["4"] = { 255, 140, 107 }, N = { 66, 66, 140 }, n = { 90, 99, 173 },
  e = { 33, 41, 66 }, P = { 99, 58, 132 }, p = { 49, 33, 99 }, K = { 74, 107, 115 }, k = { 58, 66, 74 },
  Y = { 255, 189, 41 }, y = { 206, 132, 33 }, C = { 255, 214, 107 }, R = { 230, 74, 58 }, r = { 148, 41, 41 },
  O = { 255, 115, 74 }, T = { 74, 173, 198 }, q = { 49, 123, 156 }, Q = { 24, 57, 90 }, c = { 140, 214, 222 },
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

JohtoCast.gold = {
  head = {
    {
      ".....kkkkkk.....", "...#kKYYYYKk#...", "..#kKyYYYYyKk#..", ".#kKKYYYYYYKKk#.",
      ".#kkK##YYYYYKk#.", ".#kk#KK##YYYkk#.", "#ukKKKKK#kyykku#", "#d#KK#k##yyykkd#",
      "#ud####yyyykkud#", ".##dwkuuukweu#..", ".#ddW#ddd#Wdd#..", "..udFFFFFFFdu...",
      "..#udFFdFFdu#...",
    },
    {
      ".....yyyyyy.....", "...#kYYYYYYk#...", "..#kKYYYYYYKk#..", ".#kKKYYYYYYKKk#.",
      ".#kKYYYYYYYYKk#.", ".#kkYYYYYYYYkk#.", "#ukkyYYYYYYykku#", "#d#kkyyyyyykk#d#",
      "#d#eekkkkkkee#d#", ".u#KKKKKKKKKK#u.", "..##KKKKKKKK##..", "...##########...",
      "..#R#gwwwwg#R#..",
    },
    {
      "......######....", "....##KKKKKk##..", "...#YYYYYYYYyk#.", "..#YYYYYYYYYyKk#",
      "kKyyYKKKKKYyyKK#", "kKKyKkkkkkkykKk#", ".KKyykkkkkk##k#.", "..k#yyeeeeeee#..",
      "...uudddukkkk#..", "...ud#wduddKk#..", "...ud#WdddKk#...", "...dFFFFdddu#...",
      "....uFFdduu##...",
    },
  },
  stand = {
    {
      ".#OR#uddddu#RO#.", ".#RO#wKKKKw#OR#.", "#FdkRWwKKwWRkdF#", "#FF#RRWkkWRR#FF#",
      ".###kuRwwRuk###.", "..#KkKkKKkKkK#..", "..#kkk####kkk#..", "..#www#..#www#..",
      "...###....###...",
    },
    {
      ".#ORukwwwwkuRO#.", ".#RORwWWWWwROR#.", "#FdRkWWWWWWkRdF#", "#FF#gwWWWWwg#FF#",
      ".###kgwwwwgk###.", "..#KKkggggkKK#..", "..#kkk####kkk#..", "..#www#..#www#..",
      "...###....###...",
    },
    {
      ".....uuuu#gw#...", ".....WuRR#wWw#..", ".....#RORukWw#..", ".....#uRORkWw#..",
      ".....#uFdu#gw#..", ".....#KdFuk##...", ".....#KKkkk#....", ".....#wwgg#.....",
      "......####......",
    },
  },
  step = {
    {
      ".#OR#uddddu#RO#.", "#dORwKKKKw#RORR#", "#dd#RwKKwWRkRRR#", ".###RWkkWRRkkdF#",
      "..#kuRwwRuk##FF#", "..#KKKkKKkKK##..", "...#KKk#kkk#....", "...#www###......",
      "....###.........",
    },
    {
      ".#ORukwwwwkuRO#.", "#dORwWWWWwRORR#.", "#dd#kWWWWWWkRRR#", ".###gwWWWWwgkdF#",
      "..#kgwwwwgkk#FF#", "..#KKkggggkKK##.", "...#KKk#kkk#....", "...#www###......",
      "....###.........",
    },
    {
      ".....uuuu#gw#...", ".....RRRR#wWw#..", "....#RORukWw#...", "...#uRRRkkWw#...",
      "..#FFu#kkggw#...", "...##KKkkkk#....", "...#KKk##kkk#...", "..#wwg#..#wgg#..",
      "...###....###...",
    },
    {
      ".....uuuu#gw#...", ".....WuRR#wWw#..", ".....#RRORRWw#..", ".....#RRRkRuF#..",
      ".....#kRkk#FF#..", ".....#KKkkk##...", "....#kk#KKk#....", "...#wgg##wwg#...",
      "....###..###....",
    },
  },
}

JohtoCast.kris = {
  head = {
    {
      ".....yyyyyy.....", "...yyYYYYYYyy...", ".yYYCCYYYYYYYYy.", "QyYYYYYYYYYYYYyQ",
      "QTyYYYYYYYYYYyTQ", "QTTyyyyyyyyyyTTQ", "QcTTTTTTTTTTTTcQ", "QTqTTTdTTdTTTqTQ",
      "QqQdW#dddd#WdQqQ", "QTQdW#ffff#WdQTQ", "QTquFFFFFFFFuqTQ", ".QTQuFFddFFuQTQ.",
      ".QqQ#uddddu#QqQ.",
    },
    {
      ".....yyyyyy.....", "...yyYYYYYYyy...", ".yYYCCYYYYYYYYy.", "QyYYYYYYYYYYYYyQ",
      "QTyYYYYYYYYYYyTQ", "QTTyyyyyyyyyyTTQ", "QcTTTTTTTTTTTTcQ", "QTqTTTTTTTTTTqTQ",
      "QqQqTTTTTTTTqQqQ", "QTQqqTTTTTTqqQTQ", "QTqQqqqqqqqqQqTQ", ".QTQQqqqqqqQQTQ.",
      ".QqQ#QQQQQQ#QqQ.",
    },
    {
      ".....yyyyyy.....", "...yyYYYYYYyy...", ".yYCCYYYYYYYYYy.", ".yYYYYYYYYYYYyQ.",
      "yYYYYYYYYYYyyQTQ", "yyyyyyyyyyyTTQTQ", "..QTTcTTTTTTTQTQ", "...qdTdTTddTqQTQ",
      "...u#WddTuddqQqQ", "...dF#WdTdfqQTTQ", "...dFFFFdddqQTqQ", "....uFFdduQQQTQ.",
      ".....uuuud#QTqQ.",
    },
  },
  stand = {
    {
      ".#WW#RuuuuR#WW#.", "#wWWWRRuuRRWWWw#", "#FfwWRRrRRRWwfF#", "#FF#WWRrRRWW#FF#",
      ".###YYYYYYYY###.", "..#YYYyyyyYYY#..", "..#RRR#..#RRR#..", "...###....###...",
    },
    {
      ".#WW#RuuuuR#WW#.", "#wWWWwWWWWwWWWw#", "#FfwWWWWWWWWwfF#", "#FF#wWWWWWWw#FF#",
      ".###YYYYYYYY###.", "..#YYYyyyyYYY#..", "..#RRR#..#RRR#..", "...###....###...",
    },
    {
      ".....#RRWWw#QQ..", ".....#RWWWWw#...", ".....#RWwWWw#...", ".....#WwfdWw#...",
      "......#YfFY#....", ".....#YYyYY#....", ".....#RRRr#.....", "......####......",
    },
  },
  step = {
    {
      "#FWW#RuuuuR#WW#.", "#FfwWRRuuRRWWWw#", ".##WRRrRRRWwWWw#", "..#WWRrRRWW#FfF#",
      "..#YYYYYYYY##FF#", "...#YYYy#yy###..", "...#RRR###......", "....###.........",
    },
    {
      "#FWW#RuuuuR#WW#.", "#FfwwWWWWwWWWWw#", ".##WWWWWWWWwWWw#", "..#wWWWWWWw#FfF#",
      "..#YYYYYYYY##FF#", "...#YYYy#yy###..", "...#RRR###......", "....###.........",
    },
    {
      ".....#RRWWw#QQ..", ".....#RWWWWw#...", "...##WWwWWWw#...", "..#FfWw#wWWw#...",
      "...##YYYYYY#....", "...#YYy##yYY#...", "..#RRR#..#RRr#..", "...###....###...",
    },
    {
      ".....#RRWWw#QQ..", ".....#RWWWWw#...", ".....#RWWwWWw#..", ".....#WWWw#fF#..",
      ".....#YYYYY##...", "....#yy#YYy#....", "...#RRr##RRR#...", "....###..###....",
    },
  },
}

return JohtoCast
