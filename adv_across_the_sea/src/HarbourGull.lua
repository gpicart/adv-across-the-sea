-- A gull on a post in the water of Olivine City's harbour, that looks around.
local folder = (...):gsub("[^.]+$", "")
local HarbourBoats = require(folder .. "HarbourBoats")
local Picture = require(folder .. "Picture")

local HarbourGull = {}

local COLORS = { ["#"] = { 66, 74, 107 }, W = { 255, 255, 255 }, w = { 222, 226, 242 }, g = { 156, 170, 206 },
  G = { 115, 128, 173 }, y = { 247, 189, 66 }, o = { 206, 132, 49 }, b = { 74, 132, 206 },
  T = { 231, 189, 132 }, t = { 176, 126, 88 }, d = { 124, 86, 80 }, f = { 206, 239, 255 }, s = { 49, 99, 181 } }

-- Its head by where it looks, and the rest.
local LEFT = { "...####.........", "..#WWWW#........", ".#W#WWWW#.......", "yyyWWWWW#.......", ".o##WWWW#......." }
local RIGHT = { "...####.........", "..#WWWW#........", ".#WWWW#W#.......", ".#WWWWWyyy......", ".#WWWW##o......." }
local BODY = {
  "...#WWWWW####...", "..#WWWWggggGG##.", "..#WWWggggggGG##", "..#wWWWggggGG##.", "...#wwWWWWw##...",
  "....##wwww#.....",
  "......y##y......", ".....yy.yy......",
}
local POST = {
  "....########....", "...#TTTTTttd#...", "...##TTTttd##...", "...#T#####dd#...", "...#TTtttddd#...",
  "...#TTttddtd#...",
  "...#TTtttddd#...", "...#TttttddD#...", ".ff#TTtttddd#ff.", "..sf########fss.", "....ssffffss....",
}
local LOOKS = { [0] = LEFT, LEFT, LEFT, LEFT, LEFT, RIGHT, RIGHT, RIGHT }

function HarbourGull.draw(_, frame)
  return Picture.draw(16, 32, function(c)
    c:stamp(POST, COLORS, 0, 21)
    c:stamp(BODY, COLORS, 0, 14)
    c:stamp(LOOKS[(frame or 0) % HarbourBoats.FRAMES], COLORS, 0, 9)
  end)
end

return HarbourGull
