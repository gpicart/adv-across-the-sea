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
    ["#"] = { 0, 0, 0 }, b = { 84, 58, 128 }, c = { 136, 110, 182 }, d = { 164, 139, 210 },
    e = { 255, 213, 180 }, f = { 222, 156, 115 }, h = { 123, 65, 65 }, g = { 240, 240, 255 },
    l = { 200, 197, 222 }, r = { 205, 65, 106 }, s = { 139, 41, 66 }, v = { 65, 65, 82 }, w = { 41, 41, 49 },
    y = { 238, 189, 82 }, m = { 176, 136, 60 },
  },
  views = {
    {
      ".....bbbbb.....", "...bbcccccbb...", "..bcddccbcccb..", ".#cddccccbccc#.", "#ccccccccbcccc#",
      "#cbcbcccccbcbc#", "#bccbcbcbebcbc#", ".#cbcbcfeeebc#.", "#c####fe####bc#", "#c##gc#f#cg##c#",
      "#b##gb###bg##b#", "#c#hf##e##fh#c#", "##.#hfeeefh#.##", "..#yvhfffhvy#..", ".#rsvvrgrvvsr#.",
      "hfs#vvlglvv#sfh", "hffs#vybyv#sffh", ".hh#srmmmrs#hh.", "...#ww#.#ww#...", "....##...##....",
    },
    {
      "......bbbb.....", "....bbccccbb...", "..bcddcccbccb..", ".#cddcccccccc#.", "#ccccccccccccc#",
      "#bcccccccccccb#", "#bbcccccccccbb#", "wbbbbcccccbbbbw", ".#bbbbbbbbbbb#.", "wb#bbbbbbbbb#bw",
      "wb##bbbbbbb##bw", "##.w#bbbbb#w.##", "..#yv##b##vy#..", ".#rsvwwwwwvsr#.", "hfs#vwwwwwv#sfh",
      "hffs#vvvvv#sffh", ".hh##vvwvv##hh.", "...#rsv#vsr#...", "...#ww#.#ww#...", "....##...##....",
    },
    {
      ".....bbbbb....", "...bbcccccbb..", ".##bbcddccccb.", "#ccccbcccccccb", "#cccccccccccc#",
      ".bccccccccccc#", ".#ccbcccccccb#", ".hecbbccbccbb#", ".h####cccbbbb#", ".##cg##cc#bbb#",
      ".##bg#bcc#bb#.", ".fe###fcc#bb#.", "..heeffb#cb#..", "...hhhfh#b....", "....#rvv##....",
      "...#gvyrr#....", "...#lsefsv#...", "...#msffsvv#..", "....#wvvw##...", ".....####.....",
    },
  },
}

JohtoPeople.karen = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 57, 82, 131 }, b = { 65, 90, 139 }, c = { 139, 189, 230 }, d = { 74, 131, 189 },
    e = { 189, 222, 246 }, f = { 24, 32, 49 }, g = { 222, 172, 139 }, h = { 246, 213, 189 },
    i = { 197, 139, 106 }, j = { 246, 238, 246 }, k = { 148, 82, 57 }, l = { 115, 65, 57 },
    m = { 255, 213, 98 }, n = { 222, 172, 57 },
  },
  views = {
    {
      "....aa..ba....", "...bccaacca...", "..acccddccca..", "..acccdcccca..", ".aceecccceeda.",
      ".feecbccbceef.", ".fccadaadaccf.", "acccghhhhgccca", "accaihhhhiacca", "#cbgh#hh#hgbc#",
      ".#bgh#hh#hgbf.", ".#daghhhhgad#.", "#ddakggggkadd#", ".#lmmkiikmml#.", "lhhkmmnnmmkhhl",
      "lgi#nmmmmn#ihl", ".ll#hnnnnj#ll.", "...#jjccjj#...", "...#mm##mm#...", "....##..##....",
    },
    {
      "...aa...aaa....", "..aecb.bccea...", ".aceccbccceca..", ".aeecccccceea..", "bceeecccceeeeb.",
      "aceeeeeeeeeeeca", "acceeeeeeeeecca", "acccceeeeecccca", "#ccccccccccccd#", "#ddcccccccccdd#",
      ".#dddcccccddd#.", "#ddddddcdddddd#", "#ddadddddddadd#", ".##iacccccbg##.", "lhhiadcdddaihhl",
      "lgg#nbdddan#ggl", ".ll#jeaaaej#ll.", "...#jjc#cjj#...", "....mm#.#mm....", "....##...##....",
    },
    {
      "..aa..aaa....", ".bccabddda...", "accccccccda..", "acacccceeea..", "abdbcecceeea.", "aggbeedcceca.",
      "lhhhaccdccc#.", "lhhlhbccdcd#.", "lh#hhbccddda.", "lh#hhbcdaddcf", "ihhhadddbdccf", ".lhbccdaddd#.",
      "..lbdd#ddd#..", ".lnm#n#dd#...", ".lmmkgldd#...", "..#nlhh#dd#..", "..#elgg###...", "...#jl#......",
      "..#mmn#......", "...###.......",
    },
  },
}

JohtoPeople.archer = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 65, 90, 123 }, b = { 82, 139, 164 }, c = { 115, 189, 205 },
    d = { 189, 205, 230 }, e = { 255, 213, 180 }, f = { 213, 148, 115 }, g = { 238, 238, 246 },
    h = { 115, 57, 65 }, i = { 90, 90, 90 }, j = { 180, 172, 205 }, k = { 123, 123, 139 }, l = { 213, 65, 57 },
    m = { 57, 65, 74 }, n = { 24, 24, 41 },
  },
  views = {
    {
      "....aabaaa....", "...accbccca...", "..adccccccda..", "..acdccccdca..", ".accbccccbcca.",
      ".acbebccbebca.", ".aceeebbeeeca.", ".abeeeeeeeeba.", ".#feceeeecef#.", ".#fee#ee#eee#.",
      "..hee#ee#eeh..", "...heeeeefh...", "..ijhffffhki..", ".iggdi##ijggi.", "hgijggjjlgdigh",
      "hef#kggggk#feh", ".h#jiijjiij#h.", "..#gggkkggg#..", "..#jg#mm#gj#..", "...##....##...",
    },
    {
      "....aabaaa....", "...accbccca...", "..adccccccda..", "..acdccccdca..", ".acccccccccca.",
      ".acccccccccca.", ".acccccccccca.", ".abccccccccba.", ".hbcbccccbcbh.", ".hbbbbccbbbbh.",
      "..hbbbbbbbbh..", "...#bbbbbb#...", "..ignmmmmndi..", ".ngdgkkkkgggm.", "hkgkggggggkgkh",
      "hef#iggggi#feh", ".h#jjiiiidd#h.", "..#dggggggd#..", "..#jg#mm#gj#..", "...##....##...",
    },
    {
      "...aaaa.....", "..accccaa...", ".acdccccca..", "mcccdddccca.", "#ccbcccccca.", "#cbebcccccca",
      ".heeebccccba", "#eeeebcccbba", "#eecebbcbbb#", "he#eebebbb#.", "he#eeffbb#..", "feeeffkb#...",
      ".hhhfmm#....", "...mmdk#....", "..mligg#....", "..mgiidi#...", "..#mee#j#...", "..#j##m#....",
      "...#ddd#....", "....###.....",
    },
  },
}

JohtoPeople.ariana = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 98, 16, 32 }, b = { 156, 24, 49 }, c = { 205, 74, 98 }, d = { 230, 156, 123 },
    e = { 255, 205, 180 }, f = { 230, 230, 246 }, g = { 106, 49, 57 }, h = { 131, 65, 74 },
    i = { 246, 180, 65 }, j = { 41, 16, 24 }, k = { 148, 139, 172 }, l = { 82, 82, 90 }, m = { 189, 180, 213 },
    n = { 205, 197, 238 },
  },
  views = {
    {
      "......aa.......", "......abba.....", "....aababba....", "...abbbabbba...", "..acbbbbbbbca..",
      ".abbbbcccabbba.", ".abbbdbbadbbba.", ".abbdebbaedbba.", ".#abdeeaeedba#.", ".#ebe#eee#ebe#.",
      "#ahde#eee#edha#", "#biadeeeeedaib#", ".#aajhdddcaab#.", "..#kfflllffm#..", ".#lfkfflfcmfl#.",
      ".hel#mfffn#leh.", "..h#mllmllm#h..", "...#kfffffk#...", "...#fmlllnf#...", "....##...##....",
    },
    {
      ".......aa......", "......abba.....", "....aababaa....", "...abbbbbbba...", "..acbbbbbbbca..",
      ".abbbcccccbbba.", ".abbbbbbbbbbba.", ".abbbbbbbbbbba.", ".#bbbbbbbbbbb#.", "..#bbbbbbbbb#..",
      "#a#abbbabbba#a#", "#bbbbbaaabbbbb#", ".#bbaalllaabb#.", "..#lnnnnnnnl#..", ".#lflfffffkfl#.",
      ".gel#mfffm#leg.", "..h#mlllllm#h..", "...#lfffffl#...", "...#nmlllnn#...", "....##...##....",
    },
    {
      "....aa.......", "..abbaa......", "..abbabaaa...", ".abbbbbbbba..", "abbcccbccbba.", "abbaabbbbbbba",
      "abaedabbbbba#", "abdeeabbbbaa#", ".ge#eababaaj.", ".he#eabdaaa#.", ".heeeedhba###", "..geeddiaaaaj",
      "...gdhjaaaa#.", "...lljmm###..", "..lbfjfm#....", "..lmf####....", "...#heegm#...", "...#mhhmm#...",
      "....#mmm#....", ".....###.....",
    },
  },
}

JohtoPeople.petrel = {
  colors = {
    a = { 57, 32, 74 }, b = { 180, 123, 213 }, c = { 139, 82, 180 }, d = { 98, 49, 139 },
    e = { 222, 164, 131 }, f = { 255, 205, 172 }, g = { 123, 74, 65 }, h = { 74, 74, 82 }, i = { 41, 32, 49 },
    j = { 205, 164, 65 }, k = { 205, 74, 41 }, l = { 222, 222, 230 }, m = { 172, 164, 180 },
    n = { 156, 148, 164 }, ["#"] = { 0, 0, 0 },
  },
  views = {
    {
      ".......aa....", "....aaaba....", "..aaccccdaa..", ".acbbcccccca.", ".accbbccccca.", "acccdcccdccca",
      "acdefdcdfedca", "addfffdfffdda", "gedfffffffdeg", "geef#fff#feeg", ".gef#fff#feg.", ".#geffcffeg#.",
      "..##eccce##..", "..ijiiiiiji..", ".ihjhkkkhjhi.", "#lijhkhkhjil#", "#m#nmmmmmn#m#", ".##hhhihhh##.",
      "..#lln#nll#..", "...###.###...",
    },
    {
      "....aa.......", "....abaaa....", "..aaaccccaa..", ".acccdccccca.", ".acbbcccccca.", "acccbbcccccca",
      "accccccccccca", "accccccccccca", "adcccccccccda", "gddcccccccddg", "gedddddddddeg", ".#addddddda#.",
      "..#aadddaa#..", "..ijiaaaiji..", ".ihhjhhhjhhi.", "#lihjhhhjhil#", "#m#nmmmmmn#n#", ".##hhhihhh##.",
      "..#lln#nll#..", "...###.###...",
    },
    {
      ".........aa..", "....aaaaaca..", "..aacbbccda..", ".acbbcccccca.", ".acccccccccda", "abcddccccccda",
      "acdffdcccccd#", ".affffdcccdd#", ".gffffdcdddd#", ".gf#ffddeddd#", ".gf#ffdffdd#.", ".gcfffeegd#..",
      "..dceeegd#...", "..di#g#h#....", "...#kjihh#...", "...#kjill#...", "...#mmilm#...", "....#hh##....",
      "....#llm#....", ".....###.....",
    },
  },
}

JohtoPeople.proton = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 49, 49, 49 }, b = { 90, 90, 98 }, c = { 65, 65, 74 }, d = { 32, 90, 98 },
    e = { 98, 205, 172 }, f = { 65, 148, 139 }, g = { 222, 213, 238 }, h = { 222, 164, 131 },
    i = { 123, 57, 57 }, j = { 246, 238, 246 }, k = { 255, 213, 180 }, l = { 205, 156, 90 },
    m = { 180, 74, 65 }, n = { 189, 180, 222 },
  },
  views = {
    {
      ".....aaaaa.....", "...aabbbbbaa...", "..acbbbbbbbca..", ".#cbbbbbbbbbc#.", ".#ccbbbbbbbcc#.",
      ".#cccbbbbbccc#.", "de#ccccccccc#ed", "dfe#cbbbbbc#efd", ".dff#######efd.", "..dfh#hhh#hfd..",
      "..idk#kkk#kdi..", "...ihkkkkkhi...", "....ahkhkh#....", "..aaballlabaa..", ".ajc#cccim#cga.",
      ".#nn#cccim#nn#.", "..##bajjjab##..", "...#aaaaaaa#...", "...#jn#.#nj#...", "....##...##....",
    },
    {
      ".....aaaaa.....", "...aabbbbbaa...", "..acbbbbbbbca..", ".#cbbbbbbbbbc#.", ".#ccbbbbbbbcc#.",
      ".#cccbbbbbccc#.", "de#ccccccccc#ed", "dfe##ccccc##efd", ".dfff#####fffd.", "..dfffffffffd..",
      "..idfffffffdi..", "...ddfffffdd...", "....#lcddl#....", "..aaballlacaa..", ".ajc#ccccc#cga.",
      ".#gn#ccccc#nn#.", "..##bagggab##..", "...#aaaaaca#...", "...#jn#.#nj#...", "....##...##....",
    },
    {
      "........ccc....", ".....cccbbbcc..", "...ccbbbbbbbc..", "..cbbbbbbbbbca.", ".abbbbbbbbbcca.",
      ".acbbbbbbbccca.", "cbccccccccccadd", ".aaaacccccaadfd", "..ihhaaaaafefd.", "..ik#kffeeefd..",
      "..ik#kkdddffd..", "...lkkkklffd...", "....ikklffd....", ".....##la#.....", ".....mb#c#.....",
      "....#maim##....", "....#n#jn##....", "....#cc##c#....", ".....#jgn#.....", "......###......",
    },
  },
}

JohtoPeople.eusine = {
  colors = {
    ["#"] = { 0, 0, 0 }, a = { 156, 115, 57 }, b = { 41, 41, 41 }, c = { 197, 148, 74 }, d = { 115, 74, 32 },
    e = { 230, 180, 123 }, f = { 255, 205, 180 }, g = { 238, 238, 246 }, h = { 123, 49, 57 },
    i = { 74, 65, 74 }, j = { 172, 172, 172 }, k = { 205, 205, 205 }, l = { 205, 65, 74 },
    m = { 139, 74, 156 }, n = { 82, 32, 98 },
  },
  views = {
    {
      "......aaaa......", "....bacccccd....", "...#ccccdccc#...", "..#ceccaeacec#..", "..#ccecdedecc#..",
      ".#aacacdcdacaa#.", ".#acaffdadfaca#.", ".#aafffadfffaa#.", "..dcfaffffafcd..", "..deff#ff#ffed..",
      ".dahff#ff#ffh...", "..ddaffffffai...", "..igjheffehjki..", "..bjgklhhlggmb..", ".igmnmlhhlmnmgi.",
      ".ijj#mmmmmm#jki.", "igb#nnmnnmnn#bgi", "igi#mmn##nmm#igi", ".i.#nm#..#mn#.i.", "....##....##....",
    },
    {
      ".....dd......", ".....dcd.....", "...ddcdcdd...", "..bccccccc#..", ".#cecccccec#.", ".#ccecccecc#.",
      "#ccccccccccc#", "#cacccccccac#", ".daacccccaad.", ".deaaaaaaacd.", ".daaaaaaaacdd", "..#aaaaaddacd",
      "...i#aaa#ddd.", "..igkiiikgi..", ".bmggkkkggmb.", "imgkgggggkgmi", "iigkgggggkgii", "igiiigggiiigi",
      ".i#nmiiimn#i.", "...##...##...",
    },
    {
      "......ddd.....", "..d.ddccadd...", ".dcdcccccccd..", "dcecaccccecd..", "decdcaceecccd.",
      "dccdfeacccaa#.", ".dafffaacacc#.", "..dfffeaaaaa#.", "..hfdffdaaaa..", "..hf#ffafdaad#",
      "..hf#ffeedada#", "..cffffeaada#.", "...hffiii###..", "....hlkkki....", "...nlmnmgki...",
      "...nmmnmngki..", "...#mikk#kgki.", "....#mii#iggi.", "....#mmm#.ii..", ".....###......",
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
    ["#"] = { 0, 0, 0 }, a = { 90, 8, 32 }, b = { 106, 8, 32 }, c = { 205, 65, 65 }, d = { 164, 16, 57 },
    e = { 238, 106, 115 }, f = { 222, 156, 131 }, g = { 82, 74, 139 }, h = { 255, 213, 180 },
    i = { 164, 90, 82 }, j = { 197, 123, 106 }, k = { 65, 65, 106 }, l = { 49, 32, 74 }, m = { 115, 57, 65 },
    n = { 131, 131, 189 },
  },
  views = {
    {
      ".......aa......", ".....bbcbb.....", "...bbccdccbb...", "..adccdccccda..", "..#cecccccec#..",
      ".acccceeecccca.", ".acdcbdccdccca.", ".#dcdffaccdcd#.", ".#dcbfffbccdd#.", "..#df#hhh#bd#..",
      "addah#hhh#hadda", ".adafhhhhhfbda.", "..ad#ifjfi#da..", "..##kllbllk##..", ".mdk#kkdkk#kdm.",
      ".mfiakkckkaifm.", "..m#gddlddg#m..", "...#nnglgnn#...", "...#aa#.#aa#...", "....##...##....",
    },
    {
      "......ba.......", ".....bbcbb.....", "...bbccdccbb...", "..adcccccccdb..", "..aceccccceca..",
      ".bcccecccecccb.", ".bcccccccccccb.", ".#dcccccccccd#.", ".#ddcccccccdd#.", "..#dcddcddcd#..",
      "adadddddddddada", ".addbdddddbdda.", "..abaddaddbba..", "...#kaakaak#...", ".mdk#kkkkk#kdm.",
      ".mfmakkkkkamfm.", "..m#gdddddg#m..", "...#nnk#knn#...", "...#aa#.#aa#...", "....##...##....",
    },
    {
      "..bbbb.......", "..bcccbba....", "...bdccccb...", "..bcccccceb..", ".accccceecdb.", "bdbceccccddb.",
      "bdabccdcdddb.", "abffbccdddd#.", ".mf#fbcbddd#.", ".mh#hacbdda..", ".mhhhadaddddb", "..mhhfaddbda.",
      "...mmll#ada..", "...lk#kl#aa..", "...#k#mi#....", "...#kmhf#....", "...#bnmmm....", "....#nn#.....",
      "...#aab#.....", "....###......",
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
