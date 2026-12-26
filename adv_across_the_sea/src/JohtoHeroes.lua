-- Ethan and Lyra on the map, drawn by hand a pixel at a time after how
-- HeartGold and SoulSilver dress them, with FireRed's bright colours; no file
-- of a game is here.  They are drawings like the ones of src/JohtoCast.lua,
-- which has them too, with `colors` of their own, fifteen at most as on the
-- GBA, and `wide`: Lyra's pigtails don't fit in a common man's 16 pixels.
local Heroes = {}

Heroes.ethan = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, F = { 255, 214, 181 }, K = { 74, 107, 115 }, O = { 255, 115, 74 }, R = { 230, 74, 58 },
    W = { 255, 255, 255 }, Y = { 255, 189, 41 }, d = { 222, 148, 115 }, e = { 33, 41, 66 }, k = { 58, 66, 74 },
    r = { 148, 41, 41 }, u = { 123, 66, 66 }, v = { 156, 148, 189 }, w = { 197, 197, 214 }, y = { 206, 132, 33 },
  },
  head = {
    {
      ".....kkkkkkk.....", "...##KYYYYYK##...", "..#KKYYYYYYYkk#..", ".#KKkYYYYYYYkkK#.", ".#KKkYYYYYYYykk#.",
      ".#Kk##YYYYYYykk#.", ".#k#KK##YYYYykk#.", ".##KKKKK#YYyykk#.", "u#kk#KK#yyyyykk#u", "d##k####uuyyk###d",
      "u#u#dvkuuukvd#u#u", "..#ddW#ddd#Wdd#..", "..#udFFFFFFFdu#..", "...#udFFdFFdu#...",
    },
    {
      ".....yyyyyyy.....", "...##kYYYYYk##...", "..#KkYYYYYYYkk#..", ".#KKkYYYYYYYkkK#.", ".#KkkYYYYYYYkkK#.",
      ".#KkkyYYYYYykkK#.", ".#kkkyyyyyyykkk#.", "u#kkkkyyyyykkkk#u", "d#eekkkkkkkkkee#d", "du#eeeeeeeeeee#ud",
      "##KKKKKKKKKKKKK##", "..#KKKKKKKKKKK#..", "..#kkKKKKKKKkk#..", "...###########...",
    },
    {
      "........#####........", "......##KKKKK##......", ".....#YYYYYYYYYy.##..", "....yYYYYKKKYYYykKK#.",
      "...uYYYKKkkkKYYykKKK#", "..KuYYKkkkkkkkYyk#KK#", "..KKyYkkkkkkkkyykkKK#", "..KKyykkkkkkkkyykKKk#",
      "...kyyekkkkkkkkkkKk#.", "....#yeeeeeeeeekkk#..", ".....ud#vkdkddkkK#...", ".....ud#Wddddkkkk#...",
      ".....dFFFFddddkkk#...", "......dFFFddduk##....",
    },
  },
  stand = {
    {
      "..#OR#wdddw#RO#..", ".#ORRwkKKKkwRRO#.", "#FdRRWkKKKkWRRdF#", "#FF#RRWwkwWRR#FF#", ".###rRRwwwRRr###.",
      "...#kKKkkkKKk#...", "...#kkk###kkk#...", "...#wWw#.#wWw#...", "....###...###....",
    },
    {
      "..#RO#KKKKw#OR#..", ".#ORRkKKKwwkRRO#.", "#FdRRkwwWWvkRRdF#", "#FF#rwWWwvkrr#FF#", ".###kwwwvvkkk###.",
      "...#kvvvvKKkk#...", "...#kkk###kkk#...", "...#wwv#.#vww#...", "....###...###....",
    },
    {
      "......#wkuu#vw#......", "......#RORRuWww#.....", "......#OORRrWWw#.....", "......#RRdRrwWw#.....",
      ".......#dFdkvw#......", ".......#FFkkk#.......", ".......#kKkk#........", ".......#wWwv#........",
      "........####.........",
    },
  },
  step = {
    {
      "..#OR#wdddw#RO#..", ".#ORRwkKKKkwRRO#.", "#dFRRWkKKKkWRRRO#", "#dd#RRWwkwWRRrdF#", ".##rrRRwwwRRr#FF#",
      "...#kKKkkkKkk###.", "...#kKKk#kkk#....", "....#kKk###......", "....#wWw#........", ".....###.........",
    },
    {
      "..#RO#KKKKw#OR#..", ".#ORRkKKKwwkRRO#.", "#dFRRkwwWWvkRRRO#", "#dd#rwWWwvkrrrdF#", ".##kkwWWwvkkk#FF#",
      "...#kvvvvKKkk###.", "...#kkkk#kkk#....", "....#kKk###......", "....#wwv#........", ".....###.........",
    },
    {
      "......#wkuu#vw#......", "......#RORRuWww#.....", ".....#dROORrWWw#.....", "....#FFdRRRrwWw#.....",
      "....#FF#RRkkvw#......", ".....##kKKkkk#.......", "....#wkKk#kkkk#......", "....#Ww##..#kvw#.....",
      ".....##.....###......",
    },
    {
      "......#wkuu#vw#......", "......#RORRuWww#.....", "......#RROOruWw#.....", "......#RRROdFww#.....",
      ".......#RkkdFF#......", "......#kKKkk##.......", ".....#wKkk#kkk#......", ".....#Ww##.#vww#.....",
      "......##....###......",
    },
  },
}

Heroes.lyra = {
  wide = true,
  colors = {
    ["#"] = { 0, 0, 0 }, F = { 255, 214, 181 }, N = { 62, 98, 144 }, O = { 248, 108, 98 }, R = { 206, 58, 60 },
    W = { 236, 236, 250 }, Y = { 250, 216, 92 }, a = { 88, 36, 36 }, d = { 222, 148, 115 }, n = { 46, 58, 84 },
    u = { 122, 66, 64 }, v = { 166, 158, 204 }, w = { 204, 204, 222 }, y = { 198, 148, 56 },
  },
  head = {
    {
      "..........vvvvvvv..........", "........NNWWWWWWWNN........", ".......NWWWWwwwWWWWN.......",
      "......#WWwWWWwWWWwWW#......", "......#WwWWWWwWWWWwW#......", ".....#wWWWWWWwWWWWWOw#.....",
      ".#...#wWWWWWWwWWWWROR#...#.", "#a#..#wwWWWWWwWWWWRRa#..#a#", "#aa###RwwWWWWwWWWwRau###aa#",
      ".#auauROOOOOOOOOOOORauaua#.", ".#aau#duwvWWWWWWWvwud#uaa#.", "..#aau#uadvNuuuNvdau#uaa#..",
      "...####uudW#ddd#Wduu####...", ".......#dFFFFFFFFFd#.......", "........#uFFFdFFFu#........",
    },
    {
      "..........vvvvvvv..........", "........NNWWWwWWWNN........", ".......NWWWWwwwWWWWN.......",
      "......#WWWwwWWWwwWWW#......", "......#WWwWWWWWWWwWW#......", ".....#wWWwWWWWWWWwWWw#.....",
      ".....#RwwWWWWWWWWWwwR#.....", ".....#ORvwWWWWWWWwvRO#.....", ".#...#aRvwwWWWWWwwvRa#...#.",
      "#a#..aauvwwwwwwwwwvuaa..#a#", "#aa###aauvwwwwwwwvuaa###aa#", "#auaaa#aauvwwwwwvuaa#aaaua#",
      ".#auuuu#aauuuuuuuaa#uuuua#.", "..#aauu.##aauuuaa##.uuaa#..", "...####...#######...####...",
    },
    {
      ".......vvvvvv.........", ".....NNWWWWWWNN.......", "....NWWwwwwWWvWN......", "....#WwWWWWwWWvWN.....",
      "...#wWWWWWWWwWWvw#.##.", "..#WROWWWWWWwWWWvN#a#.", "..#WWROWWWWWwWWWvNaa#.", "..#wWWROWWWWWWWwvN##..",
      "...#wWROOWWOWWOwvN....", "....#wRRROORRORwv#....", "....#uRRRRRRRRuwvv#...", "....udNWuuauudau##aua#",
      "....dd#Wuuauuaa#aauua#", "....dFFFFuauaa#aauaa#.", ".....uFFduuau##.####..",
    },
  },
  stand = {
    {
      "..#OR#wwWww#RO#..", ".#ORRNwWaWwNRYO#.", "#FdRRNNwwwNNYYdF#", "#FF#RNNNNNNNYYyF#", ".##.#NnNnNnNyYy#.",
      "...#nNNNnNNNn#...", "...#FFd###dFF#...", "...#RRR#.#RRR#...", "....###...###....",
    },
    {
      "..#RO#wwwww#OR#..", ".#OYYNwWWWwNRRO#.", "#FYYRNNwwwNNRRdF#", "#FyYYnRRRRRnRR#F#", ".##yy#NnNnN####..",
      "...#nNNNnNNNn#...", "...#FFd###dFF#...", "...#RRR#.#RRR#...", "....###...###....",
    },
    {
      "......#wWRR##........", "......#NORRR#........", "......#NORRY#........", "......#NRdYYy#.......",
      ".......#NFdYy#.......", ".......#NNnyy#.......", ".......#FFd##........", ".......#RRRR#........",
      "........####.........",
    },
  },
  step = {
    {
      "..#OR#wwWww#RO#..", ".#ORRNwWaWwNRYO#.", "#dFRRNNwwwNNYYRO#", "#dd#RNNNNNNNYyRF#", ".##.#NnNnNnNyy#F#",
      "...#nNNNnNNNn###.", "...#FFd##dFF#....", "....#RRR####.....", "....#RRR#........", ".....###.........",
    },
    {
      "..#RO#wwwww#OR#..", ".#OYYNwWWWwNRRO#.", "#dYYRNNwwwNNRRRO#", "#dyYYnRRRRRnRRRF#", ".##yy#NnNnN###F#.",
      "...#nNNNnNNNn##..", "...#FFd##dFF#....", "....#RRR####.....", "....#RRR#........", ".....###.........",
    },
    {
      "......#wWRR##........", "......#NORRR#........", ".....#dRORRYR#.......", "....#FFRRRYYy#.......",
      "....#F#NNNYYy#.......", ".....##NNNnyy#.......", "....#RFF##FFd#.......", "....#RR##.#RRR#......",
      ".....##....###.......",
    },
    {
      "......#wWRR##........", "......#NORRR#........", "......#NRORRR#.......", "......#NRRYdFF#......",
      ".......#NNYYFF#......", "......#NNNnyy#.......", ".....#FFF##dFF#......", "....#RRR#..#RRR#.....",
      ".....###....###......",
    },
  },
}

return Heroes
