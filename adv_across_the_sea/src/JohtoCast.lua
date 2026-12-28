-- POKéMON and things of Johto on the map, drawn a pixel at a time and as bright
-- as FireRed's: nothing here is taken from any game.  Each letter is a colour
-- of COLORS and a dot is nothing.
--
--   views  three pictures: from the front, from behind and from the left.  The
--          steps are made of them (src/Strides.lua); from behind it can be
--          `false`, for who is seen from the front instead
--   still  or only one picture, for what is always seen the same way
--   dull   it lies in the ice or the water, which doesn't mirror it
--   wide   the sheet is two cells wide, with the drawing in the middle
--   dressed  walks as the player does when it is them (src/CharacterWalk.lua)
--   lent   who is seen as in a game of the player's own, Kanto's when `from` says
--          so and Emerald if not; `strides`, they walk here and only stand there
--   colors the letters of this drawing alone, instead of COLORS
--
-- The people are in src/JohtoPeople.lua, KOGA, BRUNO and LANCE in
-- src/LeagueCast.lua, and Ethan and Lyra in src/JohtoHeroes.lua.
local folder = (...):gsub("[^.]+$", "")

local JohtoCast = {}

JohtoCast.COLORS = {
  ["#"] = { 0, 0, 0 }, a = { 74, 41, 25 }, H = { 140, 90, 49 }, h = { 197, 148, 82 }, F = { 255, 214, 181 },
  d = { 222, 148, 115 }, u = { 123, 66, 66 }, W = { 255, 255, 255 }, w = { 197, 197, 214 },
  g = { 140, 140, 148 }, G = { 66, 189, 181 }, t = { 41, 132, 132 }, B = { 132, 148, 66 },
  ["1"] = { 107, 16, 33 }, ["2"] = { 181, 33, 49 }, ["3"] = { 230, 74, 58 }, ["4"] = { 255, 140, 107 },
  N = { 66, 66, 140 }, n = { 90, 99, 173 }, e = { 33, 41, 66 }, P = { 99, 58, 132 }, p = { 49, 33, 99 },
  k = { 58, 66, 74 }, Y = { 255, 189, 41 }, y = { 206, 132, 33 }, C = { 255, 214, 107 }, r = { 148, 41, 41 },
  O = { 255, 115, 74 }, V = { 206, 148, 214 }, v = { 148, 90, 165 }, M = { 66, 148, 74 }, L = { 115, 197, 82 },
  l = { 181, 239, 123 }, x = { 107, 66, 41 }, T = { 74, 173, 198 }, i = { 255, 140, 189 }, I = { 231, 82, 140 },
  q = { 49, 123, 156 }, Q = { 24, 57, 90 }, c = { 140, 214, 222 }, S = { 206, 173, 99 }, U = { 132, 123, 66 },
  s = { 66, 66, 33 },
}

JohtoCast.rattata = {
  still = {
    "................", "..........##....", "..##.....#Vv##..", ".#v.#...#VFdVV#.",
    ".#V....##vVVVVV#", ".#V#.##VVVVV#WV#", "..#v#VVVVVVV#rVv", "...#vVVVVVVVVVV#",
    "...#vvVVVVvVFFW#", "...#vVVVVVvvFFW.", "...#vVVvvFFFFF#.", "..#CC#vv##CC##..",
    "..####..####....",
  },
}

-- Of the charcoal makers of Azalea, with its leek.
JohtoCast.farfetchd = {
  views = {
    {
      "......#..#......", "....#x##x##.....", "....#HxxH#......", "...#HhHHhH#.....", "..#H##hh##H#....",
      "..#hF#hh#Fh#....", "..#F#WYYW#F#..l.", "..#hFFYYFFh#.lL.", "...#hFyyFh#..LM.", "..##HhFFhH##Ll..",
      ".#HH#FFFF#HHW#..", ".#Hx#FFFF#xHh#..", "..##FFFFFF####..", "....##FF##......", ".....y..y.......",
      "....yy..yy......",
    },
    {
      "......#..#......", "....#x##x##.....", "....#HxxH#......", "...#HHHHHH#.....", "..#HHHHHHHH#....",
      "..#hHHHHHHh#....", ".l#hHHHHHHh#....", ".Ll#HHHHHH#.....", ".ML.#HHHH#......", "..lL#HHHH###....",
      "..#WHHxxHHHH#...", "..#hHHHHHHxH#...", "..##xHxxHx##....", "....##xx##......", ".....y..y.......",
      "....yy..yy......",
    },
    {
      "......##.#......", ".....#x##x#.....", "....##HHHx......", "...#hhHHHH#.....", "..#h#hHHHH#.....",
      "YYy#FFhHHH#.....", ".yy#FFhHH#......", "..##hFHHH###....", ".L.#hHHHHHHHH##..", ".MLxHHhhHHHHxx#.",
      "..M#WhhHHHxxx#..", "..LM#FFhhHH##...", "...M##FFFF##....", "......y..y......", ".....yy.yy......",
    },
  },
}

-- The tree of Route 36 that is not one.
JohtoCast.sudowoodo = { lent = "OBJ_EVENT_GFX_SUDOWOODO" }

JohtoCast.miltank = {
  still = {
    "..#..........#..", ".#Y#.######.#y#.", ".#Y##kkkkkk##y#.", "..##kkkkkkkk##..",
    "#ii#kiFkkFik#ii#", ".##iiiiiiiiI##..", "...#i#iiii#I#...", "...#iFFFFFFI#...",
    "..#iFduFFudFI#..", "..##iFFuuFFI##..", ".#kkIIIIIIIIkk#.", ".#kiFFFFFFFFik#.",
    "#iiFFiFFFFiFFIi#", "#kkFFFFFFFFFFkk#", "#kkFFiFFFFiFFkk#", ".##IFFFFFFFFI##.",
    "..#iiIFFFFIII#..", "..#iiI####iII#..", "..#kkk#..#kkk#..", "..####....####..",
  },
}

JohtoCast.hatchLeft = {
  still = {
    "################", "#WWWWWWWWWWWWWW#", "#wwwwwwwwwwwwww#", "#wwwwwwwwwwwwww#",
    "#wwwwwwwwwwwwww#", "#wwkkkkkkkkkkww#", "#wwggggggggggww#", "#wwggggggggggww#",
    "#wwggggggggggww#", "#wwggggggggggww#", "#wwggggggggggww#", "#wwggggggggggww#",
    "#wwggggggggggww#", "#wwggggggggggww#", "#wwWWWWWWWWWWww#", "#wwwwwwwwwwwwww#",
    "#Y###YYY###YYY##", "####YYY###YYY###", "#wwwwwwwwwww####", "#wwWWWWWWWWW#333",
    "#wwggggggggg#3WW", "#wwwwwwwwwww#3WW", "#wwwwwwwwwww#322", "#wwWWWWWWWWW#322",
    "#wwggggggggg#322", "#wwwwwwwwwww####", "#wwwwwwwwwwwwww#", "#wwwwwwwwwwwwww#",
    "#gggggggggggggg#", "#gggggggggggggg#", "#gggggggggggggg#", "################",
  },
}

JohtoCast.hatchRight = {
  still = {
    "################", "#WWWWWWWWWWWWWW#", "#wwwwwwwwwwwwww#", "#wwwwwwwwwwwwww#",
    "#wwwwwwwwwwwwww#", "#wwkkkkkkkkkkww#", "#wwggggggggggww#", "#wwggggggggggww#",
    "#wwggggggggggww#", "#wwggggggggggww#", "#wwggggggggggww#", "#wwggggggggggww#",
    "#wwggggggggggww#", "#wwggggggggggww#", "#wwWWWWWWWWWWww#", "#wwwwwwwwwwwwww#",
    "#YYY###YYY###YY#", "YYY###YYY###YYY#", "####wwwwwwwwwww#", "333#WWWWWWWWWww#",
    "222#gggggggggww#", "222#wwwwwwwwwww#", "222#wwwwwwwwwww#", "222#WWWWWWWWWww#",
    "222#gggggggggww#", "####wwwwwwwwwww#", "#wwwwwwwwwwwwww#", "#wwwwwwwwwwwwww#",
    "#gggggggggggggg#", "#gggggggggggggg#", "#gggggggggggggg#", "################",
  },
}

JohtoCast.cabinetLeft = {
  still = {
    "################", "#hhhhhhhhhhhhhhh", "#hhhhhhhhhhhhhhh", "#HHHHHHHHHHHHHHH",
    "#hhhhhhhhhhhhhhh", "#hxxxxxxxxxxxxxx", "#haaaaaaaaaaaaaa", "#haaaaaWYYYaaaaa",
    "#haW33aWYYYaaaaa", "#haW33aWYYYaWTTa", "#haW33aWYYYaWTTa", "#haW33aWYYYaWTTa",
    "#ha333aYYYYaTTTa", "#hhhhhhhhhhhhhhh", "#hxxxxxxxxxxxxxx", "#haaaaaaaaaaaaaa",
    "#haaaaaWccccaaaa", "#haaaaaWccccaW33", "#haWOOaWccccaW33", "#haWOOaWccccaW33",
    "#haWOOaWccccaW33", "#haOOOaccccca333", "#hhhhhhhhhhhhhhh", "#hhhhhhhhhhhhhhx",
    "#hhhhhhhhhhhhhha", "#hhhhhhhhhhhhhha", "#hhhhhhhhhhhYYha", "#hhhhhhhhhhhYYha",
    "#hhhhhhhhhhhhhha", "#hHHHHHHHHHHHHHa", "#haaaaaaaaaaaaaa", "################",
  },
}

JohtoCast.cabinetRight = {
  still = {
    "################", "hhhhhhhhhhhhhHH#", "hhhhhhhhhhhhhHH#", "HHHHHHHHHHHHHHH#",
    "hhhhhhhhhhhhhHH#", "xxxxxxxxxxxxxHH#", "aaaaaaaaaaaaaHH#", "WVVVVaaaaaW4aHH#",
    "WVVVVaWLLaW4aHH#", "WVVVVaWLLaW4aHH#", "WVVVVaWLLaW4aHH#", "WVVVVaWLLaW4aHH#",
    "VVVVVaLLLa44aHH#", "hhhhhhhhhhhhhHH#", "xxxxxxxxxxxxxHH#", "aaaaaaaaaaaaaHH#",
    "aWYYYaaaaaWVaHH#", "aWYYYaaaaaWVaHH#", "aWYYYaWTTaWVaHH#", "aWYYYaWTTaWVaHH#",
    "aWYYYaWTTaWVaHH#", "aYYYYaTTTaVVaHH#", "hhhhhhhhhhhhhHH#", "hhhhhhhhhhhhhHH#",
    "hhhhhhhhhhhhhHH#", "hhhhhhhhhhhhhHH#", "hYYhhhhhhhhhhHH#", "hYYhhhhhhhhhhHH#",
    "hhhhhhhhhhhhhHH#", "HHHHHHHHHHHHHHH#", "aaaaaaaaaaaaaHH#", "################",
  },
}

JohtoCast.electrode = {
  still = {
    ".....######.....", "...##WWWWWW##...", "..#WWWWWWWWWw#..", ".#WWWWWWWWWWWw#.",
    ".#WWWWWWWWWWww#.", "#W##WWWWWW##Wwg#", "#WWW##WW##WWwwg#", "#WW#W#WW#W#Wwwg#",
    "#34WWWWWWWWww32#", "#33444444433332#", "#3#WWWWWWWW#322#", ".#33#W#W#W#322#.",
    ".#333####33322#.", "..#2333333221#..", "...##222221##...", ".....######.....",
  },
}

-- A boulder that fell on the ice, and stays there.
JohtoCast.iceStone = {
  dull = true,
  still = {
    "................", ".....ssssss.....", "...ssUSSSUUss...", "..sUSSSSSUSUss..",
    "..sUSSSSSSUUUs..", ".sUUSSSSSUSUUss.", ".sUSSSUSUUUUsUs.", ".sUUUSUUSUUsUss.",
    ".#UUUUUUUUUUsUs#", "#sUUUsUUUsUUUss#", "c#sUUUsUsUUUss#c", "Wc#ssUUUUUssss#W",
    "TWcc##ssssss##WT", ".TTWWcc####ccWT.", "...TTTWWWWWTTT..", "......TTTT......",
  },
}

JohtoCast.murkrow = {
  still = {
    "......##........", "....##kN##......", "...#NkNkN#......", "..#nNkkkN##.....",
    ".##kNNNNNk##....", "#kkkkkkkkkkk#...", ".####NNNNN###...", "...#N#NNNNN#....",
    "..###WNNNNN#....", ".#YYY#NNNNkk#...", "#YyyyNNNNkkkk#..", ".####kNNkkeekk#.",
    "...#kkkkkeeekk#.", "....#kkkkkeek##.", ".....##kkkk#....", "......#y#y#.....",
  },
}

JohtoCast.whirlpool = {
  dull = true,
  still = {
    "................", "....WWWWWWWW....", "..WWccccccccWW..", ".WccTTTTTTTTccW.",
    ".WcTWWWWWWWTTcW.", "WcTWccccccTWTTcW", "WcTWcTqqqTcTWTcW", "WcTWcqWWqqTcWTcW",
    "WcTWcqWqQqTcWTcW", "WcTTWcTqqTTcWTcW", "WccTWWcccccWWTcW", ".WcTTTWWWWWTTcW.",
    ".WWccTTTTTTTccW.", "..WWWccccccWWW..", "....WWWWWWWW....", "................",
  },
}

for _, file in ipairs({ "JohtoPeople", "LeagueCast" }) do
  for name, one in pairs(require(folder .. file)) do JohtoCast[name] = one end
end
for name in pairs(require(folder .. "JohtoHeroes")) do JohtoCast[name] = { wide = true, dressed = true } end

return JohtoCast
