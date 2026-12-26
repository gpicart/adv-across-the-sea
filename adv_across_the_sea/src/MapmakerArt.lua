-- The shared rival, the mapmaker, drawn a pixel at a time: nothing here is
-- from any game.  Each letter is a colour of COLORS and a dot is nothing.
-- To change how he looks, change the letters.
local MapmakerArt = {}

MapmakerArt.COLORS = {
  ["b"] = { 0xDE, 0xA5, 0x73 }, -- skin
  ["c"] = { 0xAD, 0x73, 0x47 }, -- skin in the shade
  ["e"] = { 0x73, 0x4A, 0x31 }, -- skin at the edge
  ["g"] = { 0xFF, 0xEF, 0xCE }, -- cream
  ["h"] = { 0xD6, 0xBE, 0x94 }, -- cream in the shade
  ["l"] = { 0x94, 0x73, 0x5A }, -- cream at the edge
  ["f"] = { 0x63, 0x9C, 0x84 }, -- green in the light
  ["j"] = { 0x42, 0x7B, 0x63 }, -- green
  ["k"] = { 0x29, 0x52, 0x42 }, -- green in the shade
  ["S"] = { 0xFF, 0x73, 0x73 }, -- red in the light
  ["T"] = { 0xD6, 0x31, 0x42 }, -- red
  ["U"] = { 0x7B, 0x18, 0x39 }, -- red in the shade
  ["n"] = { 0x00, 0x00, 0x00 }, -- outline
  ["1"] = { 0x63, 0x5A, 0x8C }, -- hair in the light, and the sea of his map
  ["2"] = { 0x3F, 0x33, 0x47 }, -- hair
}

-- In battle: 64 by 64, with these rows from `x`, `y`.
MapmakerArt.FRONT = { x = 10, y = 2, rows = {
  ".................2........2.................",
  "................2en..nnn..n.................",
  "................212nn222nn2n................",
  ".............2.nn222222222n2nn..............",
  ".............22112221122222222n.............",
  ".............n222211222n2222n...............",
  "..............n221222n22n2222n..............",
  ".............n222n22n22n2n2222n.............",
  "............n222nbn2bbnbcnn222n.............",
  ".............n22ebbbbbbbben222n.............",
  "..............n2e2lbbben2cn2nn..............",
  "...............neb2cb22bbcn2en..............",
  "........nnn.....egnbbbngbcnecn..............",
  ".......nTTUn....ebebbbnbbccecn......UUUU....",
  ".......nTUUUn...ebbcbbbbbcecn.....UUSSSSTU..",
  "........nbceen...ebbbbcbccnn.....USSSSSUUUU.",
  ".........nbceen.UnebcebbceUTn..UUSSSSnnUUnTU",
  "..........nbceeUSTnebbbceUTTTnUTTTSTn..nnUn.",
  "...........nbcUTSSTTeeeUTUTSTnTTTTn......n..",
  "............nlUUTSSTTTTTTSSUUUTTTn..e.......",
  ".............ngbUTSSSSSTTUUUUnnnn..eSe.ee...",
  ".............lggbUUTTTTTTTUThbn.....ebebe...",
  "...llfll....lggggeeUUUUUUUlhggl......ecebe..",
  ".lhggffh1lllgggghgee2jjjjklghhgl....ebbeebe.",
  "lggggggg1gf1lllglggee2jfjkeglgggl..nebeebee.",
  "llllgggggfffhggllhggeekjjjeglhggglnbecceebn.",
  "....lllgggff1ggglhgggee2fjehhlhghnggheccncgl",
  ".....ehllhggggllhlggglecejklhnhhlhgggeen..en",
  "....ebeehhlgglhhhlggljjeceklhnnhhhgghhn.....",
  "....ebccehhlglhhhlggljfjeee2hn.nhhhenn......",
  ".....ebbcehhlhhhhhlgljffjeeeebn.nnn.........",
  ".....ecccehhhhhhhhlgljffjjkeee2.............",
  "......ncnhhhhhhhhhlhejjffjjkbee2............",
  ".......nhhhhhhhhhhlhejjjjjkklhhe2...........",
  ".......lhhhhhhhhhhlheeeTTUeeehghen..........",
  "......lhhhhhhhhhhhlleecUUTceenggghhnn.......",
  ".......eebhhhhhhhhlljjjjkjjkkn2bgghhhnn.....",
  "..........eehhhlllljjjjjkjjjknlnlggggghee...",
  "............nnnhggljjjjjkjkjjknlleggggghhe..",
  ".............egggljffjjjkkjjjknlllegggggghe.",
  ".............egglnjffjjknjjjjjnllllelggggge.",
  "............egglenfffjjnlkjjjjknllllllgggge.",
  "............egbelkffjjknlnjjjjknllllenlggge.",
  "............egelnfffjjkllnjjjjjnllen..egge..",
  "............elllnffjjknlllkjjjjknn.....ege..",
  ".............nllnffjjknlllnjjjjkn......ee...",
  "..............nnkfjjjnlllenjjjjkn......e....",
  "...............njfjjkneee..njjjkkn..........",
  "...............nfjjjkn.....njjjkkn..........",
  "...............nfjjkn......njjjjkn..........",
  "..............nfjjjkn......nfjjjkkn.........",
  "..............njjjkkn.......2jjjjkn.........",
  "..............nkkkkn........nkkkkkn.........",
  "..............nUUUUn........nUUUUUn.........",
  ".............nTSTTUn.........2STTUn.........",
  ".............nTSTTUn.........nSSTTn.........",
  ".............nTTTUn..........nTTTUUn........",
  "............nTSTTUn..........nTSTTTUn.......",
  "...........nTSTTUUn..........nTTSSTTTn......",
  "..........nTTTTUUln..........nlUTTTTUUn.....",
  "..........nlllllnn............nnnllllln.....",
  "...........nnnnn.................nnnnn......",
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
