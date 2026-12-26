-- Ethan and Lyra, dressed as in HeartGold and SoulSilver: their heads from the
-- front, from behind and from the side, drawn by us from pictures gpicart
-- made, and which colour of `colors`, fifteen at most as on the GBA, takes the
-- place of each one of Red's clothes.  No file of a game is here: the body is
-- Red's, read from the player's own FireRed.  src/HeroClothes.lua puts the two
-- together and says what the letters of `wears` are.
--
--   top    what is worn from the chin down, `legs` from the knees down and
--          `shoes` in the last lines
--   side   what changes when seen from the side
local Heroes = {}

Heroes.ethan = {
  colors = {
    ["#"] = { 8, 0, 8 }, k = { 41, 41, 49 }, K = { 66, 66, 74 }, q = { 90, 99, 115 }, y = { 247, 197, 66 },
    o = { 197, 140, 49 }, F = { 255, 206, 181 }, d = { 230, 165, 132 }, u = { 115, 66, 49 }, r = { 148, 41, 58 },
    R = { 206, 74, 74 }, W = { 239, 239, 247 }, w = { 197, 197, 214 },
  },
  head = {
    front = {
      "........KKKKKKKK........", ".......KKoyyyyoKK.......", ".......KyyyyyyyyK.......",
      "......kKyyyyyyyoKk......", "......kKoyyyyyoKKk......", "......#K#K###ooKK#......",
      ".....#d#qKq##yoK#d#.....", ".....#d#KK#ooook#d#.....", "......#K##ddkddd##......",
      "......##uF#FF#Fu##......", ".......uFF#FF#FFu.......",
    },
    back = {
      "........KKKKKKKK........", ".......KKoyyyyoKK.......", ".......KoyyyyyyoK.......",
      "......kKyyyyyyyyKk......", "......kKKyyyyyyKKk......", "......#KKKKKKKKKK#......",
      "......#kKKKKKKKKk#......", ".....#d#KKKKKKKK#d#.....", ".....#d#kkkkkkkk#d#.....",
      "......##KKKKKKKK##......", ".......###KKKK###.......",
    },
    side = {
      "........kKKKKKKk........", ".......KoyyyyyyKK.......", "......KoyyyyyyyoK.......",
      "......KyyyoKKKKoykkK....", ".....k#yyoKqqqqKokqqK...", "....kqk#oKKKKKKKK#qqq#..",
      "...kqqK#oKKKKKKKk#qqq#..", "...kqk#ooKKKKKKk#####...", "...#k.uddkkkkkKK#.......",
      "....k.uFF#FFduk##.......", ".......dF#FFdFu#........",
    },
  },
  wears = {
    top = {
      a = "#", b = "r", c = "R", d = "u", e = "u", f = "r", g = "d", h = "w", i = "W", j = "F", k = "w", l = "W",
      m = "K", n = "u", o = "k",
    },
    legs = {
      a = "#", b = "r", c = "R", d = "u", e = "u", f = "k", g = "d", h = "w", i = "W", j = "F", k = "w", l = "W",
      m = "K", n = "u", o = "k",
    },
    shoes = {
      f = "R", h = "W", i = "W", m = "W",
    },
    side = {},
  },
}

Heroes.lyra = {
  colors = {
    ["#"] = { 8, 0, 8 }, a = { 82, 41, 33 }, b = { 123, 74, 58 }, c = { 181, 123, 82 }, F = { 255, 206, 181 },
    d = { 230, 156, 140 }, n = { 82, 82, 115 }, W = { 247, 247, 255 }, w = { 206, 206, 222 }, r = { 156, 41, 58 },
    R = { 222, 74, 90 }, N = { 49, 82, 132 }, B = { 82, 123, 173 }, y = { 239, 189, 82 },
  },
  head = {
    front = {
      "........nnnnnnnn........", ".......nwWWWWWWwn.......", ".......nWWWwwWWWn.......",
      "......nwWWWWWWWrWn......", ".....nwwWWWWWWrRrRr.....", ".....nWwwRRRRRrRrRr.....",
      ".....nnwwRRRRRrRrr#.....", "......nnwWWWWWWra#......", "..cb..#bnnnnnnnnb#..bc..",
      "..bcbabcdF#FF#Fdcbabcb..", "..abccbcFF#FF#FFcbccba..", "...abbb..........bbba...",
    },
    back = {
      "........nnnnnnnn........", ".......nwWWWWWWwn.......", ".......nWWWwwWWWn.......",
      "......nwWWWWWWWWwn......", ".....nwwwWWWWWWwwwn.....", ".....nwwwWWWWWWwwwn.....",
      ".....nnwwwwwwwwwwnn.....", "......nnwwwwwwwwnn......", "..cb..#bnnnnnnnnb#..bc..",
      "..bcb.abccccccccba.bcb..", "..abcbabccbccbccbabcba..", "...accb..........bcca...",
    },
    side = {
      "........nnnnnnnn........", ".......nwWWWWWWwn.......", ".......nWWWwwWWWn.......",
      "......nwWWWWWWWWwn......", ".....nwwWWWWRrRWwwn.....", ".....nRRRRRrRrRrRRn.....",
      ".....nRRRRRrRrRrRRn.....", "......nWWWWWrWrWwn......", "......nnnnnnnnnnnn......",
      ".......bF#Fcbbbba..cb...", ".......dF#Fdbbaccbbcb...", "................accca...",
      "................aaa.....",
    },
  },
  wears = {
    top = {
      a = "#", b = "r", c = "R", d = "a", e = "a", f = "r", g = "d", h = "B", i = "N", j = "F", k = "N", l = "B",
      m = "N", n = "b", o = "N",
    },
    legs = {
      a = "#", b = "N", c = "N", d = "a", e = "a", f = "N", g = "d", h = "W", i = "W", j = "F", k = "N", l = "B",
      m = "W", n = "b", o = "N",
    },
    shoes = {
      f = "R", h = "R", i = "R", m = "W",
    },
    side = {
      k = "y", l = "y",
    },
  },
}

return Heroes
