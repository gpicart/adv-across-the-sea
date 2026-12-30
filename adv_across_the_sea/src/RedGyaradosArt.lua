-- The red GYARADOS of the LAKE OF RAGE, never still: it rises and sinks with
-- the water, its tail sways, it opens its mouth to roar, and the foam spreads
-- around it.  Made for this mod after HeartGold and SoulSilver.
local RedGyaradosArt = {}

local SIZE, TURNS = 32, 48 -- of a picture, and how many there are
local LEFT, WATERLINE = 2, 27 -- where the body begins, and the line where the water hides it
local TAIL = { column = 21, first = 5, last = 11 } -- the end of the tail, which sways
local MOUTH = 18 -- the line above the mouth
local ROAR = { 21, 40 } -- the turns with the mouth open; it is ajar in those beside them
local SHAKES = { 25, 34 } -- those in which the roar shakes it

local COLORS = {
  ["#"] = { 0, 0, 0 }, a = { 82, 16, 16 }, b = { 140, 33, 24 }, d = { 198, 49, 33 }, o = { 247, 107, 49 },
  l = { 239, 198, 99 }, y = { 181, 132, 49 }, g = { 107, 66, 33 }, m = { 74, 8, 24 }, p = { 231, 99, 140 },
  i = { 173, 49, 90 }, w = { 255, 255, 255 }, s = { 206, 165, 181 }, c = { 140, 214, 222 }, q = { 66, 140, 181 },
}

local BODY = {
  ".........##.................", ".........#d#.....##.........", ".........#od##.#bs#.........",
  ".......##aoo#d##bs#.........", "......#d#osd#oo#bs#a..##.##.", ".....#dd#bsb#dod#boa..#o#bd#",
  ".....#dddds#oddd#bo#..#o##d#", "....#ddd####ddddd#b#..#od#d#", "....#ddoood#dddd#yb#..#od#d#",
  "....##dooood##dd#yo#...#odb#", "....#dooo#oodd#b#yd#....#db#", "....#ddd#d#dddd##yyd#..#dbb#",
  "...##ddd#d#dddb#yyyg#..#bbb#", "#####ddd#d#ddd#####yd#.#dbb#", "#bb#d##d#d#d##d#bb#yd#.#dbs#",
  "##bbdw##odo##wdbb##yd#.#dbs#", "#s#bbdoodddoodbb#s#yd#.#dbb#", "#s#bbdoo#d#oodbb#s#gd#.#dss#",
  "#sb#blllllllllb#bs#gdb#dbsb#", ".##b#lwmmmmmwl#b##ggdb#ddbb#", ".#ss#lwmmmmmwl#ss#gydbgddbb#",
  "..###lmmmmmmml###gyydbbddb#.", "....#ymmpppmmy#gyysdbbgddb#.", "....#ympppppmy#gyysbbgddbb#.",
  ".....#yppippy#yygsbddgbb#...", ".....#ywpiiwy##yygbddbb#....", "......#yyyyy##yygbdbb#......",
  ".......#####.#yygbddb#......", ".............#yygbbb#.......",
}

-- The mouth and what is beside it, from MOUTH on, when it is not open.
local AJAR = {
  "#sb#blllllllllb#bs#gdb#dbsb#", ".##b#lwmmmmmwl#b##ggdb#ddbb#", ".#ss#lmmpppmml#ss#gydbgddbb#",
  "..###yppiiippy###gyydbbddb#.", "....##ywiiiwy##gyysdbbgddb#.", "....#y#yyyyy#y#gyysbbgddbb#.",
  ".....#y#####y#yygsbddgbb#...", ".....#yyyyyyy##yygbddbb#....", "......#yyyyy##yygbdbb#......",
}
local SHUT = {
  "#sb#blllllllllb#bs#gdb#dbsb#", ".##b#lw#####wl#b##ggdb#ddbb#", ".#ss#yyyyyyyyy#ss#gydbgddbb#",
  "..####ggggggg####gyydbbddb#.", "....#yyyyyyyyy#gyysdbbgddb#.", "....#yyyyyyyyy#gyysbbgddbb#.",
  ".....#ggggggg#yygsbddgbb#...", ".....#yyyyyyy##yygbddbb#....", "......#yyyyy##yygbdbb#......",
}

-- The foam from the line of WATERLINE - 3 on, in three moments: each ring
-- leaves the body, opens and is lost in the water.
local FOAM = {
  { "................................", "....ccc................ccc......", "..ccwwwc..............cwwwcc....",
    "..cwwwwwwww.......wwwwwwwwwwc...", "..qcwwwwwwwwwwwwwwwwwwwwwwwcq...", "...qccwwwwccwwwwwwwwccwwwccq....",
    "....qqqccccccccccccccccqqqq.....", "........qqqqqqqqqqqqqqq........." },
  { "................................", "...cc....................cc.....", ".ccwwcc................ccwwcc...",
    "cwwwwwwcwww.......wwwwwcwwwwwwc.", "cwwcccwwwwwwwwwwwwwwwwwwwwcccwwc", "qccwwwcccwwwwwwwwwwwwwwcccwwwccq",
    ".qqccccwwwwwwccwwwwccwwwwwccccqq", "...qqqcccccccccccccccccccqqq....", },
  { "..c..........................c..", ".c.c......................c.cc..", "cc..ccc................ccc...cc.",
    "c..cwwwwwww.......wwwwwwwwwwc..c", "c.cwwwwwwwwwwwwwwwwwwwwwwwwwc..c", "cc.qcwwwwcwwwwwwwwwwwcwwwwwcq.cc",
    ".cc.qqccccccccccccccccccccqq.cc.", "...cc...qqqqqqqqqqqqqqqq...cc...", },
}

local function mouthAt(turn)
  if turn >= ROAR[1] and turn <= ROAR[2] then return nil end
  return (turn == ROAR[1] - 1 or turn == ROAR[2] + 1) and AJAR or SHUT
end

-- How far it is moved in a turn: across, when it roars, and down.
local function moved(turn)
  local across = turn >= SHAKES[1] and turn <= SHAKES[2] and turn % 2 or 0
  local rising = turn >= ROAR[1] - 2 and turn <= ROAR[2] + 1
  return across, rising and 0 or 1
end

local function drawBody(pixels, turn, top)
  local mouth, across, down = mouthAt(turn), moved(turn)
  local sway = math.floor(turn / 4) % 4
  sway = sway == 1 and 1 or sway == 3 and -1 or 0
  for line, row in ipairs(BODY) do
    row = mouth and mouth[line - MOUTH] or row
    local swings = line >= TAIL.first and line <= TAIL.last
    for column = 1, #row do
      local x = LEFT + column - 1 + across + (swings and column > TAIL.column and sway or 0)
      if line + down <= WATERLINE + 1 then pixels:dot(COLORS[row:sub(column, column)], x, top + line + down - 1) end
    end
  end
end

-- As src/JohtoCast.lua has one: `draw` leaves all its turns, one under the other.
RedGyaradosArt.redGyarados = { dull = true, wide = true, colors = COLORS, turns = TURNS, draw = function(pixels)
  for turn = 0, TURNS - 1 do
    local foam = FOAM[math.floor(turn / 4) % #FOAM + 1]
    drawBody(pixels, turn, turn * SIZE)
    pixels:stamp(foam, COLORS, 0, turn * SIZE + SIZE - #foam)
  end
end }

return RedGyaradosArt
