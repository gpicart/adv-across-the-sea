-- What sets KURT's BALLS apart, over a POKé BALL (src/KurtBallPainter.lua):
-- `shell`, the four colours of its red half, and `bag` and `thrown`, what is
-- drawn on it with the letters of `colors`, in the bag and in a battle, from
-- the cell x, y.  The GS BALL is one more, which nobody throws; `base` is its
-- lower half.
return {
  ["FAST BALL"] = {
    shell = { { 255, 148, 49 }, { 222, 99, 49 }, { 255, 222, 156 }, { 148, 66, 41 } },
    colors = { Y = { 255, 222, 66 }, y = { 214, 165, 41 } },
    bag = { x = 4, y = 4, rows = {
      ".....YYYYY......", "......YYYYYy....", "........YYYYy...", ".........YYYy...", ".......YYYYy..Y.",
      "......YYYYYYyyYy", "........YYYYy.Yy", ".......YYYyy.YYy", "......YYyy..YYy.", ".......y....Yy..",
    } },
    thrown = { x = 2, y = 3, rows = {
      "....YYY.....", "....YYYY....", "......YY.Y..", ".....YYYYYy.", ".......YYyY.", "........yYy.",
    } },
  },
  ["LEVEL BALL"] = {
    shell = { { 247, 189, 148 }, { 214, 140, 99 }, { 255, 239, 222 }, { 132, 74, 58 } },
    colors = { K = { 107, 99, 99 }, k = { 74, 66, 74 }, w = { 214, 206, 206 }, R = { 231, 66, 58 },
      r = { 173, 41, 49 } },
    bag = { x = 4, y = 4, rows = {
      ".....KKKKKK.....", "...KKKKKKKKKk...", "..KwwKKKKKKKkk..", ".RRRwKKKKKKRRRk.", ".RRRRKKKKKRRRrk.",
      "..KRRRKKKRRRrk..", "...KRRRKRRRrk...", ".....RRRRRr.....", "......RRRr......", ".......Rr.......",
    } },
    thrown = { x = 2, y = 3, rows = {
      "....KKKK....", "..KwKKKKKk..", "..KKKKKKkk..", ".RRKKKKKkRR.", "..RR..RRRr..", "...R........",
    } },
  },
  ["LURE BALL"] = {
    shell = { { 66, 156, 222 }, { 41, 107, 181 }, { 206, 239, 255 }, { 33, 66, 115 } },
    colors = { R = { 239, 82, 99 }, r = { 189, 49, 74 }, Y = { 255, 222, 90 }, p = { 255, 156, 165 } },
    bag = { x = 4, y = 4, rows = {
      ".....pRRRRR.....", "....pRRRRRRRr...", ".....RRRRRRRRr..", "......RYRRYRRYr.", "......RYRRYRRYr.",
      "......RYYRYYRYr.", "......RRYRRYRr..", ".......RRRRRr...", ".........rr.....",
    } },
    thrown = { x = 2, y = 3, rows = {
      "....RRRR....", "...pRRRRRr..", "....RYRYRr..", "....RYRYRYr.", "......RRRr..",
    } },
  },
  ["HEAVY BALL"] = {
    shell = { { 148, 165, 181 }, { 107, 123, 148 }, { 222, 231, 239 }, { 66, 74, 99 } },
    colors = { o = { 49, 49, 49 }, U = { 82, 132, 222 }, u = { 49, 90, 173 }, l = { 156, 198, 255 } },
    bag = { x = 1, y = 3, rows = {
      "......................", "......................", "......................", "..ooo............ooo..",
      ".olUUo..........olUUo.", ".oUUUu..........oUUuo.", ".oUUuu.....UU...oUuuo.", "..ouu.....lUUU...uuo..",
      ".....lUU..UUUu........", ".....UUUu.UUuu........", ".....UUu...uu.........", "......u...............",
    } },
    thrown = { x = 1, y = 3, rows = {
      "..............", "..............", ".oo........oo.", ".olU......lUo.", ".oUu.lU...Uuo.",
      "..ou.Uu.Uu.u..", "........uu....",
    } },
  },
  ["LOVE BALL"] = {
    shell = { { 239, 123, 181 }, { 198, 82, 148 }, { 255, 222, 239 }, { 123, 49, 99 } },
    colors = { P = { 255, 189, 222 }, W = { 255, 231, 247 } },
    bag = { x = 4, y = 4, rows = {
      "................", "......PPP.PPP...", "......PPPPPPPP..", "......PWPPPPPP..", "......PPPPPPPP..",
      ".......PPPPPP...", "........PPPP....", ".........PP.....",
    } },
    thrown = { x = 2, y = 3, rows = {
      "............", ".....P.PP...", "....PPPPPP..", ".....PPPP...", ".......P....",
    } },
  },
  ["FRIEND BALL"] = {
    shell = { { 123, 198, 66 }, { 74, 148, 58 }, { 222, 247, 173 }, { 49, 90, 49 } },
    colors = { R = { 239, 90, 66 }, r = { 189, 58, 58 }, Y = { 255, 222, 90 } },
    bag = { x = 4, y = 4, rows = {
      ".....YRRRR......", "......RRRr......", "................", ".........YRR..R.", ".....R...RRRr.Rr",
      ".R..RRr...rr...r", "RRr.Rr..........", "Rr.......YRr..R.", ".........Rrr.Rr.",
    } },
    thrown = { x = 2, y = 3, rows = {
      ".....RR.....", "......r.R...", ".....R...R..", ".R..RRr...r.", "..r.....Rr..", "...R....r...",
    } },
  },
  ["MOON BALL"] = {
    shell = { { 90, 123, 181 }, { 66, 82, 140 }, { 206, 239, 255 }, { 41, 49, 90 } },
    colors = { C = { 99, 206, 247 }, c = { 66, 165, 222 }, Y = { 255, 222, 90 }, y = { 214, 165, 49 } },
    bag = { x = 4, y = 4, rows = {
      ".....CYYYY......", "...CCC..YYYy....", "..C...C...YYy...", ".C.....C..YYy...", ".C.....CY.YYy...",
      "CCCC.CCCYYYy....", "CCCCCCCc.yy.....", "CCCCCCcc........", ".CCCCcc.........", "..cc............",
    } },
    thrown = { x = 2, y = 3, rows = {
      "....CYYY....", "..C.C.CYy...", "..C.CC.Yy...", ".CCCC.YYy...", ".CCc.yy.....", "..c.........",
    } },
  },
  ["GS BALL"] = {
    shell = { { 247, 198, 58 }, { 214, 148, 41 }, { 255, 239, 165 }, { 156, 99, 33 } },
    base = { { 214, 222, 239 }, { 148, 156, 181 } },
    colors = { G = { 132, 74, 25 }, g = { 255, 239, 165 } },
    bag = { x = 8, y = 7, rows = {
      ".GGG..GGG.", "Gg...Gg...", "G.GG..GG..", "Gg.G.g..Gg", ".GGG.GGG..",
    } },
  },
}
