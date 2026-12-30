-- The red GYARADOS of the LAKE OF RAGE, never still: it rises and sinks with
-- the water, its tail sways, it opens its mouth to roar, and the foam spreads
-- around it.  Made for this mod after HeartGold and SoulSilver.
local RedGyaradosArt = {}

local SIZE, TURNS = 32, 48 -- of a picture, and how many there are
local LEFT, WATERLINE = 2, 27 -- where the body begins, and the line where the water hides it
local TAIL = { column = 21, first = 5, last = 11 } -- the end of the tail, which sways
local MOUTH = 19 -- the line above the mouth
local ROAR = { 21, 40 } -- the turns with the mouth open; it is ajar in those beside them
local SHAKES = { 25, 34 } -- those in which the roar shakes it

local COLORS = {
  ["#"] = { 32, 16, 28 }, a = { 78, 36, 42 }, b = { 118, 24, 38 }, e = { 174, 30, 50 }, d = { 216, 48, 60 },
  o = { 252, 102, 78 }, l = { 252, 228, 172 }, y = { 228, 188, 124 }, g = { 180, 132, 72 }, m = { 72, 0, 24 },
  p = { 240, 96, 144 }, s = { 218, 170, 160 }, w = { 255, 255, 255 }, c = { 140, 214, 222 },
  q = { 66, 140, 181 },
}

local BODY = {
  ".........bb.................", ".........bwb.....ee.........", ".........bwsa..eawe.........",
  ".......#aaswa##wswe.........", "......#dawssbddbwsee..##..##", ".....#edawsadoodbswe..#w##s#",
  ".....#ddd#sbdoddbdb...#swdw#", "....#ddd#d#doddddb#...#dwds#", "....#dbb#d#bbdddede#..#dsde#",
  "....#bdo#e#odbee#go#...#dd#.", "..###doo#e#ood###yd#....#d#.", "..#dd#do#d#odaee#yyd#..#de#.",
  "...#beb#beb#beb#yyyg#..#de#.", "###db#eeeoeee#bd###yd#..#de#", "#d##ew#beoeb#wea#d#yd#..#ds#",
  "asedewe#beb#ewedesayd#..#ds#", "assbddbooboobddbssaye#.#dde#", "wwbdddodbdbdodddbwwgd#.#dly#",
  "assbeylllllllyebssayde#deld#", ".awwblmwmmmwmlbwwalyddedded#", ".aws#ymwmmmwmy#swayldeedlee#",
  "..##gyammmmmgag##ylldedeye#.", "..aya#ympppmy#ayallobdldee#.", "..ala#ypppppy#alalyedlyde#..",
  "..ala#lspppsl#glayeddyee#...", "..ala#lwpepwl#glayaddee#....", "..la..#yllly#gyalyade##.....",
  ".aa....#######ggaaee#.......",
}

-- The mouth and what is beside it, from MOUTH on, when it is not open.
local AJAR = {
  ".awwblmwmmmwmlbwwalyddedded#", ".aws#ymmpppmmy#swayldeedlee#", "..##g#mpppppm#g##ylldedeye#.",
  "..ay##lwpppwl##yallobdldee#.", "..al#gglllllgg#lalyedlyde#..", "..ala#ygggggy#alayeddyee#...",
  "..ala#gyyyyyg#alayaddee#....", "..la..#gyyyg#gyalyade##.....",
}
local SHUT = {
  ".awwby#ggggg#ybwwalyddedded#", ".aws#gyyyyyyyg#swayldeedlee#", "..##g#aaaaaaa#g##ylldedeye#.",
  "..ay#ggggggggg#yallobdldee#.", "..al#ggyyyyygg#lalyedlyde#..", "..ala#ygggggy#alayeddyee#...",
  "..ala#gyyyyyg#alayaddee#....", "..la..#gyyyg#gyalyade##.....",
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
