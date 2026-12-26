-- Johto's people on the map, as tall as FireRed's: PROF. ELM, SILVER, the GYM
-- LEADERS, WILL and KAREN, TEAM ROCKET's chiefs, those of the towns, and some
-- POKéMON.  They were made for this mod after HeartGold and SoulSilver, and no
-- file of a game is here.  What the fields are is written in src/JohtoCast.lua,
-- which has them too.
local JohtoPeople = {}

JohtoPeople.falkner = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 13, 30, 53 }, b = { 57, 49, 46 }, c = { 106, 63, 63 }, d = { 19, 94, 156 },
    e = { 33, 139, 197 }, f = { 78, 132, 173 }, g = { 181, 111, 102 }, h = { 146, 130, 141 },
    i = { 135, 167, 208 }, j = { 189, 178, 178 }, k = { 231, 173, 151 }, l = { 164, 210, 246 },
    m = { 248, 206, 181 }, n = { 211, 221, 239 },
  },
  views = {
    {
      "......ddd......", ".....deeed.....", "...deeeeeed....", "..deeeeeeeeedd.", ".eeeeeeeeeeeee#",
      "deeeeeeeedeede#", "dddeeeeddeeeed#", "adeeeeehddeeed.", ".deddedmmmdeeea", ".ddddmammameed#",
      ".aa#kmammaka#.#", "...#kmmkmmk##..", "..#j#agggc#i#..", ".chdiiddchjahc.", "ckkdniadainakkc",
      ".kk#jiadainackc", "...#dieddee#...", "...###ided##...", "...#j#####n#...", "....#.....#....",
    },
    {
      "......dda......", ".....deeea.....", "....aeeeeee....", "...eeeeeeeee...", ".aeeeeeeeeeeed.",
      "adeeeeeeeeeedda", "adeeeeeeeeeeeda", ".ddddeeeeddedd#", "adddddeeedddda#", "#dddddddddddda.",
      ".#ddddddddddda.", "..jaadddddaa...", "..#iiadadai##..", ".#hiiialaiib##.", "ckkcilllllickkc",
      "ckk#afffff##kkc", "..##dllddld#...", "...##afddf##...", "...#j#####m#...", "....#.....#....",
    },
    {
      ".......dddd.....", ".....ddeeedd....", "...ddeeeddddd...", "..deeeeeeeeeeed.", ".ddeeeeeeeeeeedd",
      "#deeeeeedeeeeed#", "#deedeeedeeeeed#", "#dedkdeeedeeded#", "#dedkdeeedeeddd.", "dddmammeeddddd#.",
      "...mammkdkddd#..", "....mmkkkddd#...", "....cccdc#d#....", ".....adiiea#....", ".....adaaea.....",
      "....adiggea.....", "....aeamk#ea....", ".....#d##d##....", ".....#nje#......", "......###.......",
    },
  },
}

JohtoPeople.bugsy = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 50, 35, 38 }, b = { 67, 47, 87 }, c = { 84, 116, 44 }, d = { 106, 84, 72 },
    e = { 89, 61, 125 }, f = { 116, 164, 66 }, g = { 162, 171, 65 }, h = { 134, 101, 186 },
    i = { 178, 155, 136 }, j = { 165, 131, 217 }, k = { 202, 210, 120 }, l = { 219, 175, 144 },
    m = { 199, 174, 252 }, n = { 243, 211, 174 },
  },
  views = {
    {
      ".....eeee.......", "...eejjjjeee....", "..ejjjjjjjhhe...", ".bjjjmjjjjmmjb..", "ajjhjjmmmmmmme..",
      "ahhjjjjmmmmjmje.", "#jjjejjjnnjjjjja", ".ahhjjjnnnbejjb.", "#hhbeehnnnnmbhh#", "#hhhnannnnalehh#",
      ".bbalannnnalabb.", "..h#lnnnnnnn#b..", "...#dlnllnldf...", "..#gf#iiii#fg#..", ".nlndffddkgfkgd.",
      "dnnd#fgnngg#dnld", ".dd#dfggffdd#ad.", "...#dfkkkkkd#...", "...#df#####d#...", "....##....##....",
    },
    {
      "........eee.....", "....bebbjjjeb...", "...bjhejjjjjjb..", "..bmmjhjjjmmmjb.", "..hmmmjjmmmmjhhb",
      ".bhjmmjjjjmjjhba", ".bhhhjjjjjjhhhb.", "bhhehhhjjhhhehhb", "#hhehhhhhhhhehh#", "#hhehhhhhhhhehh#",
      ".#abhhehhhhhbaa.", "...bhhehhhhhb...", "...aaabhhb###...", "..acbc####bcc#..", "dnidbffffffcdn#d",
      "dnlibffffffbdnld", ".aa#cfcbbcfc#dd.", "...#cfniiifc#...", "...#dd####dd#...", "....##....##....",
    },
    {
      "....eeeee......", "...ejjjjje.....", "..bmjjjjjeee...", ".bjmmmjjjjjj...", "bjjjmmmmmhjje..",
      "bjjjjjjhjjjjhe.", "#jehjjjejjjehhe", "#benhjjjbjjehhe", "..dneejjbbbehhb", "..lanbbbehhehbb",
      "..nannehebhb#..", "..lnnnehhb##...", "...dnlb###.....", "....ddle#......", "....dkfdd#.....",
      "...##dnn##.....", "...#ldll#f#....", "....#k##f#.....", "....#ddd#......", ".....###.......",
    },
  },
}

JohtoPeople.whitney = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 65, 21, 32 }, b = { 41, 44, 83 }, c = { 114, 37, 60 }, d = { 21, 64, 139 },
    e = { 151, 53, 72 }, f = { 86, 80, 120 }, g = { 169, 99, 100 }, h = { 217, 85, 101 },
    i = { 180, 134, 145 }, j = { 245, 123, 137 }, k = { 238, 190, 88 }, l = { 214, 163, 165 },
    m = { 251, 196, 201 }, n = { 224, 222, 247 },
  },
  views = {
    {
      ".........cccc.........", ".......cejjjjec.......", "......ajjjjjjjjc......", ".....cjlmmjjjmmjj.....",
      "....cjllmmmmmmllja....", "....#jllljmmmlllj#....", "....#jjlhljjjelhh#....", "ccccajhllmhhhjjhjccccc",
      "ajjjajheimmmmlmhh#jjjc", ".chhl#emmammammealhec.", "..eeh#ammammamm##hhh..", "...eai##mmmmmmm#iac...",
      ".....#ll#gggg##i#.....", "....##ll#cccc#li##....", "....mmg#nniinn#gmmc...", "...emmg#bnalnb#gmmc...",
      "....ec##bbbbbba#cc....", "......#nffffffl#......", ".......#hg###h#.......", "........##...#........",
    },
    {
      ".........cccc.........", ".......ccjjjjcc.......", "......cjhjjjjjjc......", ".....cjmjmjjjmmjc.....",
      "....cjjjmmmmmmmmjc....", "....ajjjjmmmmmjjja....", "....aejjjjjjjjjjeaa...", "cccccecehjjjjjececcccc",
      "cjjhhhkehhhhhhakhehjjc", ".cchhh#ehhhhhhhkehhec.", "..ahha#ehhhhhhh#ahhe..", "...##ac##hhhh###c##...",
      "....###n######nj##....", "....##innnnnnnnj##....", "...cmjebnnnnnn#emmg...", "...cmmc#dnnnnn#emmm...",
      "....cc#gddddddg#ac....", "......#jddddddd#......", ".......#h####h#.......", "........#....#........",
    },
    {
      ".....cccc........", "...ccjjjccc......", "..#jmjjjjhh#.....", ".cjjmjmmjjmmjc...", "#jjjjmmmmmmjh#...",
      "#jjjjjjmmjjjj#...", "#jjhjhjjjjjjh#...", ".#mmhlhmhhhhhc...", ".emlmlhhhhhcccccc", ".emamlhlehlmhhjjc",
      ".lmamllllh#hhhhc.", "..emmllleee#h#c..", "...eell#ee..##...", "....bhmh#........", "...bhmeh##.......",
      "...#nem##f#......", "...#fel##f#......", "....#f##b#.......", "....chhh#........", ".....###.........",
    },
  },
}

JohtoPeople.morty = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 68, 39, 6 }, b = { 64, 46, 54 }, c = { 102, 66, 80 }, d = { 127, 116, 34 },
    e = { 95, 94, 102 }, f = { 107, 74, 146 }, g = { 157, 124, 144 }, h = { 137, 115, 183 },
    i = { 193, 148, 107 }, j = { 168, 144, 219 }, k = { 228, 212, 91 }, l = { 237, 215, 120 },
    m = { 197, 185, 215 }, n = { 241, 193, 171 },
  },
  views = {
    {
      "......###......", ".....#ll#i.....", "....dkkk#k#....", "..#kkkkkkdkk#..", "..#lllkkkkkl#..",
      ".#gelllllllcm#.", ".#hffflllfnfg#.", ".#bggggmfhgg##.", ".biiffffffhiib.", "..#dlbnnncln#..",
      ".dk#l#nnn#l##d.", ".dd#n#nnn#ldd..", "..#f#biiii#f#..", ".#c#hgccegg#e#.", "cni##bmmmm##nnc",
      ".ni#d##b##e#nn.", "...#mcb#cmg#...", "...#cmg#hf##...", "...#g#####h#...", "....#.....#....",
    },
    {
      "......###......", "......#ll#.....", "....bkalkkc....", "...akckkkkla...", "..elkkkkkkkke..",
      ".#jlkkkkkkkkf#.", ".#jfhlkkkkfff#.", ".##ghhhhhhhh#b.", ".aicgeebebgccc.", "..#kkkkkkkkk#..",
      "..##kkkkk#kk#..", "..###jaca#gf#..", "..##fjj#ajff#..", ".##f##jhjj####.", "cnief####ee#nnc",
      "cnn#hhh#eee##nc", "...#ghh#eeg##..", "...###g#jjj#...", "...#c#####c#...", "....#.....#....",
    },
    {
      ".....###.....", "....d#ll#d...", "...dk#klld...", ".dkkkkkkkkkd.", ".fklkkkkklkf.", "#hfllkkkllfh#",
      "#hfffklkffhh#", "#hhhfffhhhh#.", ".ciffffffkd#.", ".cl#nkkdiii#.", ".il#liiidiii#", "..lliiic#ii##",
      "...ccifff#d#.", "...fhhhhhf...", "...#hhf##....", "..#####cc#...", "..##cllcc#...", "..##m##m#....",
      "...#cccc#....", "....####.....",
    },
  },
}

JohtoPeople.chuck = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 24, 24, 32 }, b = { 73, 48, 29 }, c = { 106, 68, 54 }, d = { 124, 111, 54 },
    e = { 147, 88, 61 }, f = { 149, 122, 73 }, g = { 178, 114, 77 }, h = { 188, 146, 113 },
    i = { 222, 163, 132 }, j = { 182, 180, 173 }, k = { 248, 195, 155 }, l = { 223, 198, 178 },
    m = { 250, 209, 177 }, n = { 250, 226, 204 },
  },
  views = {
    {
      "........##.........", "........#h#........", ".......#fff#.......", ".....afffffaeb.....",
      "....#cfmfffkic#....", "....afkkkhkkmf#....", "...#hfeekkkfffh#...", "...ahfbbmkmaahh#...",
      "...ifemammmamefi...", "..ck#eeammmaee#ic..", "..cml#ahhiih##hkc..", ".enmihiahhhbbhhkmc.",
      "cnnnahkkkbkkkh#hnne", ".nnhaikkkkkkkk#hnne", "..cb#bgkkkkkkg##cc.", "...#c#cc#c#cc#e#...",
      "...#ee#######ge#...", "....eggg#c##ggg....", "....#gga...agg#....", ".....##......#.....",
    },
    {
      "........a#........", "........fd#.......", "......cbfffd......", ".....cdffffdc.....",
      "....dffffffffc....", "....ddffffffdd....", "...addddffdddda...", "...adddddddddd#...",
      "...adddddddddda...", "..badbddddddbda...", "..bl#ccddddbb#kb..", ".ekkj#bcdccb#kkke.",
      "cnnjaii#bb#fialnlc", "ekkcakiiikkkkbelkc", "..ieaihkkkkhkbii..", "...#b#a######c#...",
      "...#eaa#####ec#...", "....aeecccceea....", "....aha....fha....", ".....a......a.....",
    },
    {
      "....##......", "....#h#.....", "..cc#ff#....", "..mmhhhhhh..", ".cmmmhhfff#.", "cmmfmfffff#.",
      "cmamm##fff#.", "hkakkhh#ffc.", "#kfffhhfffcc", ".#kffffffh#c", "..#f##c#h##.", "..ch##khc#..",
      ".kkkcmmhc...", "chkkcll#h...", "c#h#kkh#cc..", "##c#kkl#e#..", ".##e#h#ee...", ".##eh#ee#...",
      "...#kkk#....", "....###.....",
    },
  },
}

JohtoPeople.jasmine = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 24, 24, 32 }, b = { 57, 45, 30 }, c = { 68, 67, 78 }, d = { 99, 81, 45 },
    e = { 134, 81, 58 }, f = { 139, 127, 51 }, g = { 131, 108, 88 }, h = { 205, 134, 92 },
    i = { 192, 168, 71 }, j = { 230, 166, 126 }, k = { 187, 181, 167 }, l = { 177, 220, 209 },
    m = { 248, 214, 192 }, n = { 248, 246, 241 },
  },
  views = {
    {
      ".......dddddd.......", "ddd..ddffffffdd..ddd", "#ff##ififffffff##if#", "#ffdd#iiffffifbbdff#",
      "#dfdeffiiffiffdfdfd#", "#gdhhffffiifffehjee#", ".#ehhefmmmmmmfejje#.", "..###dfmjmmjmfe###..",
      "..#cmbmmmmmmmmbjc#..", "...#ejjmammamjje#...", "...#ejjmammanjje#...", "....bdmmmmmmmhdd#...",
      "....#g#jmjjjjnb#....", "....#nn#hhhe#nn#....", "...mmn#hheehj#nmme..", "..emmg#khhjhh#emme..",
      "...ed#mllllllmbee...", ".....#kllllllk#.....", "......#j###jj#......", ".......##..##.......",
    },
    {
      "........dddd........", "ddd...##ifif##...ddd", "#ff#.#fiffffff#.#ff#", "#fff#fiiffffiff#fff#",
      "#df#fffiiffiffff#fd#", "#fd#fffffiffffff#df#", ".##ffffffffffffff##.", "..#ffffffffffffff#..",
      "..#ffffffffffffff#..", "...#ffffffffffff#...", "...##dffffffffd##...", "....#dddddddddd#....",
      "....##dddddddd##....", "...#nk#dddddd#kn#...", "..emjk#kkkkkk#kjme..", "..emme#nnkknn#emme..",
      "...ee#nllnnlln#ee...", ".....#jknllnkj#.....", "......#jj##jj#......", ".......##..##.......",
    },
    {
      ".....dddd.....", "...ddffffdd...", "..dffff###fd..", ".difff#ff#ff#.", ".dfii#fff#ff#.",
      "#jffi#ff#ffdd#", "#mdffeefd#ddd#", "#mmd#h####ddd#", "emjd#hd##dddd#", "emammdddddddd#",
      "jmammjjdddddd#", ".emmjfjddddd#.", "..eeekkddddd#.", "...#hkkddddd#.", "...#hc#d#dd#..",
      "...cem##k#....", "..#lem##l#....", "..#cn##n#.....", "...##jj#......", ".....###......",
    },
  },
}

JohtoPeople.pryce = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 24, 24, 32 }, b = { 46, 44, 57 }, c = { 62, 74, 99 }, d = { 116, 77, 78 },
    e = { 60, 100, 150 }, f = { 100, 103, 117 }, g = { 178, 122, 108 }, h = { 139, 136, 143 },
    i = { 121, 162, 211 }, j = { 234, 178, 146 }, k = { 181, 187, 198 }, l = { 248, 204, 174 },
    m = { 224, 225, 230 }, n = { 247, 249, 251 },
  },
  views = {
    {
      "........ff......", ".......fnf......", ".......nnfff....", ".....ffnnkn.....", "....nnmnnknn....",
      ".cfmnljnnjjnnff.", ".akmllllllllnnb.", "#mnnllllllllnnnb", ".#hhjllllllllh#.", "..bgllallnaljb..",
      "..#gjlalllajd...", "...bjllllljj#...", "....elljjjjf....", "..bfeb#jjjaeeb..", ".bhfaihhh#kabjd.",
      "#bjb#mhhhni#djd.", "#c..emkeekki#a..", ".bi#eekeeiee#...", "..c#dd####d##...", "....##....#.....",
    },
    {
      "........f......", ".......fnf.....", ".....fknnff....", "....ffnnnnf....", "...fnnnnnnnf...",
      ".ffnnnnnnnnnff.", "fkknnnnnnnnnkkf", "#kknnnnnnnnnkk#", ".#kknnnnnnnkk#.", ".fdkkknnnkkkdf.",
      "..d#kkkkkkk#d..", "....##khk##....", "...cik###kic...", "..#iickkkcii#..", ".dcc#iiiii#ccd.",
      ".dj#ciiiiic#j##", "..d#iicccii#dd#", "...cciiiiicc.c.", "...#d#####d#.c.", "....##...##....",
    },
    {
      "....ff.......", "....fnf......", "..fnfnn......", "..fnknnff....", "..nnknnfkf...", ".nnjjnnnnnf..",
      "fnjlllnnnnff.", "djllllnnnkk#.", "dlnaljnkkkkf.", "dllallkkkkkk#", "dljjjjdkkkk#.", ".jjjjjdkff...",
      ".djjj##ff....", "..#d#ii#.....", "..ckkcic.....", "..hkicic#....", "..kk#j#i#....", "..#h#j#i#....",
      "...#ddd#.....", "....###......",
    },
  },
}

JohtoPeople.clair = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 43, 40, 48 }, b = { 23, 72, 90 }, c = { 21, 99, 131 }, d = { 129, 77, 63 },
    e = { 92, 109, 113 }, f = { 37, 133, 165 }, g = { 180, 133, 109 }, h = { 62, 169, 197 },
    i = { 161, 164, 158 }, j = { 227, 200, 95 }, k = { 230, 174, 137 }, l = { 113, 207, 231 },
    m = { 248, 197, 165 }, n = { 241, 215, 198 },
  },
  views = {
    {
      "......cccc......", ".....blhhhb.....", "....bhfebfhb....", "....bcejjbcc....", "...fhcfcffclc...",
      "..bllcllhflllb..", "..#llehlfeehlb..", ".a#fckbhhmkch##.", "#bffikkhhmneffa#", ".hhcikakkakkfhh#",
      "..##kkannakke#..", "...#kmamnamk##..", "....##mmmkk#....", "...#g#gggg#g#...", "..#kdeallee#g#d.",
      ".dkk#cllllf#dkd.", "..#daabllb##d#..", "..###eeffeee##..", "....#ei##ii#....", ".....##..##.....",
    },
    {
      "......bbb......", ".....bhhhh.....", ".....bhhhhb....", "...bbllhhlbb...", "..bhbhlhlbhhb..",
      "..hhbhhhhbhhh..", "..ffbhhhhbbff..", ".#fbfbhhhbfbf#.", "##fbfbfhhbfbf##", "#ff#fbbhfbf#ff#",
      ".##j#ffbbf#j##.", "..#g##fff##g#..", "...#########...", "..#kaeeeeeak#..", ".dk#eeeeeee#kd.",
      ".dk#eaeeeae#kd.", "..#aeaeeeaea#..", "..#aaaaaaaaa#..", "...#f#####f#...", "....##...##....",
    },
    {
      ".............bb....", "............hhhb...", "...b.bhhhbjbhhllb..", "..hhbhbbhhjblhllb..",
      ".bhhfhhhbhfbfllhb..", "blhfhflllbhhbhhhb..", "bhfbnbhhhbhffhhff..", ".bbnnnhhhbfff#fffbb",
      ".bbnnnhhfbfff#ffffb", "..bnanbfffbf#.fffb.", "..dnan#ff#f#....bb.", "..knnnk####........",
      "...dnnkgb#.........", "....ddk##..........", "....bkaaea.........", "....blk#eea........",
      "....b#nn#eea.......", ".....##k#eeea......", ".....#hhb##........", ".....####..........",
    },
  },
}

JohtoPeople.will = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 43, 33, 61 }, b = { 108, 39, 45 }, c = { 89, 59, 126 }, d = { 188, 48, 50 },
    e = { 152, 70, 68 }, f = { 188, 86, 79 }, g = { 180, 121, 108 }, h = { 152, 117, 192 },
    i = { 169, 157, 157 }, j = { 214, 174, 106 }, k = { 181, 143, 215 }, l = { 203, 194, 198 },
    m = { 246, 202, 167 }, n = { 248, 241, 228 },
  },
  views = {
    {
      ".....ccccc.....", "....chhhhhcc...", "..achhhhhchha..", ".ahhhhhhhhhhha.", "ahhhhhhhhchhhh#",
      "ahhhhcchhcchhc#", ".cchchccmcch#h.", ".ah###nnn###ha.", "#hh##nnn#nn##h#", "#hh##n###nn##h#",
      "ac#g###n###g#c#", "a#.#gmmmmme#.##", "..la##amg##a...", ".aagccnnncaeaa.", "egbbcccniccbbee",
      "emj#ccnnmccajme", ".bb#hgjejec##..", "...#eebjbee#...", "...#bb...bbb...", "....#.....a....",
    },
    {
      "......ccc......", "....chhhhcaa...", "...hhkkhhhhh...", ".aahkkhhhhhhha.", ".#hhkhhhhhhhhha",
      "#ahhhhhhhhhhhc#", "#cchhhhhhhhhcc#", "#cchhhhhhhhhcc#", "#cccchhhhhcccc#", ".#ccccccccccc#.",
      "ac##ccccccc##ca", "aa.##ccccc##.##", "...####cc###l..", ".#bj#aa#aabgg#.", "egf#cccccccbege",
      "ejj#ccccccc#jj.", "...#acccccb#...", "...##gc#cd##...", "...###...###...", "....##...##....",
    },
    {
      "....cccc.....", "..cchhhhcc...", "c#hhhihhhhh#.", "#hhhhchhhhh#.", "#hhhhhhhhhhh#", ".chhhhhhhhhh#",
      ".#hchhhhhhhc#", ".echchhhhccc#", ".e####h#cccc#", ".##l##hh#cc#.", ".##n##hh#cc#.", ".j##mjch#c#..",
      "..emjj#h#....", ".....#ec##...", ".....cnec#...", "....#ljeec#..", "....#cjm#c#..", "....#j#####..",
      ".....#aca#...", "......###....",
    },
  },
}

JohtoPeople.karen = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 36, 39, 32 }, b = { 21, 41, 74 }, c = { 121, 72, 60 }, d = { 89, 88, 80 },
    e = { 58, 88, 128 }, f = { 142, 116, 117 }, g = { 77, 130, 191 }, h = { 196, 138, 117 },
    i = { 226, 174, 52 }, j = { 250, 211, 86 }, k = { 143, 186, 226 }, l = { 234, 187, 152 },
    m = { 245, 210, 192 }, n = { 189, 220, 246 },
  },
  views = {
    {
      "....ee..ee....", "...ekkkkkke...", "..ekgekkekke..", "..egeekkkkke..", ".eegnnkkkkee..",
      ".benkkkkkkgbb.", ".#kkeeekeekk#.", "ekkemmmbmeekke", "ekkfmmmmmmfkke", "ekkhmammambkke",
      ".bghmammamfeb.", ".bghmmmmmmlkb.", "#ggchllllhfgg#", ".##laahhhaf###", ".mm#jjiijj#lmc",
      "clh#jjjjjj#hlc", ".cc#jiiiim#cc.", "..#nnnkknn#...", "...#mm##ll#...", "....##..##....",
    },
    {
      "...gg...ggg....", "..gnkg.gkkng...", ".gnnkkgkkknng..", ".knnkkkkkknng..", "eknnnkkkknnnng.",
      "eknnnnnnnnnnnke", "gkknnnnnnnnnkke", "#kkkknnnnnkkkke", "#kkkkkkkkkkkkk#", "#gkkkkkkkkkkgk#",
      ".#gggkkkkkggg#.", ".ggggggkggggg#.", "ggkegggggggagge", ".##ldkkkkkel##.", "clll#gkgggalllc",
      "clh##ggggg##llc", ".c##fmmgmm##cc.", "...#mmmmmmm#...", "....ml###l#....", "....##...##....",
    },
    {
      "..ee..eee...", ".gkkegggge..", "ekkkgkkkee..", "eggkkkknnne.", "egekknkknnke", ".eennngkknk#",
      "..mhenkgkkk#", "#mbmekkkkkk#", "#mbhckkkegge", ".cbnmekg#gge", ".mmmmegg#gkk", ".hmmegg#ggk#",
      ".ccekg#ggg#.", "..#hij#gg#..", "..jich#gg#..", "..jjchg#gg..", "..#n#m#i#e#.", "..#n#h##....",
      "...#jj#.....", "....##......",
    },
  },
}

JohtoPeople.archer = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 35, 24, 35 }, b = { 88, 42, 44 }, c = { 47, 63, 88 }, d = { 116, 80, 80 },
    e = { 66, 97, 127 }, f = { 117, 118, 136 }, g = { 87, 138, 164 }, h = { 191, 144, 125 },
    i = { 117, 188, 203 }, j = { 179, 176, 187 }, k = { 232, 185, 156 }, l = { 203, 205, 216 },
    m = { 246, 212, 187 }, n = { 240, 240, 248 },
  },
  views = {
    {
      "....ee.eeee...", "...giieiige...", "..iiiiiiiiie..", "..iiiiiiiiie..", ".eiiiiiiiiiie.",
      ".eiimggigliie.", ".eimmgggjmmie.", ".eimmmmmmmmie.", ".#jmmmmmmmmk#.", ".#kmmammammk#.",
      "..hknammajk#..", "..ahmkkmmmk#..", "...ahkkkkda...", ".amnjdhhdjnm..", ".alnnl##llnddd",
      "dka#fnnnlfaakd", ".dajffffffjdd.", "...flnnnnlf...", "..ajkc..djj...", "...##....##...",
    },
    {
      "....ee.eeee...", "...eigiiiie...", "..iiiiiiiiie..", "..iiiiiiiiie..", ".eiiiiiiiiiie.",
      ".eiiiiiiiiiie.", ".eiiiiiiiiiie.", ".eiiiiiiiiiie.", ".cgigiiiigicc.", ".bkgggiigggkb.",
      "..bfggggggf#..", "...#gggege#...", "...laccccaa...", ".#nnnffffnn#..", ".#nannnnnncnd.",
      "bkkcfnnnnfcdkd", ".d#jjffffjj#d.", "..#fnnnnnn##..", "..#fla..dlf#..", "...##....##...",
    },
    {
      "....eee.....", "..eeiiiee...", ".eliiiiiie..", ".#iliiiliie.", "#iiiilliiie.", "#igmiiiiiiie",
      ".dmmgiiiiige", "#mmmmgiiigg#", "#mammggigge.", "dmammgmggg#.", "dm#mmhmgg#..", "dmmmmhhge...",
      ".ddmhhg#....", "...cclc#....", "..clenl#....", "..cnenle#...", "..##mm#c#...", "..#c####....",
      "...#jff#....", "....###.....",
    },
  },
}

JohtoPeople.ariana = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 50, 37, 43 }, b = { 96, 20, 33 }, c = { 82, 64, 82 }, d = { 155, 30, 46 },
    e = { 93, 74, 99 }, f = { 135, 72, 65 }, g = { 162, 111, 105 }, h = { 206, 74, 100 },
    i = { 121, 122, 150 }, j = { 220, 157, 139 }, k = { 175, 177, 197 }, l = { 201, 204, 226 },
    m = { 246, 210, 186 }, n = { 232, 231, 233 },
  },
  views = {
    {
      ".....bb......", ".....bdb.....", ".....bbbb....", "...bbdbddb...", "..bdddddddd..", ".bddddddbddb.",
      "bdddddddbdddb", "bdddjddbjdddb", "bddmmddbmmddb", ".bdmambmamdb.", ".afjammmajfb.", "bbgm#mmmamfbb",
      ".b#jmmmmmgab.", "..##mjjjg#a..", ".#gnnjaannj#.", "cjjinnnnneajf", ".gaeliiiil#c.", "..aeinnnnea..",
      "...gjeeejea..", "....#...#....",
    },
    {
      ".....bbb.....", ".....bdbb....", ".....bddb....", "...dddbdbb...", "..ddddddddd..", ".bddddddddd..",
      "bdddddddddddb", "bdddddddddddb", "bdddddddddddb", ".bdddddddddb.", ".bddddddddd#.", "b##dddbddd##b",
      "bddddbbbddddb", ".#ddbeeeb#d#.", ".a#lnlllllaa.", "djgannnnlajjd", ".g#kiiiiil#d.", "..#ennnnna#..",
      "..ajjeeeja#..", "....#...#....",
    },
    {
      "....bb......", "...bdb......", "..bddbb.....", "..bddbdbb...", ".bdddddddb..", ".bhdddddhhb.",
      "bddhhhdhhdd.", "bddbbddddddb", "bdbmjbddddb#", ".bmambdbdbb#", ".fmambdbbbb.", ".fm#mbjjbb#.",
      "..gmmjjbbbb#", "...fjc##bb#.", "....e#ee##..", "...elani#...", "...a#mm##...", "...aebb#e#..",
      "....#ccc#...", ".....###....",
    },
  },
}

JohtoPeople.petrel = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 30, 24, 32 }, b = { 56, 35, 69 }, c = { 65, 68, 70 }, d = { 109, 70, 62 },
    e = { 129, 78, 70 }, f = { 98, 86, 111 }, g = { 169, 114, 102 }, h = { 135, 111, 142 },
    i = { 138, 97, 164 }, j = { 200, 155, 136 }, k = { 179, 149, 198 }, l = { 230, 177, 157 },
    m = { 206, 196, 213 }, n = { 249, 216, 191 },
  },
  views = {
    {
      ".....hhbf.....", "...kkkkkkch...", "..bkkbkkkakb..", "..bkkbkkkbkb..", ".bkkbkkkckkkb.",
      ".bhhbkhhlnhhb.", ".bhhnbklnnnhb.", "..bhnnblnnnb..", ".engnnnnnnnne.", ".engnannannge.",
      "..ggnannanng..", "...#lnnnnn#...", "...#jlllll#...", "..ggcjghjcgg..", ".mmacga#ccagm.",
      "cmmacjeegcammh", ".b##cjjjhcc#b.", "...#ac##b##...", "...#h#..#jh...", "...##....##...",
    },
    {
      "......ff......", "....iikki.....", "...kkhkkkbh...", "..bkkikkkbkb..", "..kkkikkbkkk..",
      ".bkkbhhbbkkkb.", ".bkkkbbkkkkkb.", ".aikkkkkkkkib.", ".aiikkkkkiih..", ".dliiiiiiiild.",
      ".daiiiiiiiaad.", "..m#iiiiii#b..", "...a#ibbi##...", "..ddccccccgg..", ".blcccccccclb.",
      "bmk#ffffff#kmb", ".b#ccmmmmbcab.", "...ccc#bbbb...", "...#g#..#gd...", "....#....#....",
    },
    {
      ".......cc..", "...bbbdkkc.", ".fhkkkkbkc.", "fkkhkkhhb..", "fkhkkhkkkf.", "fhkhkkkkkh.", ".hnhkkkkkk#",
      "ennnkkkkkh#", "#nanhkkkhh#", "#nanhhhhh#.", "ennnhnhhh#.", "ennnnjhh#..", ".ennjhhf...", "..hejb#....",
      "..#gbk#....", "..bjbkb#...", "..bi#ni#...", "..#ik###...", "..#kkk#....", "...###.....",
    },
  },
}

JohtoPeople.proton = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 28, 27, 35 }, b = { 67, 68, 74 }, c = { 88, 92, 98 }, d = { 47, 128, 120 },
    e = { 73, 151, 149 }, f = { 136, 129, 130 }, g = { 193, 159, 93 }, h = { 94, 193, 178 },
    i = { 177, 185, 132 }, j = { 209, 152, 135 }, k = { 180, 168, 168 }, l = { 129, 209, 197 },
    m = { 244, 212, 186 }, n = { 232, 216, 219 },
  },
  views = {
    {
      "......ccbb.....", "....bcccccb....", "...bcccccccba..", "..#bcccccccbb..", ".b#bcccccccbb#.",
      ".abbcccccccbab.", "clebbcccccbb#ld", "deeabbcccbbaeed", ".deeabbbbbbllb.", "..bdkjjjjfkcb..",
      "..#ejammmajcj..", "...ajammmajb...", "...#ammmmj##...", "...ccbjjjbccb..", ".ancafccbf#cn..",
      ".bnnafcccf#fnb.", "..b#bbkkkbb#b..", "...#aabbbaa#...", "...#fk#.#kk#...", "....##....#....",
    },
    {
      "......bbb......", "....bcccccb....", "...bcccccccb...", "..abcccccccba..", "..abcccccccba..",
      ".babcccccccbab.", "bh#bbcccccbb#hb", "bhhhbbcccbbahhc", ".bhebbbbbbbehb.", "..beeeeeeeebc..",
      "..jaeeeeeee#j..", "...feeeeeeef...", "...#a####i##...", "...bbbgggbbb...", "..jjbbbbbbbjj..",
      ".bnkacbbbcakkb.", "..a#bbnnnbbaa..", "...abbbbbbba...", "...ajf#.#ffa...", "....##...##....",
    },
    {
      ".......bbb....", "....bbbcccbb..", "..bbcccccccb..", ".bccccccccccb.", "bccccccccccbb.",
      "bbccccccccbbb.", ".bbbbbbbbbbbbb", "..bbbbbbbbbbeb", "..ccbbbbbeleb.", "..mamdeleleb..",
      "..mammbcceeb..", "..mmmmmjeeb...", "...jmmjeeb....", "....###b#.....", "....#baca.....",
      "...#fbbca#....", "...#k#mm##....", "...#bb##a#....", "....#cbb#.....", ".....###......",
    },
  },
}

JohtoPeople.eusine = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 50, 38, 19 }, b = { 71, 59, 71 }, c = { 102, 75, 25 }, d = { 109, 87, 102 },
    e = { 147, 121, 53 }, f = { 176, 152, 70 }, g = { 156, 136, 119 }, h = { 170, 95, 159 },
    i = { 177, 168, 176 }, j = { 219, 178, 132 }, k = { 207, 137, 193 }, l = { 202, 201, 206 },
    m = { 248, 209, 167 }, n = { 240, 241, 244 },
  },
  views = {
    {
      ".....eeee.....", "...affcfffc...", "..#fffccfff#..", ".#ffffcfffff#.", ".#ffffcfcfff#.",
      "#fffffcfcffffa", "#ffmmmcccmmffa", "#eemmmammmmffa", ".ammmmmmmmmmc.", ".ajmmammamjgc.",
      "afajmammamjg..", ".agjmmmmmmj...", "..agejjmjecb..", ".#ilhaffaalg#.", "#mgahkdhkhbdi#",
      "#md#bkdbkb#gi#", ".b#bbb##bbd#d.", ".b###d##d###d.", "..##i#..#ii#..", "....#....##...",
    },
    {
      ".....cc......", ".....cfc.....", "...ccfefcc...", "...fffcfffa..", "..fffffffff#.", ".#fffffffff#.",
      "#fffffffffff#", "#fefffffffef#", ".ceeffffeeec.", ".ceeeeeeeefc.", ".cceeeeeeefc.", "...eeeeeca...",
      "..bb#eee#ib..", ".bnnn#eb#nib.", ".bainnllnl#a.", "afbnnnnnllafb", ".abnnnnnnnia.", "..##nnnnn##..",
      "..#g#####f#..", "...##...##...",
    },
    {
      ".....ccc.....", "cc.ccffecc...", "cfefffffffc..", "cffeffffjfc..", "cfcfcffjfffc.", "cffmjefffee#.",
      "cemmmeefeff#.", "cfmmmjceeee#.", ".cacmmeeeee..", ".cagmmemceec#", ".cm#mmjjcece#", ".emmmmjeece#.",
      "..cmmjde###..", "...chinib....", "..bhdblmlb...", "..bddbdmmb...", "..#dii#immb..", "...#####mbb..",
      "...#ddl#b....", "....###......",
    },
  },
}

JohtoPeople.kimono = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 37, 42, 38 }, b = { 113, 51, 34 }, c = { 72, 79, 71 }, d = { 71, 160, 32 },
    e = { 163, 51, 53 }, f = { 104, 107, 120 }, g = { 130, 145, 66 }, h = { 230, 77, 66 },
    i = { 230, 150, 123 }, j = { 236, 200, 74 }, k = { 187, 176, 176 }, l = { 233, 224, 132 },
    m = { 251, 221, 200 }, n = { 252, 247, 241 },
  },
  views = {
    {
      "........aaa........", ".......ccfca.......", "......fffffff......", ".....afhhhhhfa.....",
      "...aacjhfacjiaaa...", ".eaajaccgggcfcjhab.", "b#afaafknnngaaafh#b", ".bgagacnnnnmagcajb.",
      ".ba#fanknnninafc#b.", "...#fbmannnamccc#..", "...##bnannnama##...", ".....#mmnnnmm#.....",
      "......#iiiii#......", "......##hhh##......", ".....bhheeehhb.....", "....bhheeieeheb....",
      "...ahhhihhhihhha...", "...agefgggggghac...", "....aa#ac#caa##....", "........#.##.......",
    },
    {
      "........aaa........", "......afffffa......", "....#afffhffff#....", ".###j#ffhhhhfag###.",
      "bjj#j#glaaajgah##jb", "bbbaacfccddaffa#jbb", ".bb#ffcf#l#faff##b.", "...#cafffhfff#c##..",
      "...#a#fffgffa#a#...", "...#aaaaadaaa#a#...", "....##aa#a#aaa#....", "......#aa#aa#......",
      "......b#kkk#a......", ".....bhhnnnhhb.....", "....ahhaabbahha....", "....ahhadddahhb....",
      "...#hhhadddahhh#...", "...##ccadhdabh##...", "....acaa#daaccc....", ".......##.##.......",
    },
    {
      ".........aaa..", "....hhaaacgca.", "..acahcccagaa.", ".acccjhccaacca", ".accchjcccacca",
      ".baccchcacacaa", "bmmaccijhbaaa.", "bmmmaanh#jba..", "bmfmacaajbba..", "bm#mgacabbc...",
      "bmmimaaaaa....", ".hmmiaaaa.....", "..bbaaa.......", "..bghba.......", ".bhhagga......",
      ".bhhagga......", ".beeagjga.....", ".bgecjgga.....", "..#hhbaa......", "...###........",
    },
  },
}

JohtoPeople.sage = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 39, 24, 30 }, b = { 64, 49, 77 }, c = { 104, 50, 44 }, d = { 123, 61, 59 },
    e = { 95, 78, 120 }, f = { 182, 126, 101 }, g = { 142, 126, 146 }, h = { 172, 153, 155 },
    i = { 222, 160, 132 }, j = { 240, 183, 147 }, k = { 202, 188, 182 }, l = { 186, 197, 208 },
    m = { 250, 212, 187 }, n = { 255, 249, 241 },
  },
  views = {
    {
      ".....ddddd.....", "....diiiiid....", "...cimmmmmmd...", "..cmmmmmmmmmd..", ".#immnnmmmmmi#.",
      ".#jmmmmmmmmmi#.", "c#immmmmmmmmiic", "ciimmimmmimmiic", ".aimmmmmmmmmi#.", "..cmaammmaamc..",
      "..#mmmmmmmmmc..", "...#immmmmj#...", ".aa#f#jjjadeaa.", ".beeegbbbgbeeb.", "dmkbeehbheebmmc",
      "dmkbeebgbebbbdc", ".dfbbbbbebbbdd.", "...##beeeb##...", "...#k#####k#...", "....#.....#....",
    },
    {
      ".....dddd.....", "...ddimmmdd...", "..dinmmmmmid..", "..dmnnmmmmmd..", ".dmmmmmmmmmmd.",
      ".#mmmmmmmmmma.", "djmmmmmmmmmmjd", "diimmmmmmmmijd", ".#iimmmmmmii#.", "..diiiiiiiid..",
      "..#diiiiiid#..", "..aebddddbea..", ".aeeeeeeeeeeb.", "beeaeeeeeebeeb", "dmaeeeeeeebamd",
      "diaeeeeeeeeaid", ".dbeeeeeeeebd.", "..#aabbbbaa#..", "..#be####eb#..", "...##....##...",
    },
    {
      "....dddd....", "...cfmmid...", ".ccmmmmmmc..", ".dmmmmmmmmd.", "cfmmmmmmmmmc", "cmmmmmmmmmmc",
      "cmmmmmmmmmmc", "cmmmmmmmmjia", "af#fmmmmjja.", "djjiffjjfia.", "cjjjjjjffa..", ".cijjfcca...",
      "..adgeee#...", "...ggeee#...", "..bebbee#...", "..bbbbee#...", "..#biibb#...", "..#bbibb#...",
      "..##llbb#...", "....###.....",
    },
  },
}

JohtoPeople.kurt = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 37, 47, 52 }, b = { 68, 72, 77 }, c = { 47, 77, 110 }, d = { 132, 85, 76 },
    e = { 98, 100, 106 }, f = { 86, 118, 160 }, g = { 165, 123, 104 }, h = { 146, 138, 140 },
    i = { 109, 151, 200 }, j = { 212, 160, 136 }, k = { 187, 182, 180 }, l = { 200, 204, 227 },
    m = { 246, 213, 190 }, n = { 238, 239, 246 },
  },
  views = {
    {
      ".......bbb.......", "......blnnn......", ".....alnnnnb.....", "....bllnlllnb....", "....nmmlllkmna...",
      "...bmmmmmmmmma...", "...nmmmmmjmmma...", "..bmmjmjmjnhmj#..", "..kbbmmmmmmmd#a..", "...abmammmam#la..",
      "..aanmamjmannaa..", ".aciinammmdcffca.", "#afffcc###accffbb", "dmaabicaabcicaamb", ".dbaiccdddcciidd.",
      "...iiiieeeiiii...", "...cffi###fccca..", "...eeeabbbabbea..", "...a#nbbbb#ln#...", "....##.....##....",
    },
    {
      ".......hhh.......", "......hnnnh......", "....hhnnnnnhh....", "....hnhlkkhnh....", "...hnnnhhhnnnh...",
      "...bnnnnnnnnnb...", "..hmknnnnnnnkmh..", "..ajkknnnnnkkja..", "...hkkkkkkkkkh...", "...ahkkkkkkkha...",
      "..ccabkkkkkaafc..", ".cffccaaaaaccffc.", "cfffcfcccccfcffcc", "dmfcfffffffffcfmd", ".dcifffffffffiad.",
      "..acffcfffcffca..", "..acfffffffffca..", "...#aacccccaa#...", "...#ee#aaa#ee#...", "....##.....##....",
    },
    {
      "...bb......", "..bnnn.....", "..nnllhka..", ".nlnennnn..", ".aehhnnnnn.", ".amjnnnnnl#", "bmmmmnnnll#",
      "bmammkkkll#", "bmammmgell#", "bmmmmmgel#.", ".ammjallll#", "..aaffb####", ".#caffc##..", ".#cbfccc#..",
      "#mbaacccb..", "#jhhamcck..", ".#ff##bc#..", ".#ebffbb#..", "..e#hll#...", "....###....",
    },
  },
}

JohtoPeople.dragonMaster = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 45, 34, 42 }, b = { 64, 53, 73 }, c = { 127, 62, 57 }, d = { 92, 72, 105 },
    e = { 191, 146, 32 }, f = { 165, 116, 94 }, g = { 132, 118, 141 }, h = { 208, 143, 120 },
    i = { 188, 156, 154 }, j = { 171, 160, 199 }, k = { 219, 170, 146 }, l = { 195, 193, 225 },
    m = { 249, 212, 186 }, n = { 245, 248, 250 },
  },
  views = {
    {
      ".....ccccc.....", "....chhhhhc....", "...ckmmmmmkk...", "..cmmnmmmmmkc..", ".#kmmnmmmmmmk#.",
      ".#mmmmmmmmmmm#.", ".#mmmkkkkkmmm#.", "a#mnnnmmmnnnm#a", "akhnllkkklllfka", "affkg#kkk#kkffa",
      ".#bkkhnnlhhka#.", ".ddnlnnllnlldd.", "dddnnnjjjnnlddd", "ddddnjnnnjndddd", ".#bdglllllgdb#.",
      ".#bbbgjjjjdbb#.", "..#bbbgjgbbb#..", "...#babbbbb#...", "...#ae###e##...", "....##...##....",
    },
    {
      ".....ccccc.....", "...ccmmmmmcc...", "..cmmmmmmmmmc..", "..cmnnmmmmmmc..", ".cmmmmmmmmmmmc.",
      ".cmmmmmmmmmmmc.", ".ammmmmmmmmmma.", "chhmmmmmmmmmhhc", "chchmmmmmmmhchc", ".#chhhhhhhhhc#.",
      ".b#chhhhhhhc#b.", "addaacccccaadda", "addddaaaaadddda", "bddadddddddadda", ".#ddcdddddcdd#.",
      ".#dch#ddd#hcd#.", "..###ddddd###..", "...#b#####b#...", "...#bb###bb#...", "....##...##....",
    },
    {
      ".....ccccc.....", "....ckhhhhc....", "...cmmmmmmmc...", "..cnnmmmmmmmc..", ".cmmmmmmmmmmkc.",
      ".cmmmmmmmmmmkc.", ".cfmmnmmmmmmkc.", ".cfnnnmmmmmhhc.", ".kknnjmmkkkhhc.", ".ln#jfkccchhc..",
      "jnnnnnickchh...", "lljnnnickaa#...", ".jnlnnidbbdd#..", ".jjljjddddddb#.", "..jjjdddbbdbba#",
      "...jjbddbbbakk#", ".....#bbbaaa###", "......###acc##.", "........#hh#...", ".........###...",
    },
  },
}

JohtoPeople.elm = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 69, 69, 79 }, b = { 112, 55, 53 }, c = { 86, 98, 46 }, d = { 92, 92, 100 },
    e = { 144, 92, 49 }, f = { 125, 138, 70 }, g = { 200, 147, 80 }, h = { 152, 148, 156 },
    i = { 98, 183, 192 }, j = { 238, 171, 131 }, k = { 247, 234, 106 }, l = { 203, 200, 216 },
    m = { 254, 214, 178 }, n = { 248, 248, 248 },
  },
  views = {
    {
      "...eee..e......", ".eeeggebgeb....", ".eggggggggge...", "bggggjgggjgggb.", "beggeeggegegeb.",
      ".#eemmgemmmee#.", "bmemmmmmmmmmemb", "bjbmggmmmggmbjb", ".bjbn#mbm#nbjb.", "..bjh#eme#hjb..",
      "...bjmmmmmjb...", "..albjmjmjbla..", ".annlabbbblnna.", "alnlhniiinhlnla", "bmjdnlkkklndjme",
      ".bblnliiilnlbb.", "..#hnnfffnnh#..", "..#cfcc#ccfc#..", "..#beb#.#bee#..", "...###...###...",
    },
    {
      "......e..eee...", "....begbeggeee.", "...eggggggggge.", ".bgggjgggjggggb", ".beggggggggggeb",
      ".#eegggggggee#.", "bmbeegggggeebmb", "bjbeeeeeeeeebjb", ".bbeeeeeeeeebb.", "..#beeeeeeeb#..",
      "...#beeeeeb#...", "..alabbbbbdla..", ".annlllllllnna.", "blnhnnnnnnnhnld", "bmjdnnnnnnndjmb",
      ".bblnnnnnnnlbb.", "..#clnnnnnlc#..", "..#ffcccccff#..", "..#bbb#.#bbb#..", "...###...###...",
    },
    {
      "...ee..bb.....", ".eeegebgeb....", ".ejgggggggeb..", "eggegeggggggb.", ".bemmjeggggee#",
      ".bmmmmjeeeeee#", ".bmggmjebbeee#", ".bm#nbbbjjbe#.", ".ee#lmjejjbe#.", ".bmmmmjjjbe#..",
      "..bjjjjjbb#...", "...bbbbbla....", "....dnlnlna...", "...aildnnda...", "...akndnnda...",
      "...ainbmjbla..", "....#flbblla..", ".....#cff##...", "....#bbbb#....", ".....####.....",
    },
  },
}

JohtoPeople.silver = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 24, 24, 32 }, b = { 52, 28, 76 }, c = { 113, 14, 34 }, d = { 123, 60, 63 },
    e = { 185, 30, 48 }, f = { 74, 63, 136 }, g = { 164, 78, 64 }, h = { 90, 86, 160 }, i = { 231, 70, 56 },
    j = { 186, 116, 96 }, k = { 225, 146, 116 }, l = { 254, 133, 103 }, m = { 238, 166, 134 },
    n = { 254, 214, 181 },
  },
  views = {
    {
      "......cc.....", "....ccicc....", "..cciieiicc..", ".ceiiiiiiiec.", ".ciliiiiilic.", "ceiiliilleiec",
      "ceeicciiiieec", "ceeekkcciicec", "ceeckkkkcieec", ".cegannnacec.", ".cemannnamec.", "cecknnnnnkcec",
      ".cc#jmmmjacc.", "..#fbbcbbf#..", ".#fbffeffbf#.", "dmj#ffeff#jmd", ".d#beefeeb#d.", "..#ffb#bff#..",
      "..#cc#.#cc#..", "...##...##...",
    },
    {
      "......cc.....", "....ccicc....", "..cciieiicc..", ".ceiiiiiiiec.", ".cliiiiiiilc.", "ceiiiiiiiiiec",
      "ceeeiiiiieeec", "ceeeeeeeeeeec", "ceeeeeeeeeeec", ".ceeeeeeeeec.", ".ceeeeeeeeec.", "ceeceeeeeceec",
      ".ccceeceeccc.", "..#fccfccf#..", ".#fbfffffbf#.", "dkaefffffeakd", ".d#feeeeef#d.", "..#ffb#bff#..",
      "..#cc#.#cc#..", "...##...##...",
    },
    {
      "..cccc......", "..ciiicc....", "...ceiiicc..", "..ciiiiiiic.", ".cliiiilliec", "ceciiileeeec",
      "cemciiieeeec", ".cmmciieeeec", ".dnanciceeec", ".dnanciceec.", ".dnnnkceeec.", "..dnnkceeeec",
      "...ddbh#ecc.", "...#cbhh#c..", "...#f#fh#...", "...#fdmm#...", "...#edddd...", "....#ff#....",
      "...#ccc#....", "....###.....",
    },
  },
}

JohtoPeople.dragonite = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 49, 33, 21 }, b = { 68, 44, 23 }, c = { 49, 62, 56 }, d = { 104, 71, 38 },
    e = { 40, 113, 90 }, f = { 92, 90, 74 }, g = { 141, 91, 42 }, h = { 192, 124, 58 }, i = { 149, 138, 128 },
    j = { 221, 140, 61 }, k = { 208, 163, 97 }, l = { 237, 181, 84 }, m = { 231, 198, 141 },
    n = { 250, 248, 240 },
  },
  views = {
    {
      "...........aaaaa...........", ".......aaaahkakkaaaa.......", ".......ann#bagbb#nna.......",
      "........##klblalk##........", ".....aa.#hgklllkgh#.##.....", "...##hlaahlglllblh#akka#...",
      "..akkeeaahlllllllh##eekk#..", ".akeeeeahmlllllllkhaeeeekb.", "#hfeeeechnbhllllankceeeeck#",
      "a##eeeeckn#hllllankceeee###", "...##cec#kmllllllkaccc##...", ".....#ac##lllllll##c##.....",
      ".......#h##kglgk#bk#.......", "......akkha#####bkhka......", ".....aklhbhhmmmkhbhkka.....",
      ".....akkb#hkkkkkh#gkka.....", "......###hkkmmmmkha##......", ".....bhhghkkkkkkkhhhha.....",
      ".....ahhhhkmmmmmkhhhha.....", ".....ahhhhhkkkkkghhhha.....", "......aggggbhhhabgggb......",
      ".......aaa#.###.#aaa.......", ".......#hf#.....#fh#.......", "........##.......##........",
    },
    false,
    {
      "......#................", ".....aha...............", "....bkldba.............",
      "...bhlk##h#...bb.......", "...allammak#..dd#a.....", "..#kllh#aakg..###f#....",
      "..ahlifllllja.#la##a...", ".#lllilllllj#.#la#hbb..", "#llllllllllja.#heeehb..",
      "#lll#nllljjjh#heeeeeka.", "#mll#nllljjjj#heeeeeka.", "..kmlllljjjjjheeeeeebh#",
      "..#ikklgjjjjjheeee###h#", "....##ajjjjjjg####...##", ".....gkjjgjjjjjh.......",
      "....dmmjgjjjjjjjgg.....", "....bnmajjjgjjjjjhha##.", "....bmmajjgjjjjjjjjkha.",
      "....bmmk#ajjjjjjjjk##..", ".....akm#ljjjgjjkaa....", "......bbikjjghbbb......",
      ".........#kkdb.........", ".........##bba.........", ".........ahhb..........",
      "..........dd...........",
    },
  },
}

JohtoPeople.ampharos = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 76, 26, 0 }, b = { 44, 45, 37 }, c = { 88, 67, 11 }, d = { 61, 65, 61 },
    e = { 138, 95, 23 }, f = { 107, 93, 59 }, g = { 151, 127, 61 }, h = { 204, 161, 41 },
    i = { 150, 149, 137 }, j = { 204, 180, 92 }, k = { 245, 223, 77 }, l = { 197, 195, 186 },
    m = { 246, 230, 120 }, n = { 243, 246, 236 },
  },
  still = {
    ".ddd..ff...dd...", ".bfmbfkkkfmgb...", "..ehdkkakchh....", "...ddmaeakdd....", "....#naammd.....",
    "....##kkmj......", ".....mkkk#......", ".....#mkm.......", ".....ihcc...aa..", ".....hhahl.#aa..",
    "....ckcnekd.b...", "....#kcnmmbbi...", "...#haenfch#....", "...#hgnnljf#....", "....##bbb##.....",
    ".........#......",
  },
}

JohtoPeople.dratini = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 20, 26, 48 }, b = { 77, 24, 24 }, c = { 31, 43, 84 }, d = { 125, 32, 46 },
    e = { 50, 65, 116 }, f = { 94, 113, 172 }, g = { 152, 101, 138 }, h = { 120, 137, 192 },
    i = { 146, 163, 230 }, j = { 186, 189, 203 }, k = { 220, 220, 224 }, l = { 235, 238, 242 },
  },
  still = {
    "..........#.....", "..#l.....#l#....", "..#lceee.#k#....", "..#lciiiakk#....", ".#klciiialk#....",
    ".#jaiillicj#....", "..aaiiiiihac....", "..c##fff##j.....", "...cblllbda.....", "...cjllljga.....",
    "....caajea.fce..", "...chjjiehffe...", "...cikkiehffe...", "...ckkkkihhc....", "....#jjjj#......",
    ".....###........",
  },
}

JohtoPeople.redGyarados = {
  dull = true,
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 81, 25, 14 }, b = { 138, 38, 23 }, c = { 103, 59, 47 }, d = { 196, 59, 32 },
    e = { 147, 104, 37 }, f = { 49, 123, 156 }, g = { 174, 95, 74 }, h = { 141, 118, 111 },
    i = { 241, 107, 52 }, j = { 202, 142, 81 }, k = { 191, 147, 148 }, l = { 202, 186, 187 },
    m = { 140, 214, 222 }, n = { 255, 255, 255 },
  },
  still = {
    "...........##...................", "...........#a#.....##...........", "...........#gd##.#dk#...........",
    ".........##ajj#g#adl#...........", "........#d#gjj#ii#dh#a..##.##...", ".......#dddak#iidc#ag#..#i#bd#..",
    ".......#ddddk#iddd#ag...#i##d#..", "......#dd#####ddddg##...aig#d#..", "......#d##iiid#dddd#g#..#id#d#..",
    ".......#ddiiidd#ddd#j#...aiibk..", "......#dddi#gddd#d#dd#a..#idbk..", "......#ddd#d#ddd###ddag#..#bbb..",
    ".....##ddd#d#ddb##eedcd#..#bbb..", "..####d##j#d#d##bc###jbd..##bb..", "..#db##dd##d##dd###b#jdd#.#lab..",
    "..###ad#ii#dadi#dd###jdd#.##b#..", "..#k#b#j#ddddj#ibb#k#cdd#agda#..", "..#k#bbbiacdd#jdbb#k#dd#n#kca#..",
    "..#g#bbbgjaaajgbbba#cdd#n#kkbc..", "...####ddjjkjjbbb##eebbkn#a#da..", "...#kk#ejjjeejjbalk##ab#n##da#..",
    "....####eeeeeee##aagggbb#ddba#..", ".......#eeeeeee#eeggjc#b#ddb#...", ".......#eeeeeee#eeegda#ba#db#...",
    "..#k.cc.#ggkkg#e#ee##bbb##d#....", "..#mgc.##ggggg#ee#hh#bb#m#b#....", ".#mnm.#.#gnnng#eee##a#mnnm#.....",
    "#mnnnmmmnnmmmmmmmmnnmmnnnnm#....", ".##mmnnnnnnnmmnnnnnnnnnmm##.....", "...##ffmmmmmmmmmmmmmmff##.......",
    ".....##ffffffffffffff##.........", ".......##############...........",
  },
}

return JohtoPeople
