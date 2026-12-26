-- Johto's eight GYM LEADERS on the map, redrawn by hand a pixel at a time
-- after HeartGold and SoulSilver's own, as close as FireRed's height and
-- brighter colours allow; no file of a game is here.  They are drawings like
-- the ones of src/JohtoCast.lua, which has them too, but each has `colors` of
-- their own, fifteen at most as on the GBA, and is `wide`: twin tails, big arms
-- and a cane don't fit in a common man's 16 pixels.
local JohtoLeaders = {}

JohtoLeaders.falkner = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 57, 49, 57 }, b = { 16, 66, 123 }, c = { 24, 99, 165 }, e = { 33, 148, 198 },
    f = { 66, 132, 173 }, i = { 132, 189, 222 }, j = { 173, 173, 222 }, l = { 239, 239, 255 }, d = { 123, 66, 66 },
    g = { 206, 82, 90 }, h = { 222, 148, 115 }, k = { 255, 214, 181 },
  },
  head = {
    {
      ".......bbb.......", ".....bbeeeb......", "....beeeeeebb....", "...beeeeeeeeeb...", ".beeeeeeeeeceeeb.",
      "#eeceeeeeeceeece#", "beceeceeecceeece#", "bcceeceecbceeeeb#", "#bceceecckcbeeeb.", ".bceceeckkhbceecb",
      ".bccbecckhbjbeec#", ".#cbhbckkk#lhbe##", "..#bhkbkkkkkhb#..", "...#dhkkhkkhd#...",
    },
    {
      ".......bbb.......", "......beeebb.....", "....bbeeeeeeb....", "...beceeeeeeeb...", "..beeceeeeeeeeeb.",
      ".beeeeeeeeeeeeec.", "#ceeeeeeeeeeecec#", "#cceeceeeeeceeccb", ".bcecceeeeeccecb#", "bcccccceeecccecb#",
      "#ccccccececccccb.", "##ccccccccccccc#.", "..#cbcccccccbc#..",
    },
    {
      "........bbbb......", "......bbeeecb.....", "....bbeeecccbb....", "...beeeeeeeeeeb...", "..beeeeeeeeeeeceb.",
      ".bceeeeeeeeeeeeecb", "#ceeeceeeceeeceec#", "#ceecceeeceeeceec#", "#cecchceeeceeccec#", "#ceckhbeeebeecccb.",
      "bcbdhbjceebceccc#.", ".#.dk#lhbehbccc#..", "...hkkkkhbhbcc#...", "....dkkhhhbcc#....",
    },
  },
  stand = {
    {
      "..#fi#dhhhd#if#..", ".#gailicdciliag#.", "dkgafiiacaiifagkd", "dkkd#lfacafl#dkkd", ".dd#bjjajajjb#dd.",
      "...#bccececcb#...", "...###cecec###...", "...#lj#####jl#...", "....##.....##....",
    },
    {
      "...#fbcccccbf#...", "..#fif#c#c#fif#..", ".#gaiii#f#iiiag#.", "dkgafiiiiiiifagkd", "dkkd#fffffff#dkkd",
      ".dd#bjjjjjjjb#dd.", "...#bccececcb#...", "...###cecec###...", "...#lj#####jl#...", "....##.....##....",
    },
    {
      ".....dddbd#c#.....", "......aciifa#.....", "......acaafa......", ".....aciggfa......", ".....afakh#fa.....",
      ".....ajahh#ja.....", "......#c##c##.....", "......#ljf#.......", ".......###........",
    },
  },
}

JohtoLeaders.bugsy = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 66, 57, 90 }, e = { 99, 82, 132 }, g = { 132, 99, 181 }, i = { 165, 123, 222 },
    l = { 206, 181, 255 }, b = { 58, 90, 41 }, f = { 99, 156, 58 }, k = { 181, 222, 132 }, h = { 231, 165, 41 },
    c = { 123, 66, 66 }, j = { 222, 148, 115 }, n = { 255, 214, 181 }, m = { 206, 206, 222 }, o = { 255, 255, 255 },
  },
  head = {
    {
      ".....eeee........", "...eeiiiiaeea....", "..agliiiiiaiia...", ".aililiiiiiilia..", "aiielillliillla..",
      "ageiilglllllliia.", "#iiiigiieneiigiia", "#iiieiiieneieigi#", ".#eiaiiennjieig#.", "#ggaaeeennnenaag#",
      "#eggnmennnemnege#", ".#g#no#nnn#on#g#.", "..a#jnnnnnnnj#a..",
    },
    {
      "........eeee.....", "....aeeaiiiiee...", "...aiiaiiiiilga..", "..ailiiiiiililia.", "..ellliilllilgiia",
      ".aiilliiililiiega", ".agieiiiiiiieiga.", "agggeiiiiiiieggga", "aggegggiiigggegga", "#ggegggggggggegg#",
      "#ggeggegggeggegg#", ".#aaggegggeggaa#.", "...aggagggagga...",
    },
    {
      "......eeeee.......", "....eeiiiiie......", "...agliiiiieee....", "..aililliiiiiie...", ".aiiellllllgliie..",
      ".ageiillllllgiie..", ".aiiegiiigiiieige.", ".#iengiiieiiieggge", ".#aenjgiiiaiieegge", "...cnneeiiaaaaegga",
      "...jnemaaaegggegaa", "...nn#onegeagga#..", "...jnnnnegga###...",
    },
  },
  stand = {
    {
      "...bcjnnjnnjcb...", "..#ff#cjjjc#ff#..", ".#jffbkccckbffj#.", "cnjj#ffkhkff#jjnc", "cnnc#cfhoffc#cnnc",
      ".cc#bfchhccfb#cc.", "...#cfkkfkkfc#...", "...#cc#####cc#...", "....##.....##....",
    },
    {
      "...###aggga###...", "..#ffba###abff#..", ".#jffbfffffbffj#.", "cnjj#fffffff#jjnc", "cnnc#cfffffc#cnnc",
      ".cc#bfcccccfb#cc.", "...#cfkkfkkfc#...", "...#cc#####cc#...", "....##.....##....",
    },
    {
      "....cnnja###......", ".....cccje#.......", "......bkfbb#......", ".....#ofb#b#......", ".....#hcnn#c#.....",
      ".....#hcjj#f#.....", "......#k##f#......", "......#ccc#.......", ".......###........",
    },
  },
}

JohtoLeaders.whitney = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 57, 49, 66 }, b = { 49, 57, 99 }, c = { 115, 41, 66 }, d = { 123, 66, 66 },
    e = { 74, 90, 165 }, f = { 214, 66, 99 }, g = { 255, 173, 0 }, l = { 255, 239, 82 }, h = { 222, 148, 115 },
    i = { 255, 132, 148 }, m = { 255, 189, 198 }, k = { 173, 173, 222 }, n = { 255, 214, 181 },
    o = { 239, 239, 255 },
  },
  head = {
    {
      ".........ccccc.........", ".......cciiiifcc.......", "......#miiiiiifi#......", ".....fimimiiiimmif.....",
      "....ciiimmmmmmmmiic....", "....#iiiiimmmmmiii#....", "....#fiifiiiiifiif#....", "ccccchflfnfifnflfhccccc",
      "ciii#hfcnhnfnhncfh#iiic", ".ccffcfhkdnnndkhfcffcc.", ".cfff#cho#nnn#ohc#fffc.", "..ccfd#hnnnnnnnh#dfcc..",
      "...cc.d#hnnhnnh#d.cc...",
    },
    {
      ".........ccccc.........", ".......ccfiiiicc.......", "......#mifiiiiii#......", ".....fimimiiiimmif.....",
      "....ciiimmmmmmmmiic....", "....#iiiiimmmmmiii#....", "....#fiiiiiiiiiiif#....", "cccccccffiiiiiffccccccc",
      "ciiiffglffffffflgffiiic", ".ccfffg#fffffff#gfffcc.", ".cffff#fffffffff#ffffc.", "..c#f#c#fffffff#c#f#c..",
      "...##.dd##fff##dd.##...",
    },
    {
      "..........ccccc.........", "........cciiiiccc.......", ".......#imiiiifff#......", "......ciimimmiiimmic....",
      ".....#iiiimmmmmmmif#....", ".....#iiiiiimmmiiii#....", ".....#iififiiiiiiif#....", "......#nnfhflgfffffc....",
      "......dnhnhffffffcccccc.", "......dndkhfhdffglfiiic.", "......dn#ohfhhdfgfffcc..", "......hnnnnhhhdf#ffffc..",
      ".......dnnhhhdfdd#f#c...",
    },
  },
  stand = {
    {
      ".....#fk#dhhhd#kf#.....", "....#fkkkfdddfkkkf#....", "...dnhf#koofook#fhnd...", "...dnnd#akkafka#dnnd...",
      "....dd#beaabaaeb#dd....", "......#hbeebeebh#......", ".......#ff###ff#.......", "........##...##........",
    },
    {
      ".....#fkkk###kkkf#.....", "....#fkkakkkkkakkf#....", "...dnhf#kkoookk#fhnd...", "...dnnd#aoooooa#dnnd...",
      "....dd#bebaaabeb#dd....", "......#hbeebeebh#......", ".......#ff###ff#.......", "........##...##........",
    },
    {
      "........dddh##d...##....", ".........afofk#.........", "........afodf#k#........", "........#kdnn#ae#.......",
      "........#edhh#ee#.......", ".........#e##bb#........", ".........cfff##.........", "..........###...........",
    },
  },
}

JohtoLeaders.morty = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 74, 74, 82 }, f = { 107, 107, 115 }, l = { 173, 165, 214 }, o = { 239, 239, 255 },
    b = { 115, 99, 33 }, h = { 181, 165, 33 }, j = { 222, 206, 74 }, m = { 255, 239, 140 }, g = { 99, 66, 173 },
    i = { 148, 107, 231 }, e = { 123, 57, 82 }, c = { 123, 66, 66 }, k = { 222, 148, 115 }, n = { 255, 214, 181 },
  },
  head = {
    {
      ".......###.......", ".....b#mm#b......", "....b#mmj#jbb....", "...#jbmjjjbjj#...", "..#jmjjjjjjjmj#..",
      "..gjmmjjjjjmmjg..", ".#igjmmjjjmmjgi#.", ".#iigggjmjggjgi#.", ".c#iiiiigggiii#c.", ".ckbhggggggghbkc.",
      "..#kjlbnnnbljk#..", ".bb#ko#nnn#ok#bb.", ".bh#knnnnnnnk#hb.", "..bh#knnknnk#hb..",
    },
    {
      ".......###.......", "......b#mm#b.....", "....bbj#jmm#b....", "...#jjbjjjmbj#...", "..bjmjjjjjjjmjb..",
      "..gjjmmjjjmmjjg..", ".#igjjjjjjjjjgi#.", ".#iiggjjjjjggii#.", ".c#iiiiiiiiiii#c.", ".ckbhggggggghbkc.",
      "..#bjjhhhhhjjb#..", "..bjjjjjjjjjjjb..", "...#jj#jjj#jj#...",
    },
    {
      "........###.......", ".......b#mm#b.....", ".....bbj#jmm#b....", "....#jjbjjjmbj#...", "...bjmjjjjjjjmjb..",
      "...gjmmjjjjjmmjg..", "..#igjmmjjjmmjgi#.", "..#igjggjmjgggii#.", "..#iiiigggiiiii#..", "...ckggggggggjb#..",
      "...cnblnjjbhjhh#..", "...cn#onhkkbhhhb..", "...knnnnkkkbhhhh#.", "....cnnkkkc#h#h##.",
    },
  },
  stand = {
    {
      "..#gi#ckkkc#ig#..", ".#a#giiccciig#a#.", "ckig#aiiimia#gikc", "ckk#af##jj#gi#kkc", ".cc#aaff#giii#cc.",
      "...#llaa#ieie#...", "...a#lll#ee##a...", "...#ee#aa##ee#...", "....##.....##....",
    },
    {
      "..#g##i#jbi##g#..", "..##iiii#biii##..", ".#aa##iiiii##aa#.", "ckig#g#####f#gikc", "ckk#giig#fffa#kkc",
      ".cc#iiii#ffaa#cc.", "...#eiei#aall#...", "...a##ee#lll#a...", "...#ee##aa#ee#...", "....##.....##....",
    },
    {
      ".....ccckggg##b#..", ".....ggiiiiig.....", ".....#iiig##......", "....#g####aa#.....", "....#g#cnnaa#.....",
      "....#e#ckk#l#.....", ".....#al##l#......", "......#eeee#......", ".......####.......",
    },
  },
}

JohtoLeaders.chuck = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 74, 66, 66 }, b = { 90, 74, 57 }, c = { 123, 66, 66 }, d = { 173, 82, 49 },
    e = { 132, 115, 66 }, f = { 165, 148, 82 }, i = { 222, 148, 115 }, j = { 247, 189, 148 }, l = { 255, 214, 181 },
    h = { 148, 148, 148 }, k = { 197, 197, 214 }, m = { 255, 255, 255 },
  },
  head = {
    {
      "..........##...........", "..........#f#..........", "........b#ffe#b........", ".......bf#fee#eb.......",
      "......#effeeeeee#......", ".....#eelleeellee#.....", ".....#ellllelllle#.....", "....#jeeelilileeej#....",
      "....#iei#eilie#iei#....", "....c#cjm#lll#mjc#c....", "...cii#ejlllllje#iic...", "..cll#eeeejljeeee#llc..",
      "..cklj##ejjijje##jlkc..", ".ckhhjci##iii##icjhhkc.",
    },
    {
      "..........##...........", "..........#f#..........", "........b#ffe#b........", ".......bf#fee#eb.......",
      "......#ffeeeeeee#......", ".....#eeffeffefee#.....", ".....#eeeeefffeee#.....", "....#jeeeeeeeeeeej#....",
      "....#ieeeeeeeeeeei#....", "....c#eeeeeeeeeee#c....", "...ciae#eeeeeee#eaic...", "..cll##ae#eee#ea##llc..",
      "..cklji##iaeai##ijlkc..", ".ckhhjcjjjiaijjjcjhhkc.",
    },
    {
      "..........##............", "..........#f#...........", "........bb#fe#..........", "........bf#eee#b........",
      ".......fllfffffff#......", "......bllllfffeeee#.....", ".....bllleleeeeeee#.....", ".....ble#lle##eeee#.....",
      ".....il#mjj#ll#eeeb.....", ".....ijjjjeiii#ee#b.....", ".....#jeeeeeiaeeebeb....", "......#cjeee#eeeff#b....",
      ".......##e###c#f###.....",
    },
  },
  stand = {
    {
      "cllkk#iijjdddjjii#kkllc", "cllii#jjjjjjjjjjj#iillc", ".cjjcaijjjjjjjjjiacjjc.", "..cc#aadijjijjidaa#cc..",
      "....#d#aaa#a#aaa#d#....", "....#dd#########dd#....", "....#dddd##d##dddd#....", ".....bffd##a##dffb.....",
      ".....#ii#.....#ii#.....", "......##.......##......",
    },
    {
      "cjjkk#ijjjjjjjjji#kkjjc", "cjjii#iiijjjjjiii#iijjc", ".cjjcaiiiiiiiiiiiacjjc.", "..cc#aadiiiiiiidaa#cc..",
      "....#d##aaaaaaa##d#....", "....#dda#######add#....", "....#bdddddddddddb#....", ".....bffdbaaabdffb.....",
      ".....#ii#.....#ii#.....", "......##.......##......",
    },
    {
      "........ci##cjic##......", "......cjjicjljic........", "......ijjjclllic........", ".....cijjjckfk#ic.......",
      ".....a#di#jjkf#aa.......", ".....###a#jjjk#d#.......", "......###d#ii#dd#.......", "......##ddd##dd#........",
      ".......c#bfffbb#........", ".........#jjjj#.........", "..........####..........",
    },
  },
}

JohtoLeaders.jasmine = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 90, 82, 57 }, b = { 123, 66, 66 }, c = { 74, 82, 156 }, d = { 181, 82, 41 },
    e = { 140, 132, 57 }, f = { 197, 165, 74 }, g = { 239, 140, 49 }, h = { 222, 148, 115 }, i = { 115, 222, 206 },
    j = { 173, 173, 222 }, k = { 255, 214, 181 }, m = { 222, 222, 247 }, n = { 255, 255, 255 },
  },
  head = {
    {
      ".......aaaaaaa.......", "aaa..aaefeefeeaa..aaa", "#ee##eefeeeeeeee##ee#", "#eeae#ffeeeeefe#eaee#",
      "#aebbeeffeeefeeebbea#", "#ebkgbeeeffeeeebkgbe#", ".#bggbeakkkkkaebggb#.", "..###eahhkkkhhae###..",
      "..#ahakkkkkkkkkaha#..", "...#hakjckkkcjkah#...", "...#bhhn#kkk#nhhb#...", "...#aahkkkkkkkhaa#...",
      "....#abhkkhkkhba#....",
    },
    {
      "........aaaaa........", "aaa...##feefe##...aaa", "#ee#.#efeeeeeee#.#ee#", "#eee#effeeeeefee#eee#",
      "#ae#eeeffeeefeeee#ea#", "#ea#eeeeeffeeeeee#ae#", ".##eeeeeeeeeeeeeee##.", "..#eeeeeeeeeeeeeee#..",
      "..#eeeeeeeeeeeeeee#..", "...#eeeeeeeeeeeee#...", "...#aeeeeeeeeeeea#...", "....#aaeeeeeeeaa#....",
      "....#aaaaaaaaaaa#....",
    },
    {
      "..........aaaaa.......", "........aaeeeeeaa.....", ".......aeeeee###ea....", "......afeee##ee#ee#...",
      "......aeff#eaee#ee#...", ".....#heef#aee#eeaa#..", ".....#kaeebbeea#aaa#..", ".....#kka#kg#ae#aaa#..",
      ".....bkha#gg###aaaa#..", ".....bkcjkaaaaaaaaa#..", ".....bk#nkahhaaaaaa#..", ".....hkkkkehhaaaaaa#..",
      "......bkkhehbaaaaa#...",
    },
  },
  stand = {
    {
      "....#jn#bhhhb#nj#....", "...#mmmggbbbggmmm#...", "..bkhm#gggdggg#mhkb..", "..bkkb#mddiddm#bkkb..",
      "...bb#miiiiiiim#bb...", ".....#hjmiiimjh#.....", "......#hh###hh#......", ".......##...##.......",
    },
    {
      "....##aaaaaaaaa##....", "...#mj#aa#a#aa#jm#...", "..bkhj#jjjjjjj#jhkb..", "..bkkb#mmjjjmm#bkkb..",
      "...bb#miimmmiim#bb...", ".....#hjmiiimjh#.....", "......#hh###hh#......", ".......##...##.......",
    },
    {
      ".......bbbjjaaaaaa#...", "........#gcjjaaaaa#...", "........#gch#a#aa#....", "........cbkk#jj#......",
      ".......#ibkk#ii#......", ".......#cn##mm#.......", "........##hhh#........", "..........###.........",
    },
  },
  step = {
    {
      "....#jn#bhhhb#nj#....", "...#mmmggbbbggmmmb...", "...bkh#gggdggg#bhkb..", "...bkk#mddiddm#bhhb..",
      "....bb#jiiiimj##bb...", "......##hhj##hh#.....", "........####kk#......", "............##.......",
    },
    {
      "....##aaaaaaaaa##....", "...#mj#aa#a#aa#jm#...", "..bhhj#jjjjjjj#jhkb..", "..bhhb#mmjjjmm#bkkb..",
      "...bb##iimmmiim#bb...", ".....#hjmiiimj##.....", "......#kk####........", ".......##............",
    },
    {
      ".......bbbjjaaaaaaaa#.", "........#gmjjaaa#aa#..", "........#cm#jj#aa#....", "........bkh#jji#......",
      ".......#bkk#iim#......", ".....#hhhbbiimc#......", ".....#bh#####kkh#.....", "......##.....###......",
    },
    {
      ".......bbbjjaaaaa#....", "........#gcmjaaa#.....", "........#gcm#j#a......", "........cibhk#j#......",
      ".......#iibkk#j#......", ".......#cnn##ich#.....", ".....bkk##jcchh#......", "......##....###.......",
    },
  },
}

JohtoLeaders.pryce = {
  wide = true,
  dull = true, -- he stands on snow: only his cane would show in the ice beside it
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 49, 74, 123 }, g = { 90, 132, 189 }, b = { 123, 66, 66 }, c = { 99, 90, 57 },
    f = { 148, 99, 57 }, e = { 99, 99, 107 }, h = { 140, 140, 148 }, l = { 197, 197, 214 }, n = { 239, 239, 255 },
    i = { 222, 148, 115 }, k = { 239, 181, 148 }, m = { 255, 214, 181 }, j = { 74, 222, 198 },
  },
  head = {
    {
      "..........ee.......", ".........ene.......", "........enneee.....", "......eelnnene.....",
      ".....enennnlne.....", "....ennnnnnlnne....", ".eeennkknnnkknneee.", ".#llnkmmknnkmknll#.",
      "ellnkmmmkkmmmmknlle", "#lllnmmmmmmmmmnlll#", ".#lblmnmmmmmnmlbl#.", ".e#kimhnnmnnhmik#e.",
      "..#iikn#mmm#nkii#..", "...#bkkkkmkkkkb#...", "....#iikkkkkii#....",
    },
    {
      "..........ee.......", ".........ene.......", "........enneee.....", "......eelnnene.....",
      ".....enennnlne.....", "....ennnnnnlnne....", ".eeennnnnnnnnnneee.", ".#llnnnnnnnnnnnll#.",
      "ellnnnnnnnnnnnnnlle", "#lllnnnnnnnnnnnlll#", ".#lllnnnnnnnnnlll#.", ".e#blllnnnnnlllb#e.",
      "..bihlllllllllhib..", "...b#hlllllllh#b...", ".....##hlhlh##.....",
    },
    {
      "........ee..........", "........ene.........", "......eeenne........", "......enenne........",
      "......enlnnnee......", ".....ennlnnnele.....", "....ennkknnnnnnle...", "...ennkmmknnnnnne...",
      "...enkmmmmknnnnhee..", "...bkkmmmmknnnlll#..", "...bmmnmmknnllll#e..", "...bnnhmmnllllllll#.",
      "...bm#nmmlbllllll##.", "...bmkkkkkmbllle#...", "....ikkkkkkblee.....",
    },
  },
  stand = {
    {
      "....abikiiikiba....", "...#ga#ikkki#ag#...", "..#aggl#####lgga#..", ".bkga#lalhlal#agkb.",
      "##ii#allaballa#iib.", "#bbbagllgagllgabb..", ".aj.aghlgaglhga....", ".aj.#aaggaggaa#....",
      "..a.#bb#####bb#....", "..a..##.....##.....",
    },
    {
      "....agl#####lga....", "...#ggalllllagg#...", "..#agggaaaaaggga#..", ".bkaa#ggggggg#aakb.",
      ".bii#aagggggaa#ii##", "..bb#ggaaaaagg#bbb#", "....aagggggggaa.ja.", "....#caggaggac#.ja.",
      "....#bb#####bb#.a..", ".....##.....##..a..",
    },
    {
      "....biikk###ee......", ".....##b#ggg#.......", "......agllla#.......", ".....abllagga.......",
      ".....ahlgaaga#......", ".....#ll#kk#g#......", ".....#lh#ii#g#......", "......#gg##g#.......",
      ".......#fffb#.......", "........####........",
    },
  },
}

JohtoLeaders.clair = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 57, 57, 66 }, b = { 33, 74, 99 }, c = { 99, 49, 115 }, d = { 123, 66, 66 },
    e = { 99, 99, 107 }, f = { 206, 132, 0 }, g = { 57, 148, 181 }, h = { 82, 189, 230 }, j = { 255, 214, 41 },
    k = { 222, 148, 115 }, l = { 132, 214, 247 }, m = { 255, 214, 181 }, n = { 255, 255, 255 },
  },
  head = {
    {
      ".......bbbbb.......", "......bgggggb......", ".....bggbbbggb.....", ".....bbbjjjbbb.....",
      "....bbghhhhhgbb....", "...bhhbgbbhgbhhb...", "..bhllbllhgghllhb..", "..bghhbllgggghhgb..",
      "..#ggbkbhgbmkbgg#..", ".b#ggbmbhhbmmbgg#b.", "##ggbkmmbhbmmkbgg##", "#ggggkgmmbbmgkgggg#",
      ".#ggbkngmmmgnkbgg#.", "..##jkn#mmm#nkj##..", "...#fkmmmmmmmkf#...", "....##kmmkmmk##....",
    },
    {
      "........bbbb.......", ".......bhhhhb......", "......bhhhhhhb.....", "......blhhhhlb.....",
      "....bblllhhllbb....", "...bhbhllhllbhhb...", "..bhhbhhhhhgbhhhb..", "..bghbghhhhbbhhgb..",
      "..#ggbbhhhhbgbgg#..", ".b#gbgbhhhhgbgbg#b.", "##ggbgbhghhhbgbgg##", "#ggg#gbhbhgbbg#ggg#",
      ".#gg#ggbbhbggg#gg#.", "..##j#gggbbgg#j##..", "...#f##ggggg##f#...", "....##f#####f##....",
    },
    {
      "......................bbb.....", ".....................bhhhb....", ".............bbbb..bbhhhhhb...",
      ".........bb.bhhhhbbjbhhhllb...", "........bhhbhhbbhhhjblhhllb...", ".......bhhhghbhhbhhgbglllhb...",
      "......bllhghgglllbhhhbhhhhb...", "......bllggbbgllhbhhhgbhhhgb..", "......bhhgbmkbhhhbhhgg#hhggb..",
      ".......bhbmmmbhhhbgggg#gggggbb", ".......bhbmmmmhhgbbggg#ggggggb", "........bbmmgmbggg#bg#.bgggbb.",
      ".........dmgnmbggggbg#..bbggb.", ".........dm#nm#gg##g#.....bbb.", ".........kmmmmk###g#..........",
      "..........dmmkkfbb#...........",
    },
  },
  stand = {
    {
      "...#ef#dkkkd#fe#...", "..#keeekdddkeeek#..", ".dkkk#gglllgg#kkkd.", ".dkkd#gglllgg#dkkd.",
      "..dd#b#bgggb#b#dd..", "..#c#bbbgggbbb#c#..", "..###dkk###kkd###..", ".....#gg#.#gg#.....",
      "......##...##......",
    },
    {
      "...#kaeeeeeeeak#...", "..#kdaeeeeeeeadk#..", ".dkk#eeeeeeeee#kkd.", ".dkk#eaeeeeeae#kkd.",
      "..d#aeaaeeeaaea#d..", "...#aaaaaaaaaaa#...", "...####aaaaa####...", "....#gg#####gg#....",
      ".....##.....##.....",
    },
    {
      "...........dddk###............", "............#eaf#a............", "...........bkgaaeea...........",
      "...........blgk#eeea..........", "...........bg#mm#eeea.........", "............b#kk#ceeea........",
      "............#h##k#ee##........", "............#ghhb###..........", ".............####.............",
    },
  },
  step = {
    {
      "..acef#dkkkd#fekkd.", ".acceeekdddkeeekkd.", "acc#kkgglllgg#cdd..", "cc#mm#gglllgg#ca...",
      "ac#kk##bgggb#b#a...", ".aa##aaabbbbbb#....", ".......###akkd#....", "..........#gg#.....",
      "...........##......",
    },
    {
      "..ddkaeeeeeeaad....", ".dkkaeeeeeeeakkd...", ".dkaeaeeeeee#dkd...", "..aeaeeeeeea#ammd..",
      ".aeaaeeeeeeaa#kkd..", ".###aaaaaaaaa###...", "....######aaa#.....", ".....#gg#.####.....",
      "......##...........",
    },
    {
      "...........dddk###............", "............#eafaa............", "...........bkgaaeeaa..........",
      "...........bl#ka#eeeaaa.......", "...........b#mm##eeeee#.......", "...........b#kk#g#eee#........",
      "..........#gb##bbb###.........", "..........#ggg##bkkh#.........", "...........###..####..........",
    },
    {
      "...........dddk###............", "............#eafaa............", "...........bkgaaaea...........",
      "...........blgggkea...........", "...........bhgg#mm#a..........", "............bbb#kk##..........",
      "...........#kbbb##bb#.........", "..........hh#kkbbd#g#.........", "...........###....##..........",
    },
  },
}

return JohtoLeaders
