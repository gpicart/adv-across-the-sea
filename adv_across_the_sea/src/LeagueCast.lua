-- The ELITE FOUR and LANCE on the map, redrawn by hand a pixel at a time after
-- HeartGold and SoulSilver's own, like the LEADERS of src/JohtoLeaders.lua; and
-- an ABRA.  No file of a game is here.  What the fields are is written in
-- src/JohtoCast.lua, which has them too.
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

LeagueCast.koga = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 41, 41, 57 }, b = { 74, 74, 99 }, c = { 33, 74, 90 }, p = { 99, 74, 165 },
    e = { 140, 74, 66 }, q = { 156, 41, 57 }, g = { 57, 107, 115 }, H = { 90, 148, 156 }, h = { 132, 189, 189 },
    r = { 231, 74, 74 }, l = { 222, 148, 115 }, m = { 198, 189, 222 }, n = { 255, 214, 181 }, o = { 255, 255, 255 },
  },
  head = {
    {
      "......c#..c#.........", "......cH#.cH#c.......", "......cHHccHHHc#.....", "....cccHHcHHHH#Hc....",
      "....cHHchhHHHHHHc....", "....#HHhhHHHHHHHg#...", ".....#HhHHHHHHHHH#...", "....ccHHHHHHHHHHHcc..",
      "....#hHHHHHHHHHHHh#..", "....#HhhHHHhHHHhhH#..", "....e#HhhnnHnHnhH#e..", "....elhHnnnnnnnHhle..",
      "....elHccnnnnnccHle..", ".....#lloannnaoll#...", "......#lo#nnn#ol#....", ".....q#lnnnnnnnl#....",
    },
    {
      ".......#c..#c........", ".....c#Hc.#Hc........", "...#cHHHccHHc........", "..cH#hHHHcHHHccc.....",
      "..cHHhhHHHHHHcHHc....", ".#HHhhHHHHHHHHHH#....", ".#HHhHHHHHHHHHH#.....", "ccHHHHHHHHHHHHHcc....",
      "#HHHHHHHHHHHHHHH#....", "#HHHHHHHHHHHHHHH#....", "e#HHHHHHHHHHHHH#e....", "elgHHHHHHHHHHHgle....",
      "elccggHHHHHggccle....", ".#cgggggggggggc#.....", "..#ggggggggggg#......", "..#cgggggggggc#......",
    },
    {
      ".........#c..#c...", ".......c#Hc.#Hc...", ".....#cHHHccHHc...", "....cH#HHHcHHHgccc", "....cHHhhHHHHHcHHc",
      "...#HHhhHHHHHHHHH#", "...#HHhHHHHHHHHH#.", "..cHHHHHHHHHHHHHc.", "..ccHnnHHHHHHHHHH#", "...#nnnHhhhHHHHHH#",
      "...ennnnHhHHHHHHg#", "...ennccnhHHHHHgg#", "...encoanhcHggggg#", "...en#oahllegggg#.", "...lnnnnlllegccc..",
      "....ennllleccc....",
    },
  },
  stand = {
    {
      "..qrr#a#llnlnll#a....", ".qrrr#b##ellle##b#...", "qrrr#bp#arrqrra#pb#..", "qqrel#aaabrrrbaaa#le.",
      "..qell#abbmbmbba#lle.", "....ee##pbbmbbp##ee..", "......#bbpppppbb#....", "......#pp#a.a#pp#....",
      ".......##.....##.....",
    },
    {
      "..#a##gcgcg##a.......", ".#b#a#rrrqqqq#.......", "#bpaabaqqqrrrqqq.....", "el#aabbbarrqqrrrrq...",
      "ell#abbbbrrqa#rrrrq..", ".ee##pbbbrrrq#errqq..", "...#bbppprrrq#.qq....", "...a#bba#qrrq#.......",
      "...#pp#a..a#pp#......", "....##......##.......",
    },
    {
      ".....eeelleqqq....", ".......qrrrrqrrqq.", "......#mbqqrqrrrrq", "......#b#b#rrqrrrq", "......#penl#rrqrqq",
      "......#b#ll#rrqq..", ".......#b##qqq....", ".......#ppp#......", "........###.......",
    },
  },
}

LeagueCast.bruno = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 41, 41, 74 }, c = { 66, 66, 107 }, d = { 132, 66, 66 }, E = { 99, 107, 148 },
    e = { 132, 140, 181 }, r = { 239, 90, 82 }, g = { 214, 148, 107 }, i = { 239, 189, 148 }, k = { 255, 222, 189 },
    w = { 181, 181, 206 }, W = { 222, 222, 239 }, o = { 255, 255, 255 },
  },
  head = {
    {
      "........aa..ca.........", "......ccaEacEEac.......", "......aeeEEaEEcEa......", "....cccaeeEEEEEEEc.....",
      "....aEeeeEEEEEEEEc.....", ".....cEeEEEEEEEEEEc....", "....aEEEEEEEEEEEEEa....", "....daEEiEEEiEEiEad....",
      "...diccgkEkkkEkgccid...", "...diacaakkkkkaacaid...", "....aacco#kkk#occaa....", ".....acig#kgk#gica.....",
    },
    {
      ".........ac..aa........", ".......caEccaEacc......", "......aEceEaEEEEa......", ".....cEeeEEEEEEaccc....",
      ".....cEeEEEEEEEEEa.....", "....cEEEEEEEEEEEcc.....", "....aEEEEEEEEEEEEEa....", "....daEEEEEEEEEEEad....",
      "....iccEEEEEEEEEccid...", "...diacccEEEEEcccaid...", "...dda#ccccccccc#ad....", ".....d#ccccccccc#d.....",
    },
    {
      "....aa.ca.....", "..ccaEacEaa...", "..aeeEEEEcEa..", "cccaeEEEEEEcc.", "aEEeEEEEEEEEc.", ".aEEEEEEEEEEEc",
      "aEEEcEEEEEEEc.", ".dkEkcEEEEEE#.", "dgkkkkcEEEEcc#", "dkkaakccccccc#", "dkko#kccccccc#", "dkkk#kcc##ccc#",
    },
  },
  stand = {
    {
      "....dacigkkkgicad......", "...dkiagiiikiiigaikd...", "..dkiig#giigiig#giikd..", ".#ariggg#dgggd#gggiia#.",
      ".accgdgiiidddiiigdgcca.", "diea##giiiigiiiig##aeid", "dkk##.agiigggiiga.##kkd", ".dkid.#adgggggda#.dikd.",
      "..dd.awwaa#a#aawwa.dd..", "....#oWww#####wwWo#....", "....#wooW##w##Wooo#....", ".....aWWW##a##WWWa.....",
      ".....#gg#.....#gg#.....", "......##.......##......",
    },
    {
      "....ddg#ccccccc#gdd....", "...#iiiga#rrr#agiii#...", "..#kkigiidacadiigikk#..", ".#akkidiiacccaiidikka#.",
      ".#acgdggi#ccc#iggdgca#.", "#iea##ggiiacaiigg##aei#", "#kk##.aggg#c#ggga.##kk#", ".dkid.#adgg#ggda#.dikd.",
      "..dd.awwaaaaaaawwa.dd..", "....#oWww#####wwWo#....", "....#wooWWWaWWWooW#....", ".....aWWWW#a#WWWWa.....",
      ".....#gg##...##gg#.....", "......##.......##......",
    },
    {
      "gk#kkccgk#cca.", ".giiiicgg#ca..", ".diiigggdcrr..", "..dddggdd#cca.", "...dgdgigd#cca", "..diidikig#cca",
      "..diigakkga.ca", "..#gi#aacc#.a.", "...a#ikca#a...", "...##kkiaWa...", "...###ggaWa...", "....#WaaWa....",
      ".....#ggg#....", "......###.....",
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

LeagueCast.lance = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 123, 16, 24 }, c = { 41, 49, 82 }, d = { 74, 90, 132 }, b = { 33, 57, 115 },
    f = { 189, 41, 49 }, D = { 132, 74, 66 }, i = { 239, 90, 82 }, h = { 255, 148, 123 }, y = { 247, 189, 57 },
    k = { 173, 173, 198 }, l = { 222, 148, 115 }, m = { 255, 214, 181 }, o = { 255, 255, 255 },
  },
  head = {
    {
      ".......aa........", "......aia.a......", "......aiiaia.....", "...a.ahiiaia.a...", "..aiaahiifiiaia..",
      "..aihahiiiiiaia..", "..aihhiiiiiiiia..", ".affihiiiiiiiffa.", ".affiiiiiiiiiffa.", ".aaffaiiiiiaffaa.",
      ".a#falafifalaf#a.", ".#malmmaaammlam#.", ".#lmaammmmmaaml#.", "..##mo#mmm#om##..", "...#lm#mmm#ml#...",
      "...Dlmmmmmmmlh...",
    },
    {
      "......aa.........", ".....aia.a.......", ".....aiiaia......", "..a.aiiiaia.a....", ".aiaaihifiiaia...",
      ".aiiaihiiiiaia...", "affiihiiiiiiffa..", "affiiiiiiiiiffa..", "affffiiiiiffffa..", "aaffffiiiffffaa..",
      "a#fffffffffff#a..", "#mafffffffffam#..", "#lafffffffffal#..", ".##fffffffff##...",
    },
    {
      ".........ffff....", "......fffiiif....", "....faiiiiifffff.", "...fahiiiffiiiif.", "..fihhiifiiiiif..",
      ".aihhiiiiiiifaaa.", ".fihiiiiiiiifaiia", "aiiiiiiiiiifiiia.", "aiiifiiiiiiiiiia.", "#ifamfiiiiiiiia..",
      ".fammmfiiiiiifaa.", ".#maammfiiiifafa.", ".#mommfffiifffa..", ".Dm#oomfaffffa...", ".Dm#mmflmafffa...",
      ".lmmmmlllaff#....",
    },
  },
  stand = {
    {
      "...#clmmlmmlc#...", "..##c#Dlllh#c##..", ".D##c#yDDDy#c##D.", "Dlad#dfbdbfd#dalD", "Dlla#ddyyydd#allD",
      ".DD###dfbfd###DD.", ".#c#bbfbfbfbb#c#.", ".####bb###bb####.", "...####...####...", "....##.....##....",
    },
    {
      "...###fffff###...", "..##dd#####dd##..", "..####ddddd####..", ".#d##c#####c##d#.", ".a##ccccccccc##a.",
      "Dl#ccccccccccc#lD", "Dl#cdcccdcccdc#lD", ".#cddcccdcccddc#.", ".#ddc#cdddc#cdd#.", ".###c##cdc##c###.",
      "...###########...", "....##.....##....",
    },
    {
      "..Dmm######a.....", "...DD#dddc#......", "....######.......", "....yf#ccc#......", "...cfycaccc#.....",
      "...cf#mm#dcc#....", "...ca#ll#cdcc#...", "....#c##c#dd##...", "....##dd####.....", ".....####........",
    },
  },
  step = {
    {
      "....c#llmmlmmlc#...", "...#c#c#DlllD#c#al.", "..#c#dcyDDDyc#c#ll.", ".#ccafd#dfbfd#cDD..",
      "#ccll#ddyyydd#c#...", "##cDll##dfbfd#d##..", "..#####cbdfdfdd#...", "......##ccbbdd##...",
      "........###cdd##...", "...........####....", "...........#cc#....", "............##.....",
    },
    {
      ".....###fffff###...", "....##dd#####dd#...", "...ad###ddddd###...", "..lla##c#####c#c...",
      "..ll##cccccccc#d#..", "...D#cdccccccc#ca..", "...#cddccdcccc##lD.", "..#dddccddcccdc#lD.",
      "..#dcccddcccddc#D..", "..####cddcccddc#...", "....######ccdc#....", ".....####..#####...",
      "......##...........",
    },
    {
      "....Dmm######a.......", ".....DD#dddc#........", "......##ccc##........", "......yfkk#kk##......",
      ".....cdaakk##cdc###..", ".....c#mm#c#kkddcc#..", ".....c#ll#cc#kkdc#...", "....#####cccc###.....",
      "....######c##c#......", ".....###..#ckk#......", "...........###.......",
    },
    {
      "....Dmm######a.......", ".....DD#dddc#........", "......######.........", "......yfckk##........",
      ".....cdyccda#........", ".....cdkk#mm##.......", ".....cac##ll##.......", ".....#ckkc###c#......",
      "....ck#kccc##c#......", "....#kkc##.#cc#......", ".....###....##.......",
    },
  },
}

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
