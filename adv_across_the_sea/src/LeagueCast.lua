-- WILL and KAREN of the ELITE FOUR on the map, and an ABRA, drawn a pixel at a
-- time after how HeartGold and SoulSilver dress them: nothing here is taken
-- from any game.  What the fields are is written in src/JohtoCast.lua, which
-- has them too.
local LeagueCast = {}

LeagueCast.will = {
  colors = {
    ["#"] = { 0, 0, 0 }, F = { 255, 214, 181 }, f = { 247, 189, 148 }, d = { 222, 148, 115 },
    W = { 255, 255, 255 }, w = { 197, 197, 214 }, H = { 206, 115, 181 }, h = { 239, 165, 214 },
    k = { 115, 49, 115 }, N = { 41, 33, 66 }, R = { 206, 57, 74 }, r = { 148, 33, 57 }, Y = { 255, 214, 90 },
    t = { 66, 66, 99 }, T = { 99, 99, 132 },
  },
  head = {
    {
      ".....######.....", "...##hhhHHH#....", "..#hhhHHHHHH#...", "..#hHHHkHHHHk#..", ".#hHHkFFkHHHk#..",
      ".#hHkFFFFkHHk#..", ".#HNNNFFNNNkk#..", ".#HNWNNNNWNkk#..", "..#NNNFFNNNfk#..", "..#fFFffFFfd#...",
      "..#dfFWWFfdd#...", "...#dfFFfd##....",
    },
    {
      ".....######.....", "...##hhhHHH#....", "..#hhhHHHHHH#...", "..#hHHHHHHHHk#..", ".#hHHHHHHHHHk#..",
      ".#hHHHHHHHHkk#..", ".#HHHkHHkHHkk#..", ".#HHHHHHHHkkk#..", "..#HkHkHkHkk#...", "..#dkkkkkkkd#...",
      "..#ddffffddd#...", "...##dddddd#....",
    },
    {
      "................", ".....######.....", "...##hhHHHH##...", "...#hhHHHHHHk#..", "..#hHHHHHHHHk#..",
      "..#FkHHHkHHkk#..", "..#NNNNNkkHkk#..", "..#NWNNNddkkk#..", "..#NNFFfdFkk#...", ".#FFFFFfddk#....",
      "..#WFfFfdd#.....", "...#ffdd##......",
    },
  },
  stand = {
    {
      "...#RW#ff#WR#...", "..#RRWWwWWRRr#..", ".#RRrRWYWRrRRr#.", ".#Rr#RrWrRR#Rr#.", ".#Rr#RRYRRr#Rr#.",
      ".#rr#RRrRRr#rr#.", "..#Yr#RYRr#rY#..", "..#WW#RRRr#WW#..", "...##RrttRr##...", "....#Rt##tr#....",
      "....#Tt##Tt#....", "...#Ttt##Ttt#...", "...####..####...",
    },
    {
      "...#RRRRRRRr#...", "..#RRRRRRRRRr#..", ".#RRrRRRRRRrRr#.", ".#Rr#RRRRRr#Rr#.", ".#Rr#RRrRRr#Rr#.",
      ".#rr#RRrRRr#rr#.", "..#Yr#RrRr#rY#..", "..#WW#RrRr#WW#..", "...##RRrRRr##...", "....#Rr##Rr#....",
      "....#rt##tr#....", "...#Ttt##Ttt#...", "...####..####...",
    },
    {
      "....#WRRRr#.....", "....#WRRrr#.....", "....#RRrRr#.....", "....#RRrRr#.....", "....#RRrRr#.....",
      "....#RrrRr#.....", "....#rYYrr#.....", "....#rWWrr#.....", "....#RRrRr#.....", ".....#tRRr#.....",
      ".....#Tttr#.....", "....#Tttt#......", "....#####.......",
    },
  },
}

LeagueCast.karen = {
  colors = {
    ["#"] = { 0, 0, 0 }, F = { 255, 214, 181 }, f = { 247, 189, 148 }, d = { 222, 148, 115 },
    W = { 255, 255, 255 }, H = { 165, 206, 239 }, h = { 214, 239, 255 }, k = { 99, 140, 198 },
    e = { 66, 82, 148 }, Y = { 255, 222, 99 }, y = { 222, 165, 57 }, P = { 255, 247, 239 }, i = { 222, 66, 90 },
    p = { 189, 181, 206 },
  },
  head = {
    {
      ".....#####......", "...##hhhHH##....", "..#hhhHhhHHH#...", ".#hhHHkkhHhHk#..", ".#hHhkFFkhHhk#..",
      "#hhHkFFFFkHhHk#.", "#hHHeeFFeekhHk#.", "#hHk#WFFW#khHk#.", "#hHk#FFFF#fhHk#.", "#hhHfFFffdkhhk#.",
      "#hHhkdiifdhHHk#.", "#hhHk#dd##hHhk#.",
    },
    {
      ".....#####......", "...##hhhHH##....", "..#hhhHhhHHH#...", ".#hhHhhhhHhHk#..", ".#hhHhhhhHhHk#..",
      "#hhHhhhhHhhHHk#.", "#hhHhhhHHhhHHk#.", "#hHhhhhHhhHhHk#.", "#hHhhhHHhhHhHk#.", "#hhHhhHhhhHhHk#.",
      "#hhHHhHhhHHhHk#.", "#HhhHhHHhHhHHk#.",
    },
    {
      "................", ".....######.....", "...##hhhHHH##...", "...#hhhhhHHHk#..", "..#kkhhhhhHHHk#.",
      "..#FFkhHhhhHHk#.", "..#eeFkhHhhhHk#.", "..#W#FfhHhhhHHk#", "..#F#FfdHhhHhHk#", ".#FFFFfdHhHhhHk#",
      "..#iFfddhHhHhHk#", "...#fdd#hHHhHHk#",
    },
  },
  stand = {
    {
      "#hHk#YddY##hHk#.", ".#kFYYffYYFkHk#.", "..#FyYYYYYfFk#..", "..#Fd#YYYy#Fd#..", ".#Ff#YYYYy#fF#..",
      ".#fd#yYYyy#df#..", "..#YfPPYPPpfY#..", "...#fPPPPPpf#...", "....#PPppPp#....", "....#PP##Pp#....",
      "....#Pp##Pp#....", "....#Ff##Ff#....", "....#Yy##Yy#....", "....###..###....",
    },
    {
      "#HhhHhhHhHhHHk#.", ".#HhHhhHhHhHk#..", "..#kHHhHHhHk#...", "..#FkkHkkHkF#...", ".#Ff#YkYkY#fF#..",
      ".#fd#yYYyy#df#..", "..#YfPPPPPpfY#..", "...#fPPPPPpf#...", "....#PPppPp#....", "....#PP##Pp#....",
      "....#Pp##Pp#....", "....#Ff##Ff#....", "....#Yy##Yy#....", "....###..###....",
    },
    {
      "....#YffhHHhHk#.", "....#YYFfkhHHk#.", "....#YYFfkHHk#..", "....#YyFfdkk#...", "....#YyFfd#.....",
      "....#yyFfd#.....", "....#PPYfd#.....", "....#PPPFf#.....", "....#PPPpp#.....", ".....#PPp#......",
      ".....#PPp#......", ".....#FFf#......", "....#YYyy#......", "....#####.......",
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
