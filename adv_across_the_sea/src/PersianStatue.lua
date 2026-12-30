-- The golden PERSIAN of TEAM ROCKET's hideout, on a plinth with their letter:
-- there is a camera behind its eyes, whose light goes by now and then.
local Picture = require((...):gsub("[^.]+$", "") .. "Picture")

local PersianStatue = {}

local WIDE, HIGH = 48, 48 -- three cells, of which it stands in the middle one
local LEFT, TOP = 9, 4
local FRAMES = 16 -- two seconds

local COLORS = {
  ["#"] = { 66, 41, 41 }, k = { 41, 33, 49 }, -- its edge, and its ears and mouth
  W = { 255, 255, 230 }, Y = { 255, 239, 148 }, y = { 239, 206, 107 }, o = { 206, 156, 66 }, d = { 148, 99, 41 },
  R = { 255, 99, 82 }, r = { 181, 25, 41 }, e = { 181, 25, 41 }, -- the jewel, and the eyes
  a = { 82, 82, 107 }, b = { 222, 231, 230 }, c = { 181, 181, 165 }, f = { 123, 123, 123 }, n = { 222, 57, 66 },
}

local STATUE = {
  "......###.......###.......",
  ".....#kkk#.....#kkk#......",
  ".....#kddk#####kddk#......",
  ".....#kdoyyyyyyyodk#......",
  "......#oWWYrrrYyyo#.......",
  "......#WWYrWRrryyo#.......",
  ".....#WYYYrRRrryyyo#......",
  ".....#YYYYYrrryyyyo#......",
  "..##.#YkYYYYyyyykyo#.##...",
  "..#Yy#YekkYYyykkeoo#yo#...",
  "...##YYYeekYykeeyyoo##....",
  ".....#YYYYYYyyyyyoo#......",
  "...##yYYYYkkkyyyyood##....",
  "..#Yy#yYYYYkyyyyoo#oo#....",
  "..##..#yYkkykkyoo#..##....",
  ".......##yYYyyo##....###..",
  ".......#dooooood#...#Yyo#.",
  "......#WYYYYyyyyo#..#o#o#.",
  "......#WYYYYyyyyoo#..#.o#.",
  ".....#WYYYYYyyyyyo#...#o#.",
  ".....#WYYoYYyyoyyoo#.#oo#.",
  "....#WYYYoYYyyoyyyoo#oo#..",
  "....#YYYdYYYkyydyyyo#o#...",
  "....#YYYdYYYkyydyyyoo#....",
  "....#yYYdYYYkyydyyoo#.....",
  "....#oyydWYYkyyodyoo#.....",
  ".....###YkYkkykyo###......",
  ".....aa##########a........",
  "....abbbbbbbbbbbbca.......",
  "....abcccccccccccfa.......",
  "....aabbbbbbbbbbbaa.......",
  ".....abfffffffffca........",
  ".....abaaaaaaaaafa........",
  ".....ababnnnnbbafa........",
  ".....ababnbbnbbafa........",
  ".....ababnnnnbbafa........",
  ".....ababnbnbbbafa........",
  ".....ababnbbnbbafa........",
  ".....abaaaaaaaaafa........",
  ".....abfffffffffca........",
  "....aabbbbbbbbbbbaa.......",
  "....abcccccccccccfa.......",
  "....afffffffffffffa.......",
  ".....aaaaaaaaaaaaa........",
}

-- How the light of the eyes comes and goes, by picture; the rest of the time
-- they are dark.
local LIGHT = { [0] = { 222, 49, 58 }, { 255, 90, 74 }, { 255, 173, 132 }, { 255, 90, 74 }, { 222, 49, 58 } }

local function statue()
  return Picture.draw(WIDE, HIGH, function(c) c:stamp(STATUE, COLORS, LEFT, TOP) end)
end

local function eyes(frame)
  local colors = { e = LIGHT[frame or 0] or COLORS.e }
  return Picture.draw(WIDE, HIGH, function(c) c:stamp(STATUE, colors, LEFT, TOP) end)
end

-- `pieces`: those of src/Furniture.lua.
function PersianStatue.add(pieces)
  pieces.persian = { draw = statue, high = 3, solid = { "...", "...", ".#." } }
  pieces.persianEyes = { draw = eyes, high = 3, frames = FRAMES }
  return pieces
end

return PersianStatue
