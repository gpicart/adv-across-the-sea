-- The shared rival, the mapmaker, drawn a pixel at a time: nothing here is
-- from any game.  Each letter is a colour of COLORS and a dot is nothing.
-- To change how he looks, change the letters.
local MapmakerArt = {}

MapmakerArt.COLORS = {
  ["b"] = { 0xDE, 0xA5, 0x73 }, -- skin
  ["c"] = { 0xAD, 0x73, 0x47 }, -- skin in the shade
  ["e"] = { 0x7B, 0x4A, 0x31 }, -- skin at the edge
  ["g"] = { 0xF7, 0xEB, 0xCE }, -- cream
  ["h"] = { 0xD6, 0xB5, 0x8C }, -- cream in the shade
  ["l"] = { 0x8C, 0x6B, 0x5A }, -- cream at the edge
  ["f"] = { 0x73, 0xA5, 0x8C }, -- green in the light
  ["j"] = { 0x42, 0x7A, 0x60 }, -- green
  ["k"] = { 0x29, 0x4F, 0x44 }, -- green in the shade
  ["S"] = { 0xFF, 0x7B, 0x73 }, -- red in the light
  ["T"] = { 0xD6, 0x39, 0x47 }, -- red
  ["U"] = { 0x84, 0x21, 0x3A }, -- red in the shade
  ["n"] = { 0x00, 0x00, 0x00 }, -- outline
  ["1"] = { 0x6B, 0x5A, 0x6B }, -- hair in the light
  ["2"] = { 0x3F, 0x33, 0x47 }, -- hair
}

-- In battle: 64 by 64, with these rows from `x`, `y`.
MapmakerArt.FRONT = { x = 16, y = 3, rows = {
  "..........nnn.nnn.................",
  "........nn122n122nn...............",
  ".......n11222n12222n..............",
  "......n1122n21122122n.............",
  ".....n2122211222n2222n............",
  "......n2211222222n22222n..........",
  "......n222n22n2222n2222n..........",
  ".......n2nbn2bb2nb2n222n..........",
  ".......n2ebbbbbbbb2n222n..........",
  "........ne2bbbbbb22n2nn...........",
  ".........eb22bb22bcn2een..........",
  ".nnn.....egnbbbngbcnecen..........",
  "nTTUn....ebnbbbnbbccecen..........",
  "nTUUUn...ebbcbbbbbcceen...........",
  ".nbceen...ebbbeebbccen............",
  "..nbceenTnnebbbbcceenTn...........",
  "...nbcnTSSTnebbbceennTTUn.........",
  "....nnTSSSTTUeeeUUTTSTTUnnnn......",
  "....nUTTSSSSTTTTSSSTTUUTTSSTnn....",
  ".....nUUTTTSSSSTTTUUUnUTTTSSTTn...",
  "......nlUUUUTTTUUUUhgnnUUUTUUTTn..",
  ".....nlggneUUUUUjkngghnnnnUnnUTUn.",
  ".....lggglgeekjjjkngggghn...n.nUUn",
  "....nlggglggeekjfjknggghhn.....nn.",
  "....lgggllgggeekjjknhggghhn.......",
  "....lgghlhggggeekfklhhggghhn......",
  "...nlgghlhgggheeejklhhnhgghhn.....",
  "...lgghnlhggghleekklhhnnhgghhn....",
  "...lgghnlhgghlfjeeklhhn.nhgghn....",
  "..nlgghnlhgghljfjeelhhn..nhgghn...",
  "..lgghn.lhgghljfjkeehhn..nhgghn...",
  "..lgghn.lhgghljjfjkeehn.nhgghn....",
  "..lghhn.lhgghljjjjkleen.nhghhn....",
  "..lllln.lhgglleeTTeelhnnhghhn.....",
  "..ncben.lhgglkecUUcelhcchhhn......",
  "..nbcen.lgghlnjjnjjkhcbbchn.......",
  "..nbcen.lgghlnfjnjjknhcbeen.......",
  "...nen.nlgghlfjjnjjjknneennn......",
  "....n..nlgghlfjjknjjkknhhhn.......",
  ".......lggghnfjjknjjjkknhhn.......",
  ".......lggghnfjjknjjjjknhhhn......",
  ".......lgghnfjjkn.njjjkknhhn......",
  "......nlgghnfjjkn.nfjjjknhhhn.....",
  "......nlghnfjjkkn.nfjjjkknhhn.....",
  "......nlllnfjjkn...njjjjknllln....",
  ".......nnnnfjjkn...nfjjjkknnn.....",
  ".........nfjjkkn...nfjjjjkn.......",
  ".........nfjjkn.....njjjjkn.......",
  ".........njjjkn.....nfjjjkkn......",
  "........nfjjkkn.....nfjjjjkn......",
  "........njjjkn.......njjjjkn......",
  "........nkkkkn.......nkjjkkn......",
  "........nUUUUn.......nUUUUUn......",
  ".......nTSTTUn.......nTSTTUUn.....",
  ".......nTSTUUn.......nTSTTTUn.....",
  ".......nTTTUUn.......nTTTTUUn.....",
  "......nTSTTUUn.......nTSTTTUUn....",
  ".....nTSTTUUUn.......nTTSTTTUn....",
  "....nTTTUUUnn........nnTTTTUUUn...",
  "....nlllnnn...........nllllllnn...",
  ".....nnn...............nnnnnn.....",
} }

-- On the map: 16 by 32 each.  A head and a scarf for each way he looks, and
-- under them the arms and legs of each step; while he steps, all of it is a
-- pixel lower.
local FACE = {
  ".....nnnnnn.....",
  "...nn112122nn...",
  "..n1122221122n..",
  ".n112221222212n.",
  ".n122n222n1222n.",
  ".n222221122n22n.",
  ".n2n2n22n22n2nn.",
  ".en2bnbbnbbn2ne.",
  ".ecnbbnbbnbbnce.",
  "..ecbbnbbnbbce..",
  "...eccbbbbcce...",
  "..nUTSSccSTTUn..",
  "..nTSSSSSTTTUn..",
}
local BACK = {
  ".....nnnnnn.....",
  "...nn112122nn...",
  "..n1122221122n..",
  ".n112221222212n.",
  ".n122n222n1222n.",
  ".n222221122n22n.",
  ".n212n22222122n.",
  ".en222n21222nne.",
  ".en2n222n222nne.",
  "..n22n222n22nn..",
  "...nn2nn2nnnn...",
  "..nUTSSSSTTTUn..",
  "..nTSSTTTTTUUn..",
}
local SIDE = {
  ".....nnnnnn.....",
  "...nn112122nn...",
  "..n1122221122n..",
  "..n122212222122n",
  "..n22n1222n2222n",
  "..n222221222n22n",
  "..n2n2n2222222n.",
  "..nbbnbn2222nnn.",
  "..ebbnbbncen2n..",
  "..ecbnbbceen2n..",
  "...eccccceenn...",
  "...nUScTTTTUnnn.",
  "...nTSSSTTTUTTUn",
  "....nUTTTUUnUUn.",
}

local STILL, STEP = 11, 12 -- where the head starts

-- In the order the games keep them: standing (down, up, left), then two steps
-- for each.
MapmakerArt.WALK = {
  { y = STILL, head = FACE, body = {
    ".nlUTTTTTTUUUln.",
    ".lggeUUUUUkghhl.",
    ".nccgeeghjkhccn.",
    "...lgjjjjkhhl...",
    "...nlljnnkhln...",
    "...nTTUnnTTUn...",
    "....nnn..nnn....",
  } },
  { y = STILL, head = BACK, body = {
    ".nlUTTTTUTnTTUn.",
    ".lgghTUhhnccenn.",
    ".nccgTUhnccencn.",
    "...lgUgnccehl...",
    "...nllggnnnln...",
    "...nTTUnnTTUn...",
    "....nnn..nnn....",
  } },
  { y = STILL, head = SIDE, body = {
    "....nhgggheUn...",
    "....nghccheen...",
    "....lghhhhen....",
    "....nllhhln.....",
    "....nTTTUUn.....",
    ".....nnnnn......",
  } },
  { y = STEP, head = FACE, body = {
    ".lgUTTTTTTUUUln.",
    ".nccgeeghjkhghl.",
    "..nngggceehhccn.",
    "...lgjjnjkhlnn..",
    "...nllnnnlln....",
    "...nTTUn........",
    "....nnn.........",
  } },
  { y = STEP, head = FACE, body = {
    ".nlUTTTTTTUUUgl.",
    ".lggeeghjkhhccn.",
    ".nccgggceehhnn..",
    "..nnlgjjnjkhl...",
    "....nllnnnlln...",
    "........nTTUn...",
    ".........nnn....",
  } },
  { y = STEP, head = BACK, body = {
    ".lgUTTTTUTnTTUn.",
    ".nccgTUhhnccenl.",
    "..nngTUhnccencn.",
    "...lgUgnccehnn..",
    "...nllnnnnln....",
    "...nTTUn........",
    "....nnn.........",
  } },
  { y = STEP, head = BACK, body = {
    ".nlUTTTTUTnTTUn.",
    ".lgghTUhhnccecn.",
    ".nccgTUhncceenn.",
    "..nnlUgnccehl...",
    "....nllnnnnln...",
    "........nTTUn...",
    ".........nnn....",
  } },
  { y = STEP, head = SIDE, body = {
    "...nhggghheUn...",
    "...nccghhheen...",
    "....nlghhhln....",
    "...nTTnnnlUUn...",
    "...nTTUn.nUUUn..",
    "....nnn...nnn...",
  } },
  { y = STEP, head = SIDE, body = {
    "....nhhgggeUn...",
    "....nghhgccen...",
    "....nlghhhln....",
    "....nUUnTTTn....",
    "...nUUUnnTTUn...",
    "....nnn..nnn....",
  } },
}

return MapmakerArt
