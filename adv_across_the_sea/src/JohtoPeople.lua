-- Johto's people on the map, as tall as FireRed's: PROF. ELM, SILVER, the GYM
-- LEADERS, WILL and KAREN, TEAM ROCKET's chiefs, those of the towns, and some
-- POKéMON.  They were made for this mod after HeartGold and SoulSilver, and no
-- file of a game is here.  What the fields are is written in src/JohtoCast.lua,
-- which has them too.
local JohtoPeople = {}

JohtoPeople.falkner = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 16, 24, 41 }, b = { 24, 57, 90 }, c = { 90, 49, 57 }, d = { 32, 65, 115 },
    e = { 32, 74, 131 }, f = { 41, 106, 156 }, g = { 41, 123, 180 }, h = { 205, 131, 106 }, i = { 82, 189, 197 },
    j = { 98, 172, 222 }, k = { 222, 156, 139 }, l = { 205, 205, 230 }, m = { 255, 213, 180 }, n = { 246, 246, 255 },
  },
  views = {
    {
      ".....bbbb......", "...bbggggbb....", "..bgggggeegbb..", "..bjjggggegga..", ".bggjjgggggjgb.",
      "bggeggggggjgg#.", "bgeggggggeggea.", "#beggeggekdgeb.", ".aeggegdkkdgbfb", ".#egeebmm#mdd##",
      "..#dbbmmmbmk#..", "...#hmmmmmh#...", "..#iachhhcai#..", ".aiigldhblgiia.", "cmbfindddnifdkc",
      "cmk#indddni#kmc", ".cc#nn###nn#cc.", "...#ddb#ddd#...", "...#nb###bl#...", "....##...##....",
    },
    {
      "......bbbb.....", "....bbggggbb...", "..bbgeegggggb..", "..ajgdggggjjb..", ".aggjjgggjjggb.",
      ".#ggggggggggggb", ".#egggggggggdgb", ".beegggggggeda#", "bfeeeegggeeee#.", "##beeeeeeeeee#.",
      "..#eeeeeeeee#..", "...#beeeeeba...", "..#iibebebii#..", ".aiifibibifiic.", "ckdfiiiiiiifbkc",
      "cmk#liiiiil#kmc", ".cc#bnnnnna#cc.", "...#edd#ddd#...", "...#nd###dn#...", "....##...##....",
    },
    {
      "......bbbb......", "....bbggggbb....", "...bggggeeggb...", "..bjgggggggjgb..", ".bggjggggjjgggb.",
      ".aggggjggggggeb.", "#fggegggeggggea.", "#egekeggdgggeeb.", "#eedkdggeeeeeee#", ".#dm#mdgemeed##.",
      "..bmbnkddmded#..", "...cmmkkkddd#...", "....cccbfad#....", ".....bjfiga.....", "....anbii##.....",
      "....bncbbcf.....", "....ancmmcl#....", ".....#dccd##....", ".....#lef#......", ".....####.......",
    },
  },
}

JohtoPeople.bugsy = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 41, 98, 65 }, b = { 74, 49, 106 }, c = { 90, 57, 123 }, d = { 139, 74, 65 },
    e = { 123, 139, 74 }, f = { 189, 123, 90 }, g = { 131, 98, 189 }, h = { 172, 205, 98 }, i = { 164, 131, 222 },
    j = { 230, 164, 131 }, k = { 246, 238, 74 }, l = { 197, 172, 255 }, m = { 255, 213, 172 }, n = { 255, 246, 238 },
  },
  views = {
    {
      ".....cccc.......", "...cciiigbcc....", "..ciiiiiicgic...", ".biilliiigillb..", "biigillliilllc..",
      "bggiigilcililic.", "#biiciigjciigic.", ".cggiicjmjcggigb", "#ggbbbjmmmjccgg#", "#ggbmcmmmmcmbgg#",
      ".#gcm#mmmm#mcg#.", "..##jmmmmmmj##..", "...#djmjjmjb#...", "..#ah#dddf#ha#..", ".djaehkffkheajd.",
      "dmmf#hfkkfh#fmmd", ".dd#eaeehhae#dd.", "...#mnj##mnm#...", "...#df#..#fd#...", "....##....##....",
    },
    {
      ".......bccc.....", "....bcbciiicb...", "...bigciiiiiib..", "..blligiiilllib.", "..gllliilllliggb",
      ".bgilliiiiliiccb", ".bgggiiiiiiggg#.", "bggcgggiigggcggb", "#ggcggggggggcgg#", "#gccggggggggcgg#",
      ".##cggcgggggcb#.", "...#ggcgggggb#..", "...###bggb###...", "..#ahe####eha#..", ".djaehhhhhheajd.",
      "dmjf#ehhhhe#fjmd", ".dd#e#eeeeae#dd.", "...#nnj##jnn#...", "...#df#..#fd#...", "....##....##....",
    },
    {
      "....bbbcc......", "...ciiiigbb....", "..bliiiiiigc...", ".billliiiiigb..", "biiilllllgiic..",
      "bigiiiigiiiigc.", "#ibgiiicgiicggc", "#bjbgiiibiicggc", ".dmjbgiibbbccg#", ".dmbmbbbcggcc##",
      ".dm#mjcgcbgb#..", "..dmmjcggb##...", "...djfb###.....", "....dhae#......", "...fkaaaa#.....",
      "...fddmmd#.....", "...#hdjjdh#....", "....#ndbh#.....", "...#ffdd#......", "....####.......",
    },
  },
}

JohtoPeople.whitney = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 32, 24, 49 }, b = { 98, 24, 49 }, c = { 115, 32, 57 }, d = { 49, 65, 115 },
    e = { 131, 49, 74 }, f = { 57, 98, 172 }, g = { 205, 65, 106 }, h = { 189, 115, 106 }, i = { 246, 115, 139 },
    j = { 238, 156, 131 }, k = { 255, 197, 74 }, l = { 197, 197, 222 }, m = { 255, 205, 180 }, n = { 246, 246, 255 },
  },
  views = {
    {
      ".........cccc.........", ".......cciiiiec.......", "......biiiiiiiic......", ".....cimiiiiiimib.....",
      "....biiimiiiimiiib....", "....#iiiigiigiiii#....", "....#giigiiiigiig#....", "ccccbkggjgiigjggkccccc",
      "biiibkgeelggleegkbiiic", ".cggg#gjn#mm#njgbgggb.", "..#gg#bjnbmmbnjb#gg#..", "...##n#ejmmmmjc#n##...",
      ".....#alaehheala#.....", "....##inngikgnni##....", "...bmmidnniinndimmc...", "...cmjc#lniknl#cjmc...",
      "....cb#fffddfff#cc....", "......#cmm##mme#......", ".......#ni##in#.......", "........##..##........",
    },
    {
      ".........cccc.........", ".......cciiiicc.......", "......ciiiiiiiic......", ".....cimiiiiiimic.....",
      "....biiimiiiimiiib....", "....#iiiiiiiiiiii#....", "....#giiiiiiiiiig#....", "ccccbkggiiiiiiggkccccc",
      "ciiiggkcggggggbkggiiic", ".cggggaggggggggbggggb.", "..#gg##gggggggg##gg#..", "...##nb##gggg##bn##...",
      ".....##nl####ln##.....", "....##gnnllllnng##....", "...cmmidnnnnnndimmc...", "...cmjc#lnnnnl#cjmc...",
      "....cc#dffffffd#bc....", "......#bjj##jmb#......", ".......#ng##gn#.......", "........##..##........",
    },
    {
      ".....cccc........", "...cciiiicc......", "..#iiiiiiii#.....", ".ciimiiiiiiic....", "#iiiimiiiimiib...",
      "#iigiiiiiiiii#...", "#iggigiiiiiii#...", ".#gjgjgiggigg#...", ".cjclmgggggkccccc", ".cm#nmgjegkggiiic",
      ".emcnmgjjg#ggggc.", "..emmjjhce##gg#..", "...eehh#c#..##...", "....ainn#........", "...aingic#.......",
      "...#nemmcl#......", "...#femjed#......", "....#me#d#.......", "....#ngi#........", ".....###.........",
    },
  },
}

JohtoPeople.morty = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 41, 32, 49 }, b = { 123, 32, 32 }, c = { 106, 57, 57 }, d = { 123, 90, 49 },
    e = { 90, 57, 123 }, f = { 148, 82, 82 }, g = { 164, 123, 65 }, h = { 131, 90, 164 }, i = { 213, 156, 106 },
    j = { 230, 172, 115 }, k = { 197, 189, 213 }, l = { 246, 197, 180 }, m = { 246, 230, 156 },
    n = { 255, 246, 255 },
  },
  views = {
    {
      "......ggg......", ".....gmmdg.....", "....gjmjgjg....", "..ggmmmmmjmgg..", "..#mmmmmmmmm#..",
      ".#eemjmmijmeh#.", ".#eheejmieehe#.", ".ceehhhdghheec.", ".cieeeeeeeeeic.", "..cjl#lll#ljc..",
      "..dilalllalgg..", ".di#illllli#jd.", "..#eafiiifae#..", ".#e#hhhhhhh#e#.", "claaaahheh#aalc",
      "cjj#aaaaahb#jjc", ".cc#ka###bb#cc.", "...#nnkaknk#...", "...#bb###bb#...", "....##...##....",
    },
    {
      "......ggg......", "......dmmg.....", "....gjijmjg....", "...gmjmmmmmg...", "..#mmmmmmmmm#..",
      ".#eijmmmmmjie#.", ".#hhhjjjjjehh#.", ".ceehhhhhhheec.", ".cjeeeeeeeeejc.", "..djmmmmmmmic..",
      "..djmjmmmjmid..", ".cjdifimgdicjd.", "..#aehhgehee#..", ".#ca#ehhha#aa#.", "claaehe#aaaaalc",
      "cjj#bhe#aaa#jjc", ".cc#bbb###k#cc.", "...#kk#hknn#...", "...#bb###bb#...", "....##...##....",
    },
    {
      ".....ggg.....", "....gmmdd....", "..ggmmjgjd...", ".gmmmmmmmmg..", ".#jmmmmmmjj#.", "#heimjmgmjee#",
      "#hheegjeeehe#", "#eehhhfhhee#.", ".feeeeeeeeg#.", ".fl#limgmijd.", ".flcliilgjjjd", "..flllif#jjgd",
      "...fffeheadd.", "...ehhhee#...", "...#ea##h#...", "..#a#aa#b#...", "..#acllcb#...", "..##kccn#....",
      "...#bbnk#....", "....####.....",
    },
  },
}

JohtoPeople.chuck = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 65, 41, 41 }, b = { 57, 49, 57 }, c = { 98, 57, 49 }, d = { 106, 82, 74 },
    e = { 131, 74, 57 }, f = { 139, 49, 82 }, g = { 164, 57, 90 }, h = { 180, 115, 90 }, i = { 213, 139, 115 },
    j = { 230, 164, 123 }, k = { 238, 172, 139 }, l = { 255, 205, 164 }, m = { 255, 205, 172 },
    n = { 255, 246, 246 },
  },
  views = {
    {
      "........da#........", ".......adda#.......", ".......#aa##.......", "......#addda#......",
      ".....adkdddkda.....", "....#djlmmlljd#....", "....#ammlllmma#....", "...#maadllldaam#...",
      "...#jan#jlj#naj#...", "....#dmjmmmjmh#....", "..e#dddaahaaddc#e..", ".ejm#aailmmiaa#mje.",
      ".emmj#keeeeej#kmle.", "emmieklljjkmmkeimme", "ekk#kjjjmmmjjjj#kke", ".###bhmmmmmmlhb###.",
      "...#gbbb#b#bbaf#...", "...#ggg#b#b#ggg#...", "....#gbb#f#bcg#....", "...#jlj#...#kmj#...",
      "....###.....###....",
    },
    {
      "........a.........", "......a#da........", "......#ddd#.......", ".....a#add#aa.....", "....add#aa#dda....",
      "...aaddd##dddab...", "...aaaddddddaaa...", "..emaaaddddaaale..", "..#kaaaaaaaaaaj#..", "...#aaaaaaaaaa#...",
      "...a#aaaaaaaa#c...", "..emli#aaaa#ilme..", ".elmmllmjjmmlmlle.", "emljellljjlllejmme", "ejj#jjjjmmkjjj#jje",
      ".###bhmlmllmha###.", "...#fbbbbbbbaf#...", "...#ffggggggff#...", "....#ffc##cff#....", "...#mmj#..#kml#...",
      "....###....###....",
    },
    {
      "..........aa..", ".........adda.", "....aaaa#ddc#.", "...cddddd#caa#", "..enmllddd#a#.", ".emmlljdada#..",
      ".emdakdaaaa#..", ".ck#nkaimaa#..", "emmlmkaajaa#..", ".aadkdda#aa#..", ".amaddd##a#...", "..aia##kk#....",
      "...emmjjme....", "..emmemmeke...", ".cjlicmmeke...", ".emm#mmk#i#...", ".##b#jmj#b#...", ".#b#f###ff#...",
      ".##m#gggf#....", "...#mklj#.....", "....####......",
    },
  },
}

JohtoPeople.jasmine = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 65, 49, 32 }, b = { 82, 57, 41 }, c = { 49, 82, 74 }, d = { 123, 74, 57 },
    e = { 131, 90, 65 }, f = { 172, 74, 41 }, g = { 164, 123, 90 }, h = { 123, 123, 131 }, i = { 90, 189, 156 },
    j = { 197, 148, 123 }, k = { 230, 156, 123 }, l = { 197, 213, 222 }, m = { 246, 213, 180 },
    n = { 255, 255, 246 },
  },
  views = {
    {
      ".bb............bb.", ".agb..........bgb.", ".#ggb.bbbbbb.bgg#.", ".#eggaeggggebgge#.", "#eegfgjgggggefgee#",
      ".#dfkfjggggjfkfd#.", "..b#fgjjggjggf#b..", "..#dggegkkgegge#..", "..#egemmmmmmege#..", "..bkemmmmmmmmejb..",
      "..bmemjjmmjjmemb..", "..bdkmnbmmanmkdb..", ".bgedmn#mm#nmdegb.", ".bgeedkmmmmmdeegb.", ".#eealejkkjdl#ee#.",
      ".#e#nnnekkflnn#e#.", ".jdlnankffkn#nlbe.", ".emmd#nfiifl#emme.", "..ddciillllilcde..", "....#nlnllnln#....",
      ".....#nk##mn#.....", "......##..##......",
    },
    {
      ".bb............bb.", ".agbb........bbgb.", ".#ggb.bbbbbb.bgg#.", ".#egeaegggge#ege#.", "#eggbejgggggebgge#",
      ".###ejjggggjge###.", "...aggjjggjggga...", "..#eggggjggggge#..", "..#gggggggggggg#..", "..#egggggggggge#..",
      "..#egggggggggge#..", "..beeggggggggeeb..", ".beegeggggggegee#.", ".aeegeeeeeeeegee#.", ".#eeeeeeeeeeeeee#.",
      "..#eegeeeeeegee#..", ".em#egeeeeeege#me.", ".emm##beeeea##mme.", "..ddci######icdd..", "....#nlnllnln#....",
      ".....#nm##mn#.....", "......##..##......",
    },
    {
      "......bb......", ".....bebbbb...", "....beebggb...", "..aaeebgga....", ".beggbgge#b...", "agjgfkfggg#a..",
      "#ggjgfda##e#..", "#jjeggeegggd#.", "dmmmegggggee#.", "emmmmegggeee#.", "dmjjmeeeeeee#.", "dmanmekbeeee#.",
      "km#nmkkbeeeea.", ".dmmkkdeeeeeeb", "..edddlbeeeegb", "..kflnlnbeeeg#", "..dknhnhbeeee#", "...hnhnhibee#.",
      "..cllemdll##..", "..#nllenh#....", "...#nmk#......", "....###.......",
    },
  },
}

JohtoPeople.pryce = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 24, 24, 32 }, b = { 41, 57, 74 }, c = { 115, 65, 65 }, d = { 41, 98, 123 },
    e = { 115, 106, 74 }, f = { 98, 98, 115 }, g = { 164, 90, 90 }, h = { 65, 139, 172 }, i = { 205, 139, 123 },
    j = { 238, 180, 148 }, k = { 189, 197, 205 }, l = { 246, 205, 172 }, m = { 205, 205, 213 },
    n = { 246, 246, 255 },
  },
  views = {
    {
      "........ff......", ".......fnf......", "....fffnnfff....", "...fnnknnkknf...", "..fknnknnknnkf..",
      "..fnnjjmkjjnnf..", ".#nnjlljjlljnn#.", "#kkkllllllllkkm#", ".#lkknnllnnkkj#.", "..bjjmall#mjl#..",
      "...cjncllcnjc...", "..bhbjlllljbhb..", "...#hbijjibha...", "..bhdmbggbmbhb..", ".bhdbnkbbknbdhb.",
      ".clgbnkhhknbglc.", "..c#dnmbbmnd#c..", "...#hbbeebbd#...", "...#gc#a##cg#...", "....##....##....",
    },
    {
      "........ff.....", ".......fnf.....", "....fffnnff....", "...fnnnkkknf...", "..fnnnmkknnnf..",
      ".fknnnnnnnnnkf.", "fmnnnnnnnnnnnmf", "#kknnnnnnnnnkk#", ".#kknnnnnnnkk#.", "..#kkknnnkkk#..",
      "...#kkkkkkk#...", "..bhbkkkkkbhb..", "...#hdddddh#...", "..bhdhhhhhdhb..", ".bhdbhhhhhbdhb.",
      ".cj#dhhhhhd#jc.", "..c#ddddddd#c..", "...bbdddddbb...", "...#gc###cc#...", "....##...##....",
    },
    {
      "....ff.......", "...fnf.......", "..fnnffff....", ".fnnkknnkf...", ".fnkknnnnnf..", ".fkjjnnnnnf..",
      "cjllllnnnnnf.", "clllllknkknkf", "clnnkjimkkkk#", "cl#mjjlgkkk#.", "clgnjjlgkk#..", ".jllbbbbba...",
      ".cibdhhhh#...", "..#bhhbd#....", "..fnbhhbb....", "..fnbhh#db...", "..fmcllcd#...", "..#ddccdd#...",
      "...#cee##....", "....###......",
    },
  },
}

JohtoPeople.clair = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 41, 41, 49 }, b = { 24, 74, 98 }, c = { 65, 65, 74 }, d = { 24, 98, 131 },
    e = { 123, 74, 65 }, f = { 41, 139, 172 }, g = { 49, 148, 180 }, h = { 205, 115, 82 }, i = { 74, 189, 213 },
    j = { 98, 213, 230 }, k = { 246, 213, 106 }, l = { 238, 189, 156 }, m = { 255, 222, 189 }, n = { 172, 246, 255 },
  },
  views = {
    {
      "......dddd......", ".....bnjjjb.....", "....bjihhijb....", "....dbhkkhdf....", "...djdidgjgnb...",
      "..bnjdnnjgjjnb..", "..bjjdjniddjjb..", ".bgjdlfjglldjfb.", "bijjfllgflhfjjib", ".bfjgmalfcmfjfb.",
      ".#jggm#mm#mfgj#.", "..#bhlmmmmlhb#..", "...b#clmmlc#b...", "...#ca#hh#ac#...", ".eem#ajjjja#mee.",
      ".ele#fijjif#ele.", "..#a##djjd##a#..", "..#a#llbbll#a#..", "....#ig##ig#....", ".....##..##.....",
    },
    {
      "......bbb......", ".....bgjjb.....", ".....gjjjjb....", "...bbnnjjnbb...", "..bjbjnjnjbjb..",
      "..bnbjjjjjdnb..", "..bibjjjjffjb..", ".bjffbjjjbffjb.", "bifffbgjibfffib", "#ffbfgdjfbfbgf#",
      ".#f#dfdgbfd#f#.", "..#f#bfffb#f#..", "...#aa###aa#...", "..#hacaaacah#..", ".el#ccccccc#le.",
      ".el#cacccac#le.", "..#acacccaca#..", "..#aaaaaaaaa#..", "...#id###di#...", "....##...##....",
    },
    {
      ".............bb....", "............gjjb...", "...b.bdffbhhjjnnb..", "..djbjbbjjdkhjjnb..",
      ".bjjgjjjbjjfhfjjb..", "bnjgjgjnnbjjagjjb..", "bjjdfdjjjbjggggjg..", ".bflllfjjbggg#gjjbb",
      ".bfllhgjgbggg#ggjjb", "..bmcmfjjgbf#.dbfb.", "..emamgjj#f#....bb.", "..lmmmdgjf#........",
      "...emllhb#.........", "....e#c##..........", "....bn#aca.........", "....bgl#aca........",
      "....bell#cca.......", ".....#ee#aaaa......", ".....#jgb##........", ".....####..........",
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
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 32, 49, 90 }, b = { 41, 57, 115 }, c = { 74, 65, 82 }, d = { 115, 57, 65 },
    e = { 57, 90, 156 }, f = { 224, 66, 56 }, g = { 123, 123, 131 }, h = { 82, 131, 197 }, i = { 164, 156, 172 },
    j = { 222, 164, 131 }, k = { 197, 197, 213 }, l = { 172, 205, 238 }, m = { 255, 213, 180 },
    n = { 246, 246, 255 },
  },
  views = {
    {
      "......cccc......", ".....cknnkc.....", ".....cckkcc.....", "...ccknnnnkcc...", ".cnnjmknnkmjnnc.",
      ".#nkmmmmmmmmkn#.", ".#kjmmmmmmmmjk#.", "#mijnnmmmmnnjim#", "#mjjiinmmniijjm#", ".#jjn#mmmm#njj#.",
      "..#jm#mjjm#mj#..", "...#jnnjjnnj#...", "..aeanjmmjnaea..", ".ahhbi####ibhha.", "aehbhha##ahhbhea",
      "dmaehhaffahheamd", "dj#lhhakkahhlajd", ".##bllaccallb##.", "..#nnc#cc#cnn#..", "...###....###...",
    },
    {
      "......cccc......", ".....cnnnnc.....", "...cccknnkccc...", "..cnnkckkcknnc..", ".cknnnkccknnnkc.",
      ".#knnnnnnnnnnk#.", ".#kknnnnnnnnkk#.", "#mkkknnnnnnkkkm#", "#jkkkkkkkkkkkkj#", ".#gkkkkkkkkkkg#.",
      "..#gkkkkkkkkg#..", "...#gkkkkkkg#...", "..ahbb####bbha..", ".ahhhbbbbbbhhha.", "aehbhhhhhhhhbhea",
      "dmahhhhhhhhhhamd", "dj#lhhhhhhhhhajd", ".##bllllllllb##.", "..#kcc#cc#cck#..", "...###....###...",
    },
    {
      "...ccc.......", "..cnnnc......", ".cnnniiicc...", ".cnkgknnnnc..", ".djjmkknnnnc.", ".dmmmknnnnnkk",
      "dmmmmjknnnnkc", "dmnnmmkknkkkc", "dn#mmmkmjkkkc", "dm#nmmjmmkkk#", "dmmmmjjjdkk#.", ".dnnjjjdkk#..",
      "..dndddaa#...", "...#abhhha...", "..#bbhbhhea..", "..#fahahhea..", "..#nahh#mmd..", "..#aalllac#..",
      "...#nnccc#...", "....#####....",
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
    ["#"] = { 0, 0, 0 }, a = { 65, 8, 24 }, b = { 90, 8, 32 }, c = { 106, 8, 32 }, d = { 49, 32, 74 },
    e = { 65, 65, 106 }, f = { 164, 16, 57 }, g = { 115, 57, 65 }, h = { 205, 65, 65 }, i = { 172, 98, 82 },
    j = { 131, 131, 180 }, k = { 238, 106, 115 }, l = { 222, 156, 131 }, m = { 255, 213, 180 },
  },
  views = {
    {
      ".......bb......", ".....cchcc.....", "...cchhfhhcc...", "..bfhhfhhhhfb..", "..#hkhhhhhkh#..",
      ".bhhhkhhkkfhhb.", ".bhfhbchhhhfhb.", ".#fhfllbhhhhf#.", ".#fhclllcfhff#.", "..#fl#mmm#cf#..",
      "bffbm#mmm#mbffb", ".bfblmmmmmlcfb.", "..bf#illli#fb..", "..##eddcdde##..", "..#edeefeede#..",
      ".glg#fehef#glg.", "..g#ebfdfbe#g..", "...#jjd#djj#...", "...#bb#.#bb#...", "....##...##....",
    },
    {
      "......cb.......", ".....cchcc.....", "...cchhfhhcc...", "..bfhhhhhhhfc..", "..ahkhhhhhkha..",
      ".chhhkhhhkhhhc.", ".chhhhhhhhhhhc.", ".#fhhhhhhhhhf#.", ".#ffhhhhhhhff#.", "..#fhffhffhf#..",
      "bfbfffffffffbfb", ".affcfffffcffb.", "..acbffbffcca..", "...#ebbebbe#...", "..#edeeeeede#..",
      ".glgadeeedaglg.", "..g#ebfffbe#g..", "...#jjd#djj#...", "...#bb#.#bb#...", "....##...##....",
    },
    {
      "..cccc.......", "..chhhccb....", "...cfhhhhc...", "..chhhhhhkc..", ".bhhhhhkkhfc.", "cfchkhkhhffc.",
      "cfbchhhhfffc.", "bcllchhffff#.", ".gl#lchcfff#.", ".gm#mbhcffb..", ".gmmmbfbffffc", "..gmmlaffcfb.",
      "...ggdd#bfb..", "...#d#ed#bb..", "...#e#gi#....", "...#egml#....", "...#cjggg....", "....#jj#.....",
      "...#bbc#.....", "....###......",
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

-- The five sisters, each in the kimono of hers that src/KimonoThings.lua shows:
-- its cloth and its shade, and the sash and its shade.
local ROBES = {
  naoko = { { 239, 115, 74 }, { 181, 66, 49 }, { 247, 206, 82 }, { 206, 140, 41 } },
  sayo = { { 222, 165, 222 }, { 165, 107, 173 }, { 239, 107, 107 }, { 189, 66, 82 } },
  zuki = { { 82, 82, 132 }, { 49, 49, 90 }, { 247, 206, 82 }, { 206, 140, 41 } },
  kuni = { { 99, 165, 222 }, { 57, 107, 173 }, { 247, 247, 255 }, { 156, 189, 222 } },
  miki = { { 247, 214, 90 }, { 206, 148, 49 }, { 82, 99, 173 }, { 57, 66, 123 } },
}

local function dressed(robe)
  local colors = {}
  for letter, rgb in pairs(JohtoPeople.kimono.colors) do colors[letter] = rgb end
  colors.h, colors.e, colors.d, colors.g = robe[1], robe[2], robe[3], robe[4]
  return { wide = true, colors = colors, views = JohtoPeople.kimono.views }
end

for name, robe in pairs(ROBES) do JohtoPeople[name .. "Kimono"] = dressed(robe) end

return JohtoPeople
