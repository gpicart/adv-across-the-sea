-- Professor Elm, Silver, Gold, Kris and others on the map, drawn a pixel at a time
-- after how HeartGold and SoulSilver dress them, as tall as FireRed's people
-- and as bright: nothing here is taken from any game.  Each letter is a colour
-- of COLORS and a dot is nothing.
--
--   head   three pictures: from the front, from behind and from the left
--   stand  the rest of the body in each of the three, on both feet
--   step   the same, on the left foot; from the left, first one foot and then
--          the other.  From the front and from behind the other foot is this
--          one in a mirror; who never walks has none
--   still  or only one picture, for what is always seen the same way; `wide`,
--          when it takes two cells
--   dull   it lies in the ice or the water, which doesn't mirror it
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
  q = { 49, 123, 156 }, Q = { 24, 57, 90 }, c = { 140, 214, 222 }, z = { 165, 239, 198 },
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

JohtoCast.sage = {
  head = {
    {
      "....########....", "...#FWFFFFFf#...", "..#FWWFFFFFFf#..", ".#FFFFFFFFFFfd#.",
      ".#FFFFFFFFFFfd#.", ".#FFuuFFFFuufd#.", "#dFFW#FFFF#Wfdd#", "#dFFW#FFFF#Wfdd#",
      ".#fFFFFddFFFfd#.", "..#dfFFFFFfdd#..", "...##uddddu##...",
    },
    {
      "....########....", "...#FWFFFFFf#...", "..#FWWFFFFFFf#..", ".#FFFFFFFFFffd#.",
      ".#FFFFFFFFFffd#.", ".#FFFFFFFFFffd#.", "#dFFFFFFFFfffdd#", "#dfFFFFFFffffdd#",
      ".#dfffffffffdd#.", "..#ddddddddddd#.", "...##uuuuuu##...",
    },
    {
      "....########....", "...#FWFFFFff#...", "..#FWFFFFFFff#..", "..#FFFFFFFFffd#.",
      "..#FFFFFFFFffd#.", "..#uuFFFFFFffd#.", ".#FW#FFFfdFfdd#.", "..#W#FFFFdFfdd#.",
      "..#fFFFFFffddd#.", "...#ddFFffddd#..", "....###uddd##...",
    },
  },
  stand = {
    {
      "..#CY#uddu#Yy#..", ".#CYYv#uu#vYYy#.", "#CYYYvv##vvYYYy#", "#YYYvv#FF#vPYYy#",
      "#YYYvv#Ff#vPYYy#", ".#YYYY#Ff#YYYy#.", ".##yyy#dd#yyy##.", ".#vvvvPvvvvvPP#.",
      ".#PPPPPPPPPPPP#.", "..##WW#..#Ww##..", "...####..####...",
    },
    {
      "..#vv#uuuu#vP#..", ".#CYvvvvvvvPyy#.", "#CYYYvvvvvPYYyy#", "#YYYYYvvvYYYYyy#",
      "#YYyYYYYYYYYyyy#", ".#YYyYYYYYYyyy#.", ".##yyyyyyyyyy##.", ".#vvvvPvvvvvPP#.",
      ".#PPPPPPPPPPPP#.", "..##WW#..#Ww##..", "...####..####...",
    },
    {
      ".....#vuuP#.....", "....#vCYYyP#....", "....#vCYYYyP#...", "...#FfYYYYyP#...",
      "...#FfYYYyyP#...", "....##yyyyyP#...", "....#vvyyyPP#...", "....#vvPvvPP#...",
      "....#PPPPPPP#...", ".....#WWww#.....", ".....######.....",
    },
  },
}

JohtoCast.falkner = {
  head = {
    {
      ".......##.......", ".....##Tq##.#...", "...##TTqqqq##...", "..#TTTqqqqqqQ#..",
      ".#TqTTqqqqqqQQ#.", ".#qTTqqqqqqqqQ#.", "#QqqqqqqQqqqqQ#.", "#QqqqqqQFdqqQQQ#",
      ".#QqqqQFFFW#QQ#.", "..#Qqq#FFFW#dQ#.", "..##Qq#FddFd##..", "...###uddddu#...",
    },
    {
      ".......##.......", "...#.##Tq##.....", "...##TTqqqq##...", "..#TTTqqqqqqQ#..",
      ".#TTTqqqqqqqQQ#.", ".#TTqqqqqqqqQQ#.", ".#TqqqqqqqqqQQ#.", "#QqqqqqqqqqqQQQ#",
      ".#QqqqqqqqqqQQ#.", ".#QQqQqqqQqQQQ#.", "..#QQ#QQQQ#QQ#..", "...###uuuuu##...",
    },
    {
      ".......##.......", ".....##Tq###....", "...##TTqqqqq#...", "..#TTTqqqqqqQ#..",
      ".#TTqqqqqqqqQQ#.", ".#TqqqqqqqqqQQ#.", ".#qqqqqqQqqqQQQ#", "..#QqqQQdqqqQQ#.",
      "..#FQQWFFdQqQ#..", "..#FF#WFFdQQQ#..", "...#dFFFdd#Q#...", "....##uudd##....",
    },
  },
  stand = {
    {
      "..#TT#uddu#TK#..", ".#cTTT#uu#TTKq#.", "#cTTtTT##TTtTTq#", "#FfTKTTTTTTKTfF#",
      "#FF#KTTTTTTK#FF#", ".##.#WWwWWw#.##.", "...#qqqWqqqQ#...", "...#qqQ##qqQ#...",
      "...#WWw#.#WW#...", "....###...###...",
    },
    {
      "..#TT#uuuu#TK#..", ".#cTTTTTTTTTKq#.", "#cTTTTTTTTTTTTq#", "#FfTKTTTTTTKTfF#",
      "#FF#KTTTTTTK#FF#", ".##.#WWWWWw#.##.", "...#qqqqqqqQ#...", "...#qqQ##qqQ#...",
      "...#WWw#.#WW#...", "....###...###...",
    },
    {
      "....#cTTTTK#....", "....#TTcTTKK#...", "....#TTcTTTK#...", "....#TTFFTTK#...",
      ".....#TFf#TK#...", ".....#WW#WWw#...", ".....#qqqqqQ#...", ".....#qqqqQQ#...",
      ".....#WWWw##....", ".....######.....",
    },
  },
}

JohtoCast.bugsy = {
  head = {
    {
      "................", ".....######.....", "...##VVvvvv##...", "..#VVvvvvvvvP#..",
      ".#VVvvvvvvvvPP#.", ".#Vvvvvvvvvvvv#.", "#vvvvvPvvPvvvPP#", "#vvvPFvFFvFPvvP#",
      "#vPvF#FFFF#FvPP#", ".#PvF#FFFF#fPP#.", ".#PP#dFFFFd#PP#.", "..##.#uddu#.##..",
    },
    {
      "................", ".....######.....", "...##VVvvvv##...", "..#VVvvvvvvvP#..",
      ".#VVvvvvvvvvPP#.", ".#Vvvvvvvvvvvv#.", "#VvvvvvvvvvvvvP#", "#vvvvvvvvvvvvPP#",
      "#vvvPvvvvPvvvPP#", ".#PvPPvPPvPPPP#.", ".#PPPPPPPPPPPP#.", "..##PuuuuuuP##..",
    },
    {
      "................", "....######......", "...#VVvvvv##....", "..#VVvvvvvvP#...",
      ".#VVvvvvvvvvP#..", ".#vvvvvvvvvvPP#.", ".#vPvvPvvvvvPP#.", ".#PFvFFPvvvvvP#.",
      "..#W#FFFPvvPPP#.", "..#F#FFFPvPPP#..", "..#dFFFFdPPP#...", "...###uud###....",
    },
  },
  stand = {
    {
      "..#mMLuddLMm#...", "..#MmLYLYLmMm#..", ".#MMm#LYYL#mMM#.", ".#mm##LLLL##mm#.",
      ".#FF#mLYLLm#FF#.", "..##.#MMMM#.##..", "...#MMMmMMMm#...", "....#FF##FF#....",
      "....#Ww##Ww#....", "...#xxx##xxx#...",
    },
    {
      "...#mMMMMMMm#...", "..#MMMMMMMMMm#..", ".#MMmMMMMMMmMM#.", ".#mm#MMMMMM#mm#.",
      ".#FF#mMMMMm#FF#.", "..##.#MMMM#.##..", "...#MMMmMMMm#...", "....#FF##FF#....",
      "....#Ww##Ww#....", "...#xxx##xxx#...",
    },
    {
      "....#mMMm#......", "....#MMMMm#.....", "....#LMMMm#.....", "....#LMFMm#.....",
      "....#mFFm#......", "....#MMMMm#.....", "....#MMMmm#.....", ".....#FFd#......",
      ".....#Www#......", "...#xxxxx#......",
    },
  },
}

JohtoCast.kurt = {
  head = {
    {
      ".....######.....", "...##FFFFFf##...", "..#FFWFFFFFFf#..", ".#wFFFFFFFFFfw#.",
      ".#WwFFFFFFFFwW#.", "#WWwFFFFFFFFwWW#", "#WwWWWFFFFWWWwW#", "#ww#F#FFFF#F#ww#",
      ".##FF#FddF#FF##.", "..#fWWWWWWWWf#..", "..#wWWuuuuWWw#..", "...##WWWWWW##...",
    },
    {
      ".....######.....", "...##FFFFFf##...", "..#FFWFFFFFFf#..", ".#wFFFFFFFFFfw#.",
      ".#WWwFFFFFFwWW#.", "#WWWWWWWWWWWWWW#", "#WWWWWWWWWWWWwW#", "#wWWWWWWWWWWWww#",
      ".#wwWWwWWwWWww#.", "..#wwwwwwwwww#..", "..##wdffffdw##..", "...###dddd###...",
    },
    {
      ".....######.....", "...##FFFFff#....", "..#FFWFFFFff#...", "..#FFFFFFFfww#..",
      "..#FFFFFFfwWWw#.", ".#WWWFFFfwWWWw#.", ".#F#FFFFfwwWWw#.", "..##FFFFdfwww#..",
      ".#dFFFFFdfww#...", "..#WWWWWWfd#....", "..#wWWWWWw#.....", "...##WWww##.....",
    },
  },
  stand = {
    {
      "..#HhhWWWWhhH#..", ".#Hhhh#WW#hhhH#.", "#hhHhhhwwhhhHhh#", "#hHHhhhaahhhHHh#",
      "#FF#Hhhaahhh#FF#", ".##.#xxxxxx#.##.", "...#HhhaahhH#...", "...#KKK##KKK#...",
      "...#kKk##kKk#...", "....###..###....",
    },
    {
      "..#HhhhhhhhhH#..", ".#HhhhhhhhhhhH#.", "#hhHhhhhhhhhHhh#", "#hHHhhhhhhhhHHh#",
      "#FF#Hhhhhhhh#FF#", ".##.#xxxxxx#.##.", "...#HhhhhhhH#...", "...#KKK##KKK#...",
      "...#kKk##kKk#...", "....###..###....",
    },
    {
      "....#hhhhhH#....", "...#hhhhhhH#....", "...#hhHhhhH#....", "...#hhHhhHH#....",
      "...#HFFHhhH#....", "....#Fdxxx#.....", "....#HhhhhH#....", "....#KKKKk#.....",
      "....#kKKkk#.....", ".....#####......",
    },
  },
}

JohtoCast.whitney = {
  head = {
    {
      "................", ".....######.....", "...##iiIIII##...", "..#iiIIIIIIIj#..",
      ".#iiIIIIIIIIjj#.", ".#iIIIIjIIIIIj#.", "#jIIIjIjIIjIIjj#", "#YYjFFjFFjFFjIj#",
      "#Ij#F#FFFF#F#jj#", ".#I#F#FFFF#F#j#.", "#Ij#dFFuuFd##jI#", ".##.##uddu##.##.",
    },
    {
      "................", ".....######.....", "...##iiIIII##...", "..#iiIIIIIIIj#..",
      ".#iiIIIIIIIIjj#.", ".#iIIIIIIIIIIj#.", "#iIIIIIIIIIIIjj#", "#IIIIIIIIIIIIjj#",
      "#IIIjIIIIjIIjjj#", ".#IjjIjIIjIjjj#.", "#Ij#jjjjjjjj#jI#", ".##.##juuj##.##.",
    },
    {
      "................", "....######......", "...#iiIIII##....", "..#iiIIIIIIj#...",
      ".#iiIIIIIIIIj#..", ".#IIIIIIIIIIjj#.", ".#IjIIjIIIIIjj#.", ".#jFjFFYYIIIIj#.",
      "..#W#FFFjIIjjj##", "..#F#FFFjIj##Ij#", "..#dFFFFdj##jj#.", "...###uud##.##..",
    },
  },
  stand = {
    {
      "...#WWPYYPWw#...", "..#WWWWPPWWww#..", ".#IWWWWYYWWWwj#.", ".#F#WWWPPWWw#F#.",
      ".##.#WWYYWw#.##.", "...#nnnnnnnN#...", "...#nnN##nnN#...", "....#FF##Fd#....",
      "....#ee##ee#....", "...#WWI##IWw#...",
    },
    {
      "...#WWWWWWWw#...", "..#WWWWWWWWww#..", ".#IWWWWWWWWwwj#.", ".#F#WWWWWWww#F#.",
      ".##.#WWWWww#.##.", "...#nnnnnnnN#...", "...#nnN##nnN#...", "....#FF##Fd#....",
      "....#ee##ee#....", "...#IWW##WwI#...",
    },
    {
      "....#WWWw#......", "....#WWWWw#.....", "....#WWIIw#.....", "....#WWFFw#.....",
      "....#wWFd#......", "....#nnnnN#.....", "....#nnnNN#.....", ".....#FFd#......",
      ".....#eee#......", "...#WWWIw#......",
    },
  },
}

JohtoCast.fruitTree = {
  still = {
    "................", ".....######.....", "...##llLLll##...", "..#llLLllLLLL#..",
    ".#lLLllLLLMLLm#.", ".#LrRLLLLMMLMm#.", "#lLROLLLLLMMMMm#", "#LLLLLMrRMLLMMm#",
    "#LMLLMMROMMLMmm#", "#MLLLLMMMMrRMMm#", "#mMMLMMLMMROMmm#", ".#mMMMMMMMMMmm#.",
    ".#mmMrRMMmMmmm#.", "..#mmROmmmmmm#..", "...##mmmmmm##...", ".....#xHHx#.....",
    ".....#xHhx#.....", ".....#xHHx#.....", "....#xxHxxx#....", ".....######.....",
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
JohtoCast.sudowoodo = {
  still = {
    "................", "...##......##...", "..#hH#....#hH#..", "..#hH#.##.#HH#..", "..#hHH#hH#HHx#..",
    "..#hhHHhHHHHx#..", "...#hHHHHHHx#...", "...#hHHHHHHx#...", "...#W#HHHW#x#...", "...#h#HHHH#x#...",
    ".##.#hHHHHx#.##.", "#lL##hxuuxx##LM#", "#LLM##hHHx##LLM#", "#LMMHxhYYHxHLMm#", ".#mmHHhYYHxHMm#.",
    "..##xxhHHHxxx#..", "....#hHHYHx#....", "....#hHHHHx#....", "...#hHH##HHx#...", "...####..####...",
  },
}

-- MORTY, of Ecruteak.
JohtoCast.morty = {
  head = {
    {
      "................", ".....##.###.....", "...##CC#CCC##...", "..#CCCYCCCYCy#..", ".#CCYCCCYCCYCy#.",
      ".#CYCCYCCYCCYy#.", "#yCYvCYvCYvCyy#.", ".#VVVvvVvvvvv##.", ".#yF#FFFFF#FC#..", ".#CF#FFFFF#FC#..",
      "..#ddFFFFFdd#...", "...##vVVVv##....",
    },
    {
      "................", ".....###.##.....", "...##CCC#CC##...", "..#yCYCCCYCCC#..", ".#yCYCCYCCCYCC#.",
      ".#yYCCYCCYCCYC#.", ".#yyCYCCYCCYCy#.", ".##vvvvvvvvvv#..", "..#vCyCCyCyvP#..", "..#PyCyyCyyPv#..",
      "...#vyyCyy#v#...", "...##vVvvv##....",
    },
    {
      "................", "....##.###......", "...#CC#CCC##....", "..#CCYCCCYCC#...", ".#CYCCYCCCYCy#..",
      ".#YCCYCCYCCYy#..", ".#vCYvCYCCYyy#..", "..#VVVvvvvvvv#..", "..#F#FFCyvvP#...", "..#F#FFCCyy#v#..",
      "...#FFFFdyy##...", "....##vVVv#.....",
    },
  },
  stand = {
    {
      "..#kvVVvVvvk#...", ".#eek2VVe2eee#..", ".#ek#22ek2#ke#..", ".#vv#e2ke2#vv#..", "..#F#keekk#F#...",
      "...##WWWWw##....", "....#WW#Ww#.....", "....#WW#Ww#.....", "....#Ww#ww#.....", "...#22#.#22#....",
    },
    {
      "..#kkvvvvvkk#...", ".#eekkkkkkkee#..", ".#ek#ekeke#ke#..", ".#vv#kekek#vv#..", "..#F#ekeke#F#...",
      "...##WWWWw##....", "....#WW#Ww#.....", "....#WW#Ww#.....", "....#Ww#ww#.....", "....##1#.#1##...",
    },
    {
      "...#kVVvkk#.....", "...#e2Vkkk#.....", "...#22kekk#.....", "...#e2vvke#.....", "...#kkFFk#......",
      "....#WWWw#......", "....#WWww#......", "....#WWw#.......", "....#Www#.......", "...#222w#.......",
    },
  },
}

-- EUSINE, who looks for SUICUNE.
JohtoCast.eusine = {
  head = {
    {
      "................", ".....######.....", "...##HhhhHH##...", "..#HhhhhHhhHx#..", ".#HhhHhhhHhhHx#.",
      ".#HhHhhHhhHhHx#.", ".#HHhFHhFHhFHx#.", ".#xhFFFFFFFFhx#.", "..#x#FFFFF#Fx#..", "..#d#FFFFF#Fd#..",
      "...#dFFFFFdd#...", "....##WRRW##....",
    },
    {
      "................", ".....######.....", "...##HhhhHH##...", "..#HhhhHhhHHx#..", ".#HhhhHhhhHhHx#.",
      ".#HhHhhhHhhHHx#.", ".#HHhhHhhHhHxx#.", ".#xHhHhHhHhHxx#.", "..#xHHxHHxHxx#..", "..#dxHxxHxxxd#..",
      "...##xxxxxx##...", "....##WWWW##....",
    },
    {
      "................", "....######......", "...#hhhHHH##....", "..#hhhHhhHHx#...", ".#hhHhhhHhHHx#..",
      ".#hHhhHhhHHHx#..", ".#HFhFHhHHHxx#..", "..#FFFFdxHHxx#..", "..#F#FFFddHx#...", "..#F#FFFddxx#...",
      "...#FFFFdxx#....", "....##RWWw#.....",
    },
  },
  stand = {
    {
      "..#WvVWRRWvPW#..", ".#WWvVVWWVvPWw#.", ".#WWvVVYVVvPWw#.", ".#WWvVVYVvvPWw#.", ".#Ww#vVVVvP#ww#.",
      ".#Ww#vv#vPP#ww#.", "..##.#v#vP#.##..", ".....#v#vP#.....", ".....#v#vP#.....", "....#ee##ee#....",
    },
    {
      "..#WWWWWWWWWW#..", ".#WWWWWWWWWWWw#.", ".#WWWwWWWWwWWw#.", ".#WWWwWWWWwWWw#.", ".#WWwWWWWWWwWw#.",
      ".#WwwWWwWWwwww#.", "..#wwwwwwwwww#..", "...####v#P###...", ".....#v#vP#.....", "....#ee##ee#....",
    },
    {
      "...#vWWWWw#.....", "..#vVWWWWWw#....", "..#vVWWWWWw#....", "..#vVWWWwWw#....", "..#PvFWWwWww#...",
      "...#vvWwWwww#...", "...#vvPwwww#....", "....#vP###......", "....#vP#........", "...#eee#........",
    },
  },
}

-- One of the KIMONO GIRLS of Ecruteak.
JohtoCast.kimono = {
  head = {
    {
      ".....#####......", "....#nNNNe#.....", "...R#NNNNe#R....", "..Y##nNNNe##Y...", ".#NNnnNNNNNNe#..",
      ".#NnnNNNNNNNe#..", ".#NNNNNNNNNNe#..", ".#NNFNNFNNFNe#..", ".#eF#FFFFF#Fe#..", ".#eF#FFFFF#Fe#..",
      "..#difFuFfid#...", "...##dFFFd##....",
    },
    {
      ".....#####......", "....#nNNNe#.....", "...R#NNNNe#R....", "..Y##nNNNe##Y...", ".#NnnNNNNNNNe#..",
      ".#NnNNNNNNNNe#..", ".#NNNNNNNNNee#..", ".#NNNNNNNNNee#..", ".#eNNNNNNNeee#..", ".#eeNNNNNeeee#..",
      "..#eeeeeeeee#...", "...##dFFFd##....",
    },
    {
      "....#####.......", "....#nNNe#......", "....#NNNe#R.....", "...##nNNe##.....", "..#NNnnNNNNe#...",
      ".#NNnnNNNNNe#...", ".#NNNNNNNNNe#...", ".#FFNFNNNNee#...", "..#F#FFNNNee#...", "..#F#FFdNNee#...",
      "..#uFfFddee#....", "....##dFd##.....",
    },
  },
  stand = {
    {
      "..#iWWFWWii#....", ".#iiIWWWIIij#...", ".#iII2222IIj#...", ".#IWIYYYYIWj#...", ".#Ij#2222#Ij#...",
      ".#jj#iIIj#jj#...", "..##iIIIIj##....", "...#iIWIIj#.....", "...#vVIIVv#.....", "...#WW##WW#.....",
    },
    {
      "..#iIWWWIii#....", ".#iiI222IIij#...", ".#iI22Y22IIj#...", ".#IW2YYY2IWj#...", ".#Ij#222##Ij#...",
      ".#jj#iIIj#jj#...", "..##iIIIIj##....", "...#iIWIIj#.....", "...#vVIIVv#.....", "...#WW##WW#.....",
    },
    {
      "...#WWWIi#......", "...#WiIIj#......", "...#2iIIIj#.....", "...#YiIWIj#.....", "...#2iIIIj#.....",
      "...#IFjjjj#.....", "...#iIIIj#......", "...#iIWIj#......", "...#vVIVv#......", "...#WWWW#.......",
    },
  },
}

JohtoCast.chuck = {
  head = {
    {
      ".......##.......", ".....##xa#.#....", "....#xx#aa#x#...", "...#xHxxxxaa#...",
      "..#xHFFFFxxa#...", "..#HFFFFFFFxa#..", ".#xaaaFFaaaxa#..", ".#xW#aFFa#Wxa#..",
      ".#fW#FFFF#Wfa#..", "..#dFFddFFda#...", ".#xxxxddxxxxa#..", "..#axWWWWxaa#...",
      "...#auuuuaa#....",
    },
    {
      ".......##.......", ".....##xa#.#....", "....#xx#aa#x#...", "...#xHHxxxaa#...",
      "..#xHHxxxxxaa#..", "..#xHxxxxxxaa#..", ".#xxxxxxxxxxaa#.", ".#xxxxxxxxxxaa#.",
      ".#fxxxxxxxxafd#.", "..#xaxxxxaxa#...", "..#aaxaxxaaa#...", "...#aaaaaaa#....",
      "....##uuu##.....",
    },
    {
      "................", ".....#..##......", "....#x##xa#.....", "...#FFxxxxa#....",
      "..#FFFFxxxxa#...", "..#FFFFxxxxa#...", "..#aaFFxxfxaa#..", "..#W#FFxFfxaa#..",
      "..#W#FFxdfxa#...", ".#FFFFxxaaaa#...", ".#xxxxxxaaa#....", "..#WWxaaaa#.....",
      "...#uuaaa#......",
    },
  },
  stand = {
    {
      "..##FfuuuufF##..", ".#FFFFFFFFFFfd#.", "#FFfFFFdFFFFffd#", "#Fd#FFFdFFFf#fd#",
      "#ww#fddFddff#Ff#", "#Fd#FFFdFFFd#Fd#", ".##.#kKkkkk#.##.", "...#22#KK#22#...",
      "..#222#k#2221#..", "..#w1w#.#w1w#...", "..#Fd#...#Fd#...",
    },
    {
      "..##FFFFFFFf##..", ".#FFFFFdFFFFfd#.", "#FFFFFFdFFFFffd#", "#Fd#fFFdFFff#fd#",
      "#ww#FFFdFFFf#Ff#", "#Fd#fFFdFFfd#Fd#", ".##.#kkkkkk#.##.", "...#222222211#..",
      "..#2221#2221#...", "..#w1w#.#w1w#...", "..#Fd#...#Fd#...",
    },
    {
      "....##FFff#.....", "...#FFFFFfd#....", "...#FFfFFFd#....", "...#FFfFFfd#....",
      "....#dwwFd#.....", "....#fFFfd#.....", "....#kkkkk#.....", "....#22221#.....",
      "....#22211#.....", "....#w1w1#......", "...#FFfd#.......",
    },
  },
}

JohtoCast.jasmine = {
  head = {
    {
      ".##..........##.", "#HH#...#....#HH#", ".#HH#.#x#..#HHx#", "..#HO######OHx#.",
      "..#OhhHHHHHHOx#.", ".#hhHHHHHHHHHx#.", ".#hHHxFHHFxHHx#.", ".#HHFFFFFFFFHx#.",
      ".#HfF#FFFF#FHx#.", ".#HfF#FFFF#FHx#.", ".#HxfFFFFFFfxx#.", ".#HH##fuuf##Hx#.",
    },
    {
      ".##..........##.", "#HH#........#HH#", ".#HH#.#..#.#HHx#", "..#HO######OHx#.",
      "..#OhhHHHHHHOx#.", ".#hhHHHHHHHHHx#.", ".#hHHHHHHHHHHx#.", ".#HHHHHHHHHHHx#.",
      ".#HHHHHHHHHHHx#.", ".#HHHHHHHHHHxx#.", ".#HHxHHHHxHHxx#.", ".#HHHHHHHHHHxx#.",
    },
    {
      "....##..........", "...#HH#..##.....", "....#HH##Hx#....", "...##HOHHHx##...",
      "..#hhHOHHHHHx#..", ".#hHHHHHHHHHx#..", ".#HxHxHHHHHHxx#.", "..#FFFxHHHHHx#..",
      "..#F#FFHHHHHx#..", "..#F#FFxHHHHx#..", "..#fFFfxHHHHxx#.", "...##uuxHHHHxx#.",
    },
  },
  stand = {
    {
      ".#H#WWuuWWw#Hx#.", ".#H#WOOOOWw#Hx#.", ".##WwFFFFwW##x#.", "..#WWdFFdWw#.#..",
      "...##zOzzz##....", "...#zzzzzZZ#....", "...#zzzzzzZ#....", "..#WwWWwWWww#...",
      "....#Fd#Fd#.....", "....#WW#WW#.....",
    },
    {
      ".#HHHHHHHHHxxx#.", ".#HHHHHHHHHHxx#.", ".#HHxHHHHxHHxx#.", "..#xHHHHHHHxx#..",
      "...#xHxHxHx#....", "...#zxzxzxZ#....", "...#zzzzzzZ#....", "..#WwWWwWWww#...",
      "....#Fd#Fd#.....", "....#WW#WW#.....",
    },
    {
      "....#WWwHHHxx#..", "....#WWWwHHxx#..", "...#FWWWwHHx#...", "...#FFWwwHx#....",
      "....#zzzZ##.....", "....#zzzzZ#.....", "...#zzzzzZ#.....", "...#WwWwWw#.....",
      ".....#FFd#......", "....#WWW#.......",
    },
  },
}

JohtoCast.ampharos = {
  still = {
    "......####......", ".....#RRRr#.....", "...#.#####.#....", "..#Y##YCYY##y#..",
    "..#k#YCCYYy#k#..", "..#Y#YYYYYy#y#..", "...##k#YY#k#....", "....#Y#YY#y#....",
    "....#RYyyYr#....", "....#yYYYYy#....", "...#kkYYyykk#...", "...#YYWWWWyy#...",
    "..#YYWWWWWwyy#..", "..#Y#WWWWWw#y#..", "..#Y#WWWWWw#y#..", "..##YWWWWwyy##..",
    "...#YYWWwyyy##..", "...#YYyyYYyy#k#.", "...#YY#.#Yy##Rr#", "...####.####.##.",
  },
}

JohtoCast.miltank = {
  still = {
    "..#..........#..", ".#Y#.######.#y#.", ".#Y##kkkkkk##y#.", "..##kkkkkkkk##..",
    "#ii#kiFkkFik#ii#", ".##iiiiiiiiI##..", "...#i#iiii#I#...", "...#iFFFFFFI#...",
    "..#iFduFFudFI#..", "..##iFFuuFFI##..", ".#kkIIIIIIIIkk#.", ".#kiFFFFFFFFik#.",
    "#iiFFiFFFFiFFIi#", "#kkFFFFFFFFFFkk#", "#kkFFiFFFFiFFkk#", ".##IFFFFFFFFI##.",
    "..#iiIFFFFIII#..", "..#iiI####iII#..", "..#kkk#..#kkk#..", "..####....####..",
  },
}

JohtoCast.pryce = {
  head = {
    {
      "......##.#......", ".....#WW#W##....", "....#WwWWWWW#...", "...#WWWWWwWWW#..",
      "..#WwWwwWWwWW#..", "..#wFFFFFFFwW##.", ".#WFFFFFFFFFwW#.", ".#WWWwFFwWWfWw#.",
      ".#wF#FFFF#FfwW#.", "..#F#FFFF#Ff#w#.", "..#dFFddFFfd##..", "..##fduudfd##...",
    },
    {
      "......##.#......", ".....#WW#W##....", "....#WWWWWWW#...", "...#WWWWWWWWW#..",
      "..#WWwWWWWwWW#..", "..#WWWWwWWWWW##.", ".#WWwWWWWWwWWW#.", ".#wWWWwWWwWWww#.",
      ".#wwWwWWWWwWww#.", "..#dwwWwWwwwd#..", "..#fdwwwwwwdf#..", "..##ddwwwwdd##..",
    },
    {
      "................", ".....###.##.....", "....#WWW#WW#....", "...#WwWWWWWW#...",
      "...#FFwWWWWWW#..", "..#FFFFwWWWWW##.", "..#FFFFFwWWWWW#.", "..#WWWFFwwWWww#.",
      "..#F#FFfFfwWw#..", ".#FF#FFffdww#...", ".#fFFFffdd##....", "..#duuffd##.....",
    },
  },
  stand = {
    {
      "..#Tq#dddd#qT#..", ".#TqqWwuuWWqqT#.", ".#TqQWWquwWQqT#.", ".#qqQWwqqWWQqq#.",
      ".#fF#wWqTwW#Ff#.", ".##d#WWqqwWQ##..", ".#w##wWqqWWQ#...", ".#w#QqqqTqqq#...",
      ".#w##QqQQqQ#....", ".#w#.#bb#bb#....", "..#..##j##j#....",
    },
    {
      "..#TqqwwwwqqT#..", ".#TqqqWWWWqqqT#.", ".#TqQqqqqqqQqT#.", ".#qqQqqqqqqQqq#.",
      ".#fF#qqqqqq#Ff#.", "..##QqqqTqqQ#w#.", "...#QqqqTqqQ#w#.", "...#QqqqqqqQ#w#.",
      "....#QqQQqQ##w#.", "....#bb#bb#.#w#.", "....#j##j##..#..",
    },
    {
      "....#qwWqqT#....", "....#qwWqqT#....", "....#wWqTqq#....", "...#dwWqTqq#....",
      "..#fFfqqTqq#....", "..#dF#Wqqqq#....", "..#w##Wqqqq#....", "..#w#Qqqqqq#....",
      "..#w#Qqqqqq#....", "..#w#.#bbb#.....", "...#..##j##.....",
    },
  },
}

JohtoCast.ariana = {
  head = {
    {
      ".....######.....", "....#4433R3#....", "...#4433333R#...", "#.#433333333#.#.",
      "3##333323333##3#", "33333F3F3F3323##", ".#23FFFFFFFF32#.", "..#F2FFFF2FF#...",
      ".##F#FFFF#Fd##..", "#3#fFFFFFFfd#3#.", "#2##FFIIFfd##2#.", ".#..##duud##.#..",
    },
    {
      ".....######.....", "....#4433R3#....", "...#4433333R#...", ".##433333333#.#.",
      "#333333333333#3#", "3233332332333323", "#2333333333332#2", ".#233323323332#.",
      ".##2333333332##.", "#3#d23333332d#3#", "#2##d222222d##2#", ".#..##dddd##.#..",
    },
    {
      "................", "....######......", "...#4433R3##....", "..#443333333###.",
      "..#3333333333333", "..#3F3F33333323#", "..#FFFFF333232#.", "..#F2FFF3Ff33#..",
      "..#F#FFfFfd33#..", "..#FFFFfdd##33#.", "..#IFFfdd#.#23#.", "...##uud#...##..",
    },
  },
  stand = {
    {
      "...#WWddddWW#...", "..#WWWWffWWWw#..", ".#wWRrWWWWWWww#.", ".#k#RRWWWWWw#k#.",
      ".#K#rRWWWWWw#K#.", ".#K##kkYYkk##K#.", ".#k##WWWWWWw#k#.", "..#f#WWWWWWw#f#.",
      "...#WWWwWWWww#..", "....#Fd##Fd#....", "....#Kk##Kk#....", "....#Kk##Kk#....",
      "....###..###....",
    },
    {
      "...#WWddddWW#...", "..#WWWWWWWWWw#..", ".#wWWWWWWWWWww#.", ".#k#WWWWWWWw#k#.",
      ".#K#wWWWWWWw#K#.", ".#K##kkkkkk##K#.", ".#k##WWWWWWw#k#.", "..#f#WWWWWWw#f#.",
      "...#WWWwWWWww#..", "....#Fd##Fd#....", "....#Kk##Kk#....", "....#Kk##Kk#....",
      "....###..###....",
    },
    {
      "....#WdddW#.....", "....#WWWWw#.....", "....#WWWWw#.....", "....#WkKkw#.....",
      "....#WkKkw#.....", "....#kkKkk#.....", "....#WkKkW#.....", "....#WfFWw#.....",
      "...#WWWWWww#....", ".....#FFd#......", ".....#KKk#......", ".....#KKk#......",
      "....#####.......",
    },
  },
}

JohtoCast.petrel = {
  head = {
    {
      ".....######.....", "...##VVvvvv#....", "..#VVvvvvvvv#...", "..#VvvvPvvvvP#..",
      ".#VvvPPFPPvvP#..", ".#vPFFFFFFPvP#..", ".#PFPPFFPPFPP#..", "..#FW#FF#WFf#...",
      "..#FF#FF#Ffd#...", "..#fFFffFFfd#...", "..#duWWWWudd#...", "...#dfPPfd##....",
    },
    {
      ".....######.....", "...##VVvvvv#....", "..#VVvvvvvvv#...", "..#VvvvvvvvvP#..",
      ".#VvvvvvvvvvP#..", ".#vvvvvvvvvvP#..", ".#vvvPvvPvvPP#..", ".#PvvvvvvvvPP#..",
      "..#PPvPvPvPP#...", "..#dPPPPPPPd#...", "..#ddffffddd#...", "...##dddddd#....",
    },
    {
      "................", "....######......", "...#VVvvvv##....", "..#VvvvvvvvP#...",
      "..#PvvvvvvvvP#..", "..#FFPPvvvvvP#..", "..#FFFFPFvvPP#..", "..#W#FFFFdvPP#..",
      "..#F#FFffdPP#...", ".#FFFFFfddP#....", "..#WufFfdd#.....", "...#PPdd##......",
    },
  },
  stand = {
    {
      "...#Ww#dd#wW#...", "..#kWWw##wWWk#..", ".#KkkWWKKWWkkk#.", ".#Kk#KrrrrKk#k#.",
      ".#Kk#KrkkrKk#k#.", ".#kk#KrrrkKk#k#.", "..#kkKrkrrKkkk#.", "..#WW#wYYw#WW#..",
      "...##KKkkKk##...", "....#Kk##Kk#....", "....#Kk##Kk#....", "...#WWw##WWw#...",
      "...####..####...",
    },
    {
      "...#WWWwwWWW#...", "..#kWWWWWWWWk#..", ".#KkkWWWWWWkkk#.", ".#Kk#KKKKKKk#k#.",
      ".#Kk#KKKKKKk#k#.", ".#kk#KKKKKKk#k#.", "..#kkKKKKKKkkk#.", "..#WW#wwww#WW#..",
      "...##KKkkKk##...", "....#Kk##Kk#....", "....#Kk##Kk#....", "...#WWw##WWw#...",
      "...####..####...",
    },
    {
      "....#WwwWw#.....", "....#kKKkk#.....", "....#kKKkk#.....", "....#KKkKk#.....",
      "....#KKkKk#.....", "....#KkKkk#.....", "....#KWWkk#.....", "....#wWWww#.....",
      "....#KKkkk#.....", ".....#KKk#......", ".....#KKk#......", "....#WWWw#......",
      "....#####.......",
    },
  },
}

JohtoCast.redGyarados = {
  wide = true,
  still = {
    "............#.......#...........", "...........#Y#..#..#Y#..........",
    "...........#YY##Y##YY#..........", "............#YY#Y#YY#...........",
    "..........###33#3#33###.........", ".........#4433333333333##.......",
    "........#443333333333322#.......", "...##..#44333333333333322#..##..",
    "..#WW#.#4333333333333332#.#WW#..", "..#WwW##22333333333322r##WwW#...",
    "...#wW#W#2233333333r2#W#Ww#.....", "....##3#WW#23333332#WW#3##......",
    "....#43##W#23333332#W##32#......", "....#433#2#33333333#2#332#......",
    "....#4433333333333333332r#......", "...#YY#u##33333333##u#YYr#......",
    "..#Y##.#uW#uuuuuu#Wu#.##Y#......", "...#...#uWuuuuuuuuWu#...#.......",
    ".......#uuu1uuuu1uuu#....##.....", ".......#ruuWuuuuWuur#...#Y3#....",
    "........#rW#uuuu#Wr#...#Y332#...", "......###2rrrrrrrr2#..#4332#....",
    "....##443#YYYYYYYY#3##4332#.....", "...#4433#CYYYYYYYYy#33332#......",
    "..#44333#yyyyyyyyyy#3332#.......", "..#c333#CYYYYYYYYYYy#32#c#......",
    ".#cWc3#CYYYYYYYYYYYYy#cWWc#.....", "#cWWWcccWWccccccccWWccWWWWc#....",
    ".##ccWWWWWWWccWWWWWWWWWcc##.....", "...##qqccccccccccccccqq##.......",
    ".....##qqqqqqqqqqqqqq##.........", ".......##############...........",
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

JohtoCast.dragonite = {
  wide = true,
  still = {
    "..........#......#..............", "..........#O#...#O#.............",
    "...........#O###O#..............", "..........##YYYYYY##............",
    ".........#CYYYYYYYYy#...........", ".........#YYYYYYYYYy#...........",
    "........#YW#YYYYW#YYy#..........", "..##....#Y##YYYY##YYy#....##....",
    ".#MM##..#YYYYYYYYYYYy#..##MM#...", "#MLMMM#.#YYy#YY#YYYyy#.#MMMLM#..",
    "#MLLMMM##YYYYYYYYYyy##MMMLLMM#..", "#MMLLMMM##CCCCCCCyy##MMMLLMM#...",
    ".#MMLLMMM##YYYYYYy##MMMLLMM#....", ".#mMMLMMM#YYCCCCYYy#MMLLMMm#....",
    "..#mMMMM#YYCWCCCCYYy#MMMMm#.....", "...#mmM#YYCCCCCCCCYYy#Mmm#......",
    "....###YYYyyyyyyyyYYYy###.......", "...#YYYYYCCCCCCCCCCYYYYy#.......",
    "...#WYYyYyyyyyyyyyyYyYYW#.......", "....###YYCCCCCCCCCCYYy##........",
    ".......#YCCCCCCCCCCYy#..........", "......#YYyyyyyyyyyyYYy#...##....",
    ".....#YYYCCCCCCCCCCYYYy#.#Yy#...", ".....#YYYYyyyyyyyyYYYYy##YYy#...",
    ".....#YYYYYy####yYYYYYyYYYy#....", ".....#yYYYy#....#YYYYyyYYy#.....",
    "......#YYYy#....#YYYy###y#......", ".....#WYWYW#....#WYWYW#.........",
    "......######.....######.........",
  },
}

JohtoCast.archer = {
  head = {
    {
      ".....######.....", "...##ccccTT#....", "..#ccTTTTTTq#...", "..#cTTTTTTTTq#..",
      ".#cTTTqTTqTTq#..", ".#TTqFFqFFqTq#..", ".#TqFFFFFFFqq#..", "..#F##FF##Ff#...",
      "..#FN#FF#NFf#...", "..#fFFffFFfd#...", "..#dfFuuFfdd#...", "...#dfffdd##....",
    },
    {
      ".....######.....", "...##ccccTT#....", "..#ccTTTTTTq#...", "..#cTTTTTTTTq#..",
      ".#cTTTTTTTTTq#..", ".#TTTTTTTTTTq#..", ".#TTTqTTqTTqq#..", ".#qTTTTTTTTqq#..",
      "..#qqTqTqTqq#...", "..#dqqqqqqqd#...", "..#ddffffddd#...", "...##dddddd#....",
    },
    {
      "................", "....######......", "...#ccTTTT##....", "..#cTTTTTTTq#...",
      "..#qTTTTTTTTq#..", "..#FFqqTTTTTq#..", "..#FFFFqFTTqq#..", "..#N#FFFFdTqq#..",
      "..#F#FFffdqq#...", ".#FFFFFfddq#....", "..#uffFfdd#.....", "...#ffdd##......",
    },
  },
  stand = {
    {
      "...#WWw##wWW#...", "..#WWWWwwWWWw#..", ".#WWWWWWWWWWww#.", ".#WW#RRRWWWw#w#.",
      ".#WW#RWRwWWw#w#.", ".#Ww#RRwwWWw#w#.", "..#kkRwRwWwkk#..", "..#kk#kYYk#kk#..",
      "...##WWWwWw##...", "....#WWw#Ww#....", "....#Kk##Kk#....", "...#Kkk##Kkk#...",
      "...####..####...",
    },
    {
      "...#WWWwwWWW#...", "..#WWWWWWWWWw#..", ".#WWWWWWWWWWww#.", ".#WW#WWWWWWw#w#.",
      ".#WW#WWWWWWw#w#.", ".#Ww#WWWWWWw#w#.", "..#kkWWWWWwkk#..", "..#kk#kkkk#kk#..",
      "...##WWWwWw##...", "....#WWw#Ww#....", "....#Kk##Kk#....", "...#Kkk##Kkk#...",
      "...####..####...",
    },
    {
      "....#WwwWw#.....", "....#WWWww#.....", "....#WWWww#.....", "....#WwWWw#.....",
      "....#WwWWw#.....", "....#WwWww#.....", "....#Wkkww#.....", "....#kkkkk#.....",
      "....#WWWww#.....", ".....#WWw#......", ".....#KKk#......", "....#KKkk#......",
      "....#####.......",
    },
  },
}

JohtoCast.proton = {
  head = {
    {
      ".....######.....", "...##KKkkkk#....", "..#KKkkkkkke#...", "..#Kkk333kkke#..",
      "..#Kkk3k3kkke#..", ".##eeeeeeeeee##.", "#KkkkkkkkkkkkkK#", ".##ZtFFFFtZZ##..",
      "..#Z##FF##Ft#...", "..#ZG#FF#GFt#...", "..#fFFffFFfd#...", "..#dr#WW#rdd#...",
      "...#dfuufd##....",
    },
    {
      ".....######.....", "...##KKkkkk#....", "..#KKkkkkkke#...", "..#Kkkkkkkkke#..",
      "..#Kkkkkkkkke#..", ".##eeeeeeeeee##.", ".#kkkkkkkkkkkk#.", "..#ZZZZZZZZt#...",
      "..#ZZZZZZZZt#...", "..#ZtZZtZZtt#...", "..#dttttttdd#...", "..#ddffffddd#...",
      "...##dddddd#....",
    },
    {
      "................", "....######......", "...#KKkkkk##....", "..#Kkkkkkkke#...",
      "..#3kkkkkkkke#..", ".#eeeeeeeeeee#..", "#Kkkkkkkkkkk#...", ".##FFFtZZZZt#...",
      "..#G#FFfZZZt#...", "..#F#FFffdtt#...", ".#FFFFFfddt#....", "..#Wrffdd#......",
      "...#ffdd##......",
    },
  },
  stand = {
    {
      "...#Kk#dd#kk#...", "..#Kkkkeekkkk#..", ".#Kkkkkkkkkkk##.", ".#Kk#k333kkk#k#.",
      ".#Kk#k3k3kkk#k#.", ".#kk#k33kkkk#k#.", "..#WW3k3kkWW#...", "..#WW#wYYw#WW#..",
      "...##KKkkKk##...", "....#Kk##Kk#....", "....#WW##WW#....", "...#WWw##WWw#...",
      "...####..####...",
    },
    {
      "...#KkkkkkKk#...", "..#Kkkkkkkkkk#..", ".#Kkkkkkkkkkk##.", ".#Kk#kkkkkkk#k#.",
      ".#Kk#kkkkkkk#k#.", ".#kk#kkkkkkk#k#.", "..#WWkkkkkWW#...", "..#WW#wwww#WW#..",
      "...##KKkkKk##...", "....#Kk##Kk#....", "....#WW##WW#....", "...#WWw##WWw#...",
      "...####..####...",
    },
    {
      "....#KkkKk#.....", "....#kKKkk#.....", "....#kKKkk#.....", "....#KKkKk#.....",
      "....#KKkKk#.....", "....#KkKkk#.....", "....#KWWkk#.....", "....#wWWww#.....",
      "....#KKkkk#.....", ".....#KKk#......", ".....#WWw#......", "....#WWWw#......",
      "....#####.......",
    },
  },
}

JohtoCast.clair = {
  head = {
    {
      ".....##..#......", "...##cc##c#.#...", "..#cccccccc#T#..", ".#ccTcccTccT#TT#",
      ".#cTcTccTcTTqTT#", ".#TcTFTcTFTTq#T#", "..#TqqFqqfTq##..", "..#TFNFFNfTq#...",
      "..#q#NFF#fqY#...", "..##FFFFFdq#....", "...#fFrrfd##....", "....#dffd#......",
    },
    {
      ".....##..#......", "...##cc##c##....", "..#cccccccc##...", ".#ccccTTccTT##..",
      ".#cccTYYTTTTq#..", ".#ccTcTTcTTTq#..", ".#TcTcTTcTTqq#..", "..#TcTTTcTqq#...",
      "..#qTcTTcTqq#...", "...#qTTTTqq#....", "....#qTTqq#.....", "....#dqqd#......",
    },
    {
      "................", "....######......", "...#ccccccY#cT#.", "..#ccccccTTY#cT#",
      "..#cTccTcTTq#TT#", ".#TTFTccTTTq#Tq#", ".#F##FTTTTqq##..", "..FN#FqTfTq#....",
      "..F##FfqfTq#....", ".#FFFFfddq#.....", "..#rffdqYq#.....", "...#ffd###......",
    },
  },
  stand = {
    {
      "...#Y#Ff#Y#.....", "..#kk#TTT#kk#...", ".#kkTcTTTTTkk#..", ".#kTTcTTTqTTk#..",
      ".#e#TcTTTq#Te#..", ".#e#eTYYTe#ee#..", ".#eFFTTTTqFFe#..", ".#e##cTTTq##e#..",
      ".#e1#TT#Tq#1e#..", ".#e1#Ff#Ff#1e#..", ".#e##cT#cT##e#..", "..##cTq##cTq##..",
      "...####..####...",
    },
    {
      "...#Y#ff#Y#.....", "..#kkkkkkkkk#...", ".#kkkkkkkkkee#..", ".#kkkekkkekee#..",
      ".#kkkekkkekee#..", ".#kkkekkkekee#..", ".#kkekkkkekee#..", ".#kkekkkkekee#..",
      ".#kkekkkkekee#..", ".#kkekkkkekee#..", ".##eekkkkeee##..", "..#1#e##e#11#...",
      "...####..####...",
    },
    {
      "....#YFf#k#.....", "....#TTTkkk#....", "....#TcTkkke#...", "....#TcTTkke#...",
      "....#TTqTkke#...", "....#YYFFkke#...", "....#TTFfkkee#..", "....#TTTkkkee#..",
      "....#cTTkkkee#..", ".....#Ffkkkke#..", ".....#cT#1kee#..", "....#ccT##1##...",
      "....#####.##....",
    },
  },
  step = {
    {
      "...#Y#Ff#Y#.....", "..#kk#TTT#kk#...", ".#kkTcTTTTTkk#..", ".#kTTcTTTqTTk#..",
      ".#e#TcTTTq#Te#..", ".#e#eTYYTe#ee#..", ".#eFFTTTTqFFe#..", ".#e##cTTTq##e#..",
      ".#e1#TT#Tq#1e#..", ".#e1#Ff#cT#1e#..", ".#e##cT####e#...", "..##cTq#.##.....",
      "...####.........",
    },
    {
      "...#Y#ff#Y#.....", "..#kkkkkkkkk#...", ".#kkkkkkkkkee#..", ".#kkkekkkekee#..",
      ".#kkkekkkekee#..", ".#kkkekkkekee#..", ".#kkekkkkekee#..", ".#kkekkkkekee#..",
      ".#kkekkkkekee#..", ".#kkekkkkekee#..", ".##ekekkkeee##..", "..#1##e##ee#....",
      "....#######.....",
    },
    {
      "....#YFf#k#.....", "....#TTTkkk#....", "....#TcTkkke#...", "....#TcTTkke#...",
      "....#TTqTkke#...", "....#YYFFkke#...", "....#TTFfkkee#..", "....#TTTkkkee#..",
      "....#cTTkkkee#..", "....#FfFfkkke#..", "...#cT##cTkee#..", "..#ccT##cT#1#...",
      "..####.####.....",
    },
    {
      "....#YFf#k#.....", "....#TTTkkk#....", "....#TcTkkke#...", "....#TcTTkke#...",
      "....#TTqTkke#...", "....#YYFFkke#...", "....#TTFfkkee#..", "....#TTTkkkee#..",
      "....#cTTkkkee#..", ".....#Fckkkke#..", ".....#FcT#kke#..", "....##ccT#11#...",
      "....########....",
    },
  },
}

JohtoCast.dragonMaster = {
  head = {
    {
      ".....######.....", "...##WWWWww#....", "..#WWFFFFwwg#...", "..#WFFFFFFfg#...",
      ".#WWFFFFFFfwg#..", ".#WWgWFFWgfwg#..", ".#Ww##FF##dwg#..", "..#wFFFFFfdg#...",
      "..#WWWffWWwg#...", "..#WWWWWWWwg#...", "...#WWrrWwg#....", "...#WWWWWwg#....",
    },
    {
      ".....######.....", "...##WWWWww#....", "..#WWWWWWwwg#...", "..#WWWWWWwwg#...",
      ".#WWWWWWWwwwg#..", ".#WWWWWWWwwwg#..", ".#WWWwWWwWwwg#..", "..#WwWWWwWwg#...",
      "..#WwWWwwWwg#...", "..#wwWWwwwgg#...", "...#wwwwwgg#....", "....#gwwgg#.....",
    },
    {
      "................", "....######......", "...#WFFWWw##....", "..#FFFFFWWww#...",
      "..#FFFFFWWwwg#..", ".#WgFFfWWWwwg#..", ".#F##FfdWWwwg#..", ".FFFFFfdwWwg#...",
      ".#WWWffwWWwg#...", ".#WWWWWWwwg#....", "..#rWWWwwg#.....", "..#WWWwg##......",
    },
  },
  stand = {
    {
      "...#CWWWWwC#....", "..#PvWWWwvPp#...", ".#PvvWWwwvvPp#..", ".#PvPCWwCPvPp#..",
      ".#PP#vCCvP#Pp#..", ".#PP#vvvvP#Pp#..", ".#pFf#vvP#Ffp#..", "..##PvvvPPp##...",
      "...#PvvvPPp#....", "...#PvvPPPp#....", "...#CvvCPPC#....", "...#uu###uu#....",
      "...####.####....",
    },
    {
      "...#CPPPPPC#....", "..#PvvvvvPPp#...", ".#PvvvvvvPPPp#..", ".#PvvCCCCPPPp#..",
      ".#PvvvvvvPPPp#..", ".#PPvvvvvPPPp#..", ".#pPvvvvPPPpp#..", "..#PvvvvPPPp#...",
      "...#PvvvPPp#....", "...#PvvPPPp#....", "...#CCvCPCC#....", "...#uu###uu#....",
      "...####.####....",
    },
    {
      "....#CWWwC#.....", "....#vWwPPp#....", "....#vWwPPp#....", "....#vvPPPp#....",
      "....#vvPPPp#....", "....#vPPPpp#....", "....#FfPPpp#....", "....#vvPPPp#....",
      "....#vvPPPp#....", "....#vvPPPp#....", "....#CCPCCC#....", ".....#uuuu#.....",
      ".....######.....",
    },
  },
}

JohtoCast.dratini = {
  still = {
    "................", "....##..........", "...#WW#.##......", "..#WWcW#cc#.....",
    ".#ccccccW#......", ".#cN#ccTT#......", "#WWccccTT#......", "#WWWWcTT#..##...",
    ".##WWcT#..#cT#..", "...#WcT#.#cTT#..", "...#WcTT#cTq#...", "...#wWcTTTTq#.T.",
    "....#wWWccq#.#N#", "....#gwWWcTTTTq#", ".....##wwWccTq#.", ".......######...",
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

return JohtoCast
