-- KOGA, BRUNO, LANCE, RED and LEAF on the map, who are FireRed's own, and an ABRA drawn for
-- this mod.  WILL and KAREN are in src/JohtoPeople.lua.  What the fields are is
-- written in src/JohtoCast.lua, which has them too.
local LeagueCast = {}

LeagueCast.koga = { lent = "OBJ_EVENT_GFX_KOGA", from = "kanto" }
LeagueCast.bruno = { lent = "OBJ_EVENT_GFX_BRUNO", from = "kanto" }
LeagueCast.lance = { lent = "OBJ_EVENT_GFX_LANCE", from = "kanto", strides = true }
LeagueCast.red = { lent = "OBJ_EVENT_GFX_RED_NORMAL", from = "kanto" }
LeagueCast.leaf = { lent = "OBJ_EVENT_GFX_GREEN_NORMAL", from = "kanto" }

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
