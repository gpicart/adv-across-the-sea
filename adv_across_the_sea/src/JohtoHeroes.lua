-- Ethan and Lyra on the map, drawn by hand a pixel at a time: dressed as in
-- HeartGold and SoulSilver, but as wide and as tall as Red, Leaf, Brendan and
-- May (14 by 20 pixels, Lyra's pigtails 16) and with their simple faces, so
-- that the six look like one game.  No file of a game is here.  They are
-- drawings like the ones of src/JohtoCast.lua, which has them too, with
-- `colors` of their own, fifteen at most as on the GBA.
local Heroes = {}

Heroes.ethan = {
  colors = {
    ["#"] = { 0, 0, 0 }, e = { 33, 41, 66 }, k = { 58, 66, 74 }, K = { 82, 115, 123 }, Y = { 255, 197, 49 },
    y = { 206, 132, 33 }, u = { 123, 66, 66 }, F = { 255, 214, 165 }, d = { 222, 148, 115 }, O = { 255, 115, 74 },
    R = { 206, 58, 58 }, W = { 255, 255, 255 }, w = { 181, 181, 214 },
  },
  head = {
    {
      "....eyyyyyye....", "...eKYYYYYYke...", "..eKYYYYYYYYke..", "..ekYYYYYYYYke..", ".#kkYYYYYYYYkk#.",
      ".#k####YYYYykk#.", ".##KKKk#YYyykk#.", ".##kKKkk#yyyk##.", ".d#k#dk#uuyd##d.", ".ud#Fd#FF#dF#du.",
      "..#udF#FF#Fdu#..", "...##uddddu##...",
    },
    {
      "....eyyyyyye....", "...ekYYYYYYke...", "..eKkYYYYYYkke..", "..ekkYYYYYYkke..", ".#kkkYYYYYYkkk#.",
      ".#kkkyYYYYykkk#.", ".#ekkkyyyykkke#.", ".##eekkkkkkee##.", ".d#KKKKKKKKKK#d.", ".u#kKKKKKKKKk#u.",
      "..##kkkkkkkk##..", "...##eeeeee##...",
    },
    {
      "....eeeeeeee....", "...eyYYYYYYye...", "..eyYYYkkYYYye..", "..yYYkKKkkYYy##.", ".KyYkkkkkkkYykk#",
      ".KyYkkkkkkkyyk#k", ".#uykkkkkkkyykk#", "..#eeeeeeeeeee#.", "..udFdkddkkkk#..", "..dF#FkFduk##...",
      "..uF#ddddukk#...", "...udddduu##....",
    },
  },
  stand = {
    {
      "..#OR#uddu#RO#..", ".uFRRw#kk#wRRFu.", ".udRRWwkkwWRRdu.", "..##RRWwwWRR##..", "...#ekkkkkke#...",
      "...#kke##ekk#...", "...#Www##wwW#...", "....###..###....",
    },
    {
      "..#OR#eeee#RO#..", ".uFRRkwWWwkRRFu.", ".udRRwWWwwkRRdu.", "..##RwWwwwkR##..", "...#ekwwwkke#...",
      "...#kke##ekk#...", "...#www##www#...", "....###..###....",
    },
    {
      "....#wuRR#ww#...", "....#RORR#Ww#...", "....#RdFRwWw#...", "....#udd#www#...", ".....#kkke##....",
      ".....#kke#......", ".....#Www#......", "......###.......",
    },
  },
  step = {
    {
      "..#OR#uddu#RR#..", ".#RRRw#kk#wRO#..", "#FdRRWwkkwWRR#..", "#dd#RRWwwWRFd#..", ".###ekkkkkkud#..",
      "...#kkkk#kk##...", "...#ekke###.....", "....#Www#.......", ".....###........",
    },
    {
      "..#OR#eeee#RR#..", ".#RRRkwWWwkRO#..", "#FdRRwWWwwkRR#..", "#dd#RwWwwwkFd#..", ".###ekwwwkkud#..",
      "...#kkkk#kk##...", "...#ekke###.....", "....#www#.......", ".....###........",
    },
    {
      "....#wuRR#ww#...", "....#RORR#Ww#...", "...#RRdRRwWw#...", "..#Fd#RRRkw##...", "..#dd#kkkkk#....",
      "..##kkke#kkk#...", ".#Wwk##.#ekw#...", "..###....#ww#...", "..........##....",
    },
    {
      "....#wuRR#ww#...", "....#RORR#Ww#...", "....#RRROwWw#...", "....##RRRFdw#...", ".....#kkkudu#...",
      "...##kke#kk##...", "...#Wwk#.#kw#...", "....###..#ww#...", "..........##....",
    },
  },
}

Heroes.lyra = {
  colors = {
    ["#"] = { 0, 0, 0 }, e = { 57, 66, 115 }, W = { 239, 239, 255 }, w = { 189, 189, 222 }, O = { 255, 107, 82 },
    R = { 206, 58, 58 }, a = { 82, 41, 41 }, u = { 132, 74, 66 }, h = { 173, 115, 82 }, F = { 255, 214, 165 },
    d = { 222, 148, 115 }, N = { 74, 115, 181 }, n = { 57, 66, 115 }, Y = { 255, 214, 82 }, y = { 206, 148, 49 },
  },
  head = {
    {
      "....eeeeeeee....", "..eeWWWWWWWWee..", "..eWWWWWWWWWwe..", ".eWWWWWWWWWWwwe.", ".eWWWWWWWWWwRRe.",
      "#eRRwwwwwwRRORe#", "uaaROOOOOORRRaau", "#uu#aauuuuaa#uu#", ".#u#dduuuudd#u#.", "..#uFd#FF#dFu#..",
      "..#udF#FF#Fdu#..", "...##uddddu##...",
    },
    {
      "....eeeeeeee....", "..eeWWWWWWWWee..", "..eWWWWWWWWWwe..", ".eWWWWWWWWWWwwe.", ".eWWWWWWWWWWwwe.",
      "#eRwWWWWWWwwwRe#", "uaRRwwwwwwwwRRau", "#uuaRRRRRRRRauu#", ".#u#auhhhhua#u#.", "..##auuuuuua##..",
      "...#aauuuuaa#...", "...##aaaaaa##...",
    },
    {
      "....eeeeeee.....", "..eeWWWWWWWee...", ".eWWWWWWWWWWwe..", ".eWWWWWWWWWwwwe.", ".eRRWWWWWWwwwwe.",
      ".eeRRwwwwwwRRR#.", "..uaROOOOORRR##.", "..udauuhhuu##uu#", "..dF#duhuua#auua", "..uF#dduuua#aau#",
      "...udddduua.###.", "....uuuuaa#.....",
    },
  },
  stand = {
    {
      "..#OR#uddu#RO#..", ".uFRNwWaaWwNyFu.", ".udRNNwRRwNYydu.", "..##nNNNNNnYy#..", "...#nnNNNNny#...",
      "...#Fd#nn#dF#...", "...#ROR##ROR#...", "....###..###....",
    },
    {
      "..#OR#aaaa#RO#..", ".uFyNwWWWWwNRFu.", ".udYyNwWWwNNRdu.", "..#YynRRRRNn##..", "...#ynNNNNnn#...",
      "...#Fd#nn#dF#...", "...#ROR##ROR#...", "....###..###....",
    },
    {
      "....#wRRO#......", "....#NRORR#.....", "....#NRdFRy#....", "....#nNudYYy#...", ".....#nNnyy#....",
      ".....#dFd##.....", ".....#ORR#......", "......###.......",
    },
  },
  step = {
    {
      "..#OR#uddu#RR#..", ".#RRNwWaaWwNy#..", "#FdRNNwRRwNYy#..", "#dd#nNNNNNnFd#..", ".###nnNNNNnud#..",
      "...#nFdn#Fd#....", "....#Fdn###.....", "....#ORR#.......", ".....###........",
    },
    {
      "..#OR#aaaa#RR#..", ".#RyNwWWWWwNR#..", "#FdYyNwWWwNNR#..", "#dd#ynRRRRNFd#..", ".###ynNNNNnud#..",
      "...#nFdn#Fd#....", "....#Fdn###.....", "....#ORR#.......", ".....###........",
    },
    {
      "....#wRRO#......", "....#NRORR#.....", "...#RRdRRNy#....", "..#Fd#RNNYYy#...", "..#dd#nNNYyy#...",
      "..##dFn#nnn#....", ".#ORd##.#dF#....", "..###...#RRR#...", ".........###....",
    },
    {
      "....#wRRO#......", "....#NRORR#.....", "....#NRROOy#....", "....#nNRRFdy#...", ".....#nNnudy#...",
      "...##Fdn#nn##...", "...#ORd#.#Fd#...", "....###..#RR#...", "..........##....",
    },
  },
}

return Heroes
