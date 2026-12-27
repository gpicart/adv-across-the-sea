-- The drawings of the PHONE's tabs, a letter a pixel, as src/PadIcons.lua has
-- the POKéPAD's.  Drawn for this mod.
local folder = (...):gsub("[^.]+$", "")
local TodayIcons = require(folder .. "TodayIcons")

local PhoneIcons = { battle = TodayIcons.ball }

PhoneIcons.people = {
  colors = { A = "f8d0a0", B = "5c78c8", C = "8ca4ec", D = "6c4428", E = "94643c", K = "24223a" },
  rows = {
    "................", "................", ".....KKKKK......", "....KEEDDDK.....",
    "...KEDDDDDDK....", "...KDAAAAADK....", "...KDAKAKADK....", "....KAAAAAK.....",
    ".....KAAAK......", "....KCKKKBK.....", "...KCCBBBBBK....", "..KCCBBBBBBBK...",
    "..KCBBBBBBBBK...", "..KKKKKKKKKKK...", "................", "................",
  },
}

PhoneIcons.roads = {
  colors = { A = "ecc078", B = "c88c44", C = "8c5428", D = "f8e0a8", K = "24223a" },
  rows = {
    "................", "......KKK.......", "..KKKKKCKKKKK...", "..KDDDDDDDDDBK..",
    "..KAACCACCCAABK.", "..KAAAAAAAAAABK.", "..KBBBBBBBBBBK..", "..KKKKKCKKKKK...",
    "......KCK.......", "......KCK.......", "......KCK.......", "......KCK.......",
    ".....KKCKK......", ".....KBBCK......", ".....KKKKK......", "................",
  },
}

return PhoneIcons
