-- The three beasts of ECRUTEAK CITY's legend on the map, for src/JohtoCast.lua:
-- bigger than the other POKéMON, and seen from the front, from behind and from
-- the side.
local JohtoBeasts = {}

JohtoBeasts.raikou = {
  wide = true,
  colors = {
    ["#"] = { 24, 24, 36 }, P = { 148, 90, 239 }, p = { 99, 49, 181 }, q = { 198, 140, 255 },
    W = { 255, 255, 255 }, w = { 189, 189, 206 }, k = { 66, 74, 82 }, g = { 99, 107, 115 }, R = { 206, 33, 49 },
    Y = { 255, 206, 74 }, y = { 206, 148, 41 }, x = { 132, 82, 41 },
  },
  views = {
    {
      "..........###..........", "........##qPq##........", ".......#PqqqqqP#.......", ".......#PPqPqPP#.......",
      "....###pPWWPWWPp###....", "....#qqppWWpWWppqq#....", "...#P##p#ww#ww#p##P#...", "..##pg#gkkgggkkg#gp##..",
      ".#qPkp#kgggggggk#pkPq#.", "#PPPPwwkgggggggkwwPPPP#", "#PpPgWwx#ggggg#xwWgPpP#", "#PPkWWWY#ggggg#YWWWkPP#",
      "#ppkWWWRR#g#g#RRWWWkpp#", ".#ppwWWWWW#W#WWWWWwpp#.", "..###wwwwww#wwwwww###..", "....#k#gwwgWgwwg#k#....",
      "...#yYyg#W#W#W#gyYy#...", "...#kYYywWgwgWwyYYk#...", "...##kYYWWWWWWWYYk##...", "...#ykYWwWWWWWwWYky#...",
      "...#yYYWWw###wWWYYy#...", "...#ykYYw#...#wYYky#...", "..#yyYYY#.....#YYYyy#..", ".#wwxYYY#.....#YYYxww#.",
      "..##YYY#.......#YYY##..", "...#ggY#.......#Ygg#...", "..#wWWW#.......#WWWw#..", "..#####.........#####..",
    },
    {
      ".........##.##.........", "........#WW#WW#........", "........#wWwWw#........", ".....####WWWWW####.....",
      ".....#ggWWkkkWWgg#.....", ".....#gggqqPqqggg#.....", "....#WWpPqqqPPPpWW#....", "....#wgpPqqPPPPpgw#....",
      "....#qpkPPPPPPPkpq#....", "..##kqqpPPPPPPPpqqk##..", "##qPkqPpPPPPPPPpPqkPq##", "#PPPkPPpPPPPPPPpPPkPPP#",
      "#PPPpPp#pPP#PPpppPpPPP#", "#pPPppp#pp#W#pp#pppPPp#", ".#ppp#p#p#WWW#p#p#ppp#.", "..###yyYy#wWw#yYyy###..",
      "....#yYYYw#W#wYYYy#....", "....#YYyyw#W#wyYYY#....", "...#YkYYw#W#wwyYYkY#...", "...#kYYYw#WW#wwYYYk#...",
      "...#YYYyw##W#wwyYYY#...", "...#kYYyw##w##wyYYk#...", "...#YYYy#.###.#yYYY#...", "...#Yyyy#.....#yyyY#...",
      "...#Yyyy#.....#yyyY#...", "...#yyy##.....##yyy#...", "..#yyyy#.......#yyyy#..", "..#####.........#####..",
    },
    {
      "..................###...........", "......####.......#qqP#..........", ".....#WWWg#....##PqPPP#.........",
      "...##gg#gk#...#qkPPPkq#.........", "..#g#gggg#g#..#PPkpkqqq#.##.....", "..#kggg##WWk##pPPPpkpPp##W#..#..",
      ".#ggk##yWWWwPPPPPPppkkp##WW##W#.", "##ggg##wWWWwkpPPPPkPqq#.#w#WWWW#", "#wk#YRRgWWwwy#p#PPPPPP#.#w##WWw#",
      ".#wwwwwWWww#yYxyy#pppp###w#.#w#.", ".#wwwwwwwwgyYYYkkYk#YYxw#w#..#..", ".#W#W#gggyyYYYYykYkYYYYw#w#.....",
      "...######wyYYYyYYYYYYYY###......", ".....#.#gWWYkYYyYYYYYky#........", ".......#ygWYkkky#ywxYYk#........",
      ".......#ywkYYkk#.#xkyYYk#.......", ".......#yy##Yk#...#yy#YYY#......", "......#yy#.#Yk#...#y#.#YY#......",
      "......#yy#.#YY#..#yy#..#Y#......", ".....#wy#..#YY#.####..#YYY#.....", ".....####.#YYY#.......#wW#......",
      ".........#WWg#........###.......", ".........#####..................",
    },
  },
}

JohtoBeasts.entei = {
  wide = true,
  colors = {
    ["#"] = { 24, 24, 36 }, N = { 173, 99, 41 }, n = { 123, 66, 33 }, x = { 82, 41, 33 }, O = { 206, 132, 66 },
    T = { 247, 222, 148 }, t = { 206, 173, 99 }, G = { 255, 214, 66 }, o = { 214, 148, 33 }, R = { 222, 49, 49 },
    r = { 148, 24, 41 }, W = { 255, 255, 255 }, w = { 198, 198, 214 }, g = { 148, 148, 165 }, k = { 74, 74, 90 },
  },
  views = {
    {
      "..........#..........", "........##T##........", "......##nGTGn##......", ".....#G#nGTGn#G#.....",
      ".....#GGoGTGoGG#.....", "....#RoGGGGGGGoR#....", "....#RRooGGGooRR#....", "..##rRWkoGGGokWRr##..",
      ".#gwrRRrwwWwwrRRrwg#.", "#gwwrRrwwgwgwwrRrwwg#", "#wgw#RrwkkTkkwrR#wgw#", ".#ww#RrwktTtkwrR#ww#.",
      "..##NrxwktTtkwxrN##..", "..#gNNxxkktkkxxNNg#..", "...#NNNntttttnNNN#...", "...#NNNNTTTTTNNNN#...",
      "...#NNNxTWTWTxNNN#...", "...#nnNNTTTTTNNnn#...", "....#NNgTTTTTgNN#....", "....#xngwwTwwgnx#....",
      "....#nnxwwwwwxnn#....", "....#NnNnwgwnNnN#....", "....#NOnn###nnON#....", "....#kggk#.#kggk#....",
      "....#kkkk#.#kkkk#....", "....#NNN#...#NNN#....", "....#NNN#...#NNN#....", "...#gWgn#...#ngWg#...",
      "...#gWW#.....#WWg#...", "....###.......###....",
    },
    {
      "..........#..........", ".......#.#G#.#.......", "......#G#nGn#G#......", ".....#GnnNNNnnG#.....",
      ".....#nNONNNONn#.....", ".....#NNNNNNNNN#.....", "....#nNNNNNNNNNn#....", "...#RnNNNNNNNNNnR#...",
      "....#NnnkWWWknnN#....", "..#..#NkWWWWWkN#..#..", "..###gkWWwwwWWkg###..", ".#.#wwkgwWWWwgkww#.#.",
      ".##wwwgggwWwgggwww##.", "..#gwgggWWwWWgggwg#..", "..#gggkgwwwwwgkggg#..", "...#ggNgwwwwwgNgg#...",
      "...#xNNkkwwwkkNNx#...", "...#xNNNkWwWkNNNx#...", "...#NNNNNwwwNNNNN#...", "....#NNNNNkNNNNN#....",
      "....#NNNn###nNNN#....", "....#NNN#...#NNN#....", "....#Nxn#...#nxN#....", "....#kkk#...#kkk#....",
      "....#NOk##.##kON#....", "....#Nn#g#.#g#nN#....", "....#nnn#...#nnn#....", "...#Nnn#.....#nnN#...",
      "...#nnn#.....#nnn#...", "....###.......###....",
    },
    {
      "................................", "....#.####......................", "...#G#NOO#......................",
      "..#GG#TGnO##.......#............", ".#GGGGGrNNN#......#W##..........", ".#GGGnrrNNNn#....#WWWw#.........",
      ".o##W#RRxNN#...##WWWww#.........", ".#wwrRRRrxNN#.#WWwwwkwg#........", "#wWwgRRrrNNNx#wWkWwkkwgg##......",
      "#wwgkRrnNNNNnwwwkWggkwkkwW#.....", ".#wgkRrNNNNNxwgggggkkkwwww#.....", ".#kkxRxNNNNNNkgggggggkkgww#...#.",
      "..##ntxNNNNNNNkkkggggkkgggw#.##.", "....#ttNNNNNNNNNNNkkkkng##gW##..", "....#TtNNNNNNNNNNNNNNNN#..#gg#..",
      "....#TTNNNnnnNNNNNNNNNN#...##...", "....#TTxNNxxnnNNNnNNNNN#........", ".....#TxxnxNNnttttNNNNN#........",
      "......#txxNNx###xnxNNNN#........", "......#nxNNN#...#nnxNNNN#.......", "......#k#NN#.....#nkNNNNn#......",
      "......#kkxx#......#k##nnk#......", "......#nkkk#......#n#.#k##......", ".....#nnxNn#.....#nn#..#N#......",
      "....#knxNNN#....#wnn#.#NN#......", "....##kWNNN#....####..#nNN#.....", "......#WWw#..........#WWW#......",
      ".......###............###.......",
    },
  },
}

JohtoBeasts.suicune = {
  wide = true,
  colors = {
    ["#"] = { 24, 24, 36 }, L = { 107, 173, 247 }, B = { 74, 115, 206 }, C = { 165, 214, 255 },
    P = { 156, 90, 239 }, p = { 115, 57, 189 }, q = { 189, 132, 255 }, W = { 247, 247, 239 },
    w = { 189, 198, 206 }, R = { 206, 49, 66 },
  },
  views = {
    {
      "............BB............", "..........p#CC#p..........", "........pp#CLLC#pp........",
      ".......pq#CLBBLC#qp.......", "......pqP#LBppBL#Pqp......", ".....pqpP#LBqqBL#Ppqp.....",
      "....pqpPp#LBPPBL#pPpqp....", "...pqqq###LBppBL###qqqp...", "...#qqq#CLBLBBLBLC#qqq#...",
      "..p#ppPP#BLBLLBLB#PPpp#p..", ".pWW##ppp##LLLL##ppp##WWp.", "#W##W#pp#BWRLLRWB#pp#W##W#",
      "#W#.#W##BBLWBBWLBB##W#.#W#", "#W#.#W#BLB#WWWW#BLB#W#.#W#", ".pB..#WBLLL#WW#LLLBW#..Bp.",
      ".#Wp..#WLLWwppwWLLW#..pW#.", "..#w#.#WLLWwWWwWLLW#.#w#..", "..#W#.#LLWBWWWWBWLL#.#W#..",
      ".#WW#..BLWw####wWLB..#WW#.", "..##...pLwp#..#pwLp...##..", "......pLL#B#..#B#LLp......",
      "......#LL##....##LL#......", ".....#LLL#......#LLL#.....", ".....####........####.....",
    },
    {
      "............BB............", "...........BLLB...........", "..........BLBBLB..........",
      ".........#BppppB#.........", ".......ppqpqPqqpqpp.......", "......pPqpPqqqqqpPPp......",
      "......pqqPpqqqPpqqqp......", ".....pPpqqpqqqqpqqpPp.....", "....pqqqqqqpPqpqqpqPqp....",
      "..ppppqqpqPpqqpPqpPPpppp..", ".pWWpppqqpqqpqqpPqqpp#WWp.", "#W##w#pppqqqpPqpPppp#W##W#",
      "#W#.#w##ppqpPPpqpp##W#.#W#", "#W#.#W#B#ppqqqpPp#B#W#.#W#", ".pB..#W#B#pPppqp#B#W#..Bp.",
      ".#Wp..#BpPqpp###LLB#..pW#.", "..#w#.#Wppp##wBBLLW#.#w#..", "..#W#.#LL##wwwwLLLL#.#W#..",
      ".#WW#..BLLW####wLLB..#wW#.", "..##...#LLp#..#pLL#...##..", "......BLL#B#..#B#LLp......",
      "......#LL##....##LL#......", ".....#LLB#......#BLL#.....", ".....####........####.....",
    },
    {
      ".........##..####......", "........#qq##qqqP#..#..", "....####qqqqqqqqPq##q#.", "...#q#LL#qqqppppqpPP#..",
      "...##CCL#qqpqqPPpqp###.", "...#CLBL#Ppqqppp###WwW#", "..#CLpLL#pqPp###BB###W#", "..#LppL##pqp#BBBLBWWW#.",
      "##CBpLB#pppp#BLWBWw##..", "#CLBLB#L#p##LLLLpWB#...", ".#CLLLB###LBWWBwW#WB...", ".#LLp##LLLBWBBWBW#LC#..",
      ".##pRWLLLBWBLL#W##LL#..", ".pWRWL##w#WBWB##..#L#..", ".#WWB#Bw##BCW#....#L#..", "..####Bw#.#LL#...#LL#..",
      ".....#B#..#LC#....##...", ".....#L#..#L#..........", "....#LB#..#L#..........", ".....##...BL#..........",
      ".........#LB#..........", "..........##...........",
    },
  },
}

return JohtoBeasts
