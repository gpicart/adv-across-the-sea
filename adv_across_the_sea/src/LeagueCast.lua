-- The ELITE FOUR and LANCE on the map, and an ABRA.  WILL and KAREN are redrawn
-- by hand a pixel at a time after HeartGold and SoulSilver's own, like the
-- LEADERS of src/JohtoLeaders.lua; KOGA, BRUNO and LANCE are FireRed's.  No
-- file of a game is here.  What the fields are is written in src/JohtoCast.lua,
-- which has them too.
local LeagueCast = {}

LeagueCast.will = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, s = { 57, 57, 74 }, b = { 82, 24, 49 }, S = { 90, 90, 107 }, d = { 140, 74, 74 },
    p = { 82, 49, 132 }, f = { 165, 41, 82 }, y = { 206, 148, 41 }, r = { 214, 66, 115 }, P = { 148, 107, 189 },
    h = { 189, 148, 222 }, k = { 222, 148, 115 }, m = { 206, 206, 222 }, n = { 255, 214, 181 },
    o = { 255, 255, 255 },
  },
  head = {
    {
      "......ppppp......", "....ppPPPPPpp....", "...pPPhhPPpPPp...", "..#PPhhPPPPpPP#..", ".pPPhPPPPPPPPpPp.",
      "#PPhPPPPPPpPPPPP#", "#pPPpPpPPPPppPpP#", "#p#PPpPppnppPP#p#", ".#PPpPpnnnnpPP#..", ".pP####nnn####Pp.",
      "#PP##oo#n#oo##PP#", "#Pp##om###mo##pP#", "#P#dk###n###kd#P#", "##.#dknnnnnkd#.##", "...###dkkkd###...",
    },
    {
      "......pppp.......", "....ppPPPPppp....", "...pPPhhPPPpPp...", "..#PPhhPPPPPPPP#.", ".#PPhhPPPPPPPPPP#",
      ".#PPhPPPPPPPPPPP#", "#pPPPPPPPPPPPPPp#", "#ppPPPPPPPPPPPpp#", "#ppPPPPPPPPPPPpp#", "sppppPPPPPPPpppps",
      ".#ppppppppppppp#.", "sp#ppppppppppp#ps", "sp##ppppppppp##ps", "##.s#ppppppp#s.##", "...#y##ppp##y#...",
    },
    {
      ".....ppppp......", "...ppPPPPPpp....", ".##pPPhhPPPPP#..", "pPPPpPPhPPPPPP#.", "#PPPPPpPPPPPPP#.",
      "#PPPPPPPPPPPPPP#", ".pPPPPPPPPPPPPP#", ".#PPpPPPPPPPPPp#", ".dpPPpPpPPPPpp#.", ".dnpPpPPP#Ppppp#",
      ".dn####PP#ppppp#", ".##om##PPP#ppp#.", ".##mo##pPP#ppp#.", ".kn##nkpPP#pp#..", "..dnnkk#pP#p#...",
      "...dddkd#Pp.....",
    },
  },
  stand = {
    {
      "..#ry##ooo##yr#..", ".#rfySmoooSSSfr#.", "dkbf#SSyoySS#fbkd", "dkkb#SSmomSS#bkkd", ".dd#SSyypyySS#dd.",
      "...#bbfyyyfbb#...", "...##frb#brf##...", "...#ss#...#ss#...", "....##.....##....",
    },
    {
      ".#ryfsss#sssfyr#.", "dkbf#sSSSSSs#fbkd", "dkkb#SSSSSSS#bkkd", ".dd##SSSsSSS##dd.", "...#f#SS#SS#f#...",
      "...##frb#brf##...", "...#ss#...#ss#...", "....##.....##....",
    },
    {
      ".....#rSS##...", ".....SoyrS#...", "....#mSyrfS#..", "....#Synn#S#..", "....#yykk#SS#.", ".....#f##b###.",
      ".....#sSSs#...", "......####....",
    },
  },
}

LeagueCast.karen = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 49, 57, 99 }, b = { 57, 90, 140 }, c = { 132, 74, 66 }, d = { 206, 132, 33 },
    D = { 99, 140, 198 }, f = { 247, 181, 41 }, g = { 222, 148, 115 }, h = { 255, 222, 82 }, i = { 132, 173, 222 },
    k = { 189, 222, 247 }, l = { 255, 214, 181 }, w = { 198, 206, 222 }, o = { 255, 255, 255 },
  },
  head = {
    {
      ".....bbb.bbb.....", "....biikbiiib....", "...bikiiDiikib...", "..bikbbiiibbiib..", "..bibiiiDiiibib..",
      ".bDbkkiiiiikbDb..", ".b#kkkkiiikkk#bb.", ".#iikbbiiibbkii#.", ".#iibDDbibDDbii#.", "biiibgllbllgbiiib",
      "biibglllllllgbiib", "bDibgaallaagbbDib", "bDDbgoalllaogbDDb", ".#Dbglalllalgbb#.", ".#DDglllllllgDD#.",
    },
    {
      "...bDD...Dbb.....", "..bikiD.Diikib...", ".bDkiiiDiiiikDb..", ".bkkiiiDiiiikkb..", "bDkkkiiiiiikkkDb.",
      "bkkkkkiiiikkkkkb.", "bDkkkkkkkkkkkkkDb", "bDikkkkkkkkkkkiDb", "biiiikkkkkkkiiiib", "#iiiiiiiiiiiiiii#",
      "#iDiiiiiiiiiiiDi#", "#iDDbiiiiiiiibDD#", ".#DDbDiiiiiiDbD#.", ".#DbDDDiiiDDDbD#.",
    },
    {
      "....bbb..bbbb....", "...bDiibbDDDDb...", "...DiiiDDDDbbbD..", "..biiDDDiiiikbb..", "..bDbDiiiiikkkkb.",
      "..bDbbiikkiikkiib", "...bgbkkkkDiikii#", "....clgbkkiDiiiD#", "...glllbiiiiDiii#", "..#laalbiiibiiD#.",
      "..#loagcbiiibDDDb", "...claklbiiD#DDDb", "...lllllbDDD#DDii", "...glllbiDD#DDii#",
    },
  },
  stand = {
    {
      "#DDDcglllllgcDDD#", "##D#g#cgggc#g#D##", ".##ghfgcccgfhg##.", "cllg#hhfgfhh#gllc", "cggc#hhhfhhh#cggc",
      ".cc#ffhffffff#cc.", "...#ooowwwooo#...", "...#wooaaaoow#...", "....#hd#.#hd#....", ".....##...##.....",
    },
    {
      "bDDDbDDDDDDDbDDDb", "bbD#bbiDDDiDb#Dbb", ".##ghbiiiiibhg##.", "cllg#fbiDbib#gllc", "cggc#hbDbDbh#cggc",
      ".cc##ffbbbff##cc.", "...#ooooooooo#...", "...#woo###oow#...", "....#hd#.#hd#....", ".....##...##.....",
    },
    {
      "...clbiiDD#DDDD#.", "....ccbbi#DDDD#..", ".....#gfhg#DD#...", "....#hfcgg#DD#...", "....#hhcgcD#DD#..",
      "....#ho#ll#f#bb#.", ".....#o#gg#o#....", ".....#ooo#o#.....", "......#hhd#......", ".......###.......",
    },
  },
}

LeagueCast.koga = { lent = "OBJ_EVENT_GFX_KOGA", from = "kanto" }
LeagueCast.bruno = { lent = "OBJ_EVENT_GFX_BRUNO", from = "kanto" }
LeagueCast.lance = { lent = "OBJ_EVENT_GFX_LANCE", from = "kanto", strides = true }

LeagueCast.abra = {
  colors = {
    Y = { 247, 214, 90 }, y = { 206, 156, 57 }, B = { 173, 115, 66 }, b = { 123, 74, 57 }, ["#"] = { 0, 0, 0 },
    W = { 255, 247, 214 },
  },
  still = {
    "...##......##...", "..#Yy#....#Yy#..", "..#YYy####Yyy#..", "...#YYYYYYYy#...", "..#YYYYYYYYYy#..",
    "..#Y##YYYY##y#..", "..#YYYYYYYYYy#..", "...#yYYYYYYy#...", "..###yyyyyy###..", ".#YY#BWBBWB#YY#.",
    ".#Yy#BBBBBB#Yy#.", "..##YBBBBBBY##..", ".#YYYyBBBByYYY#.", ".#YYYy#bb#yYYy#.", "..####....####..",
  },
}

return LeagueCast
