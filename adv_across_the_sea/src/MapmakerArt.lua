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
  ["1"] = { 0x66, 0x5B, 0x82 }, -- hair in the light, and the sea of his map
  ["2"] = { 0x3F, 0x33, 0x47 }, -- hair
}

-- In battle: 64 by 64, with these rows from `x`, `y`.
MapmakerArt.FRONT = { x = 10, y = 2, rows = {
  ".................2........2.................",
  "................21n..nnn..n.................",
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

-- On the map: from the front, from behind and from the left, standing.  His
-- steps are made of them (src/Strides.lua).
MapmakerArt.VIEWS = {
  {
    "....2...........",
    "...222nnnn.n....",
    ".2nn222222n2n...",
    ".n22122222212n..",
    "..n2211222122n..",
    ".n2222222n2222n.",
    "22222n22ncn222n.",
    ".nn2ncn2bbcn2nn.",
    ".ebncbbbbbbcnce.",
    ".ecncbnbbnbcnce.",
    "nnUccbnbbnbcee..",
    "nTTUecbbbbceU...",
    ".neUTUccccUTU...",
    "..egUTSSSSTUgl..",
    ".lgghUUUUUUhggl.",
    ".ehhlgleelglhhe.",
    ".ebcegbfeeeecbe.",
    "..eehhjjjjhhee..",
    "...nhjjnnjjhn...",
    "...nUTUnnUTUn...",
    "....nnn..nnn....",
  },
  {
    "...........2....",
    "....n.nnnn222...",
    "...n2n222222nn2.",
    "..n22222222222n.",
    "..n2122222212n..",
    ".n222122211222n.",
    ".n22222222222222",
    ".nn2222222222nn.",
    ".ecn222222222ce.",
    ".ecn22222222nce.",
    "..en2222222nee..",
    "...U2n2222nT2...",
    "...USSTTTUcUU...",
    "..lghTTTUbe2gl..",
    ".lggbggUbe2hggl.",
    ".ehhbg2cc2gchhe.",
    ".ebcg2bc2gggcbe.",
    "..elgg22ggggce..",
    "...nlhhggghln...",
    "...nUTUnnUTUn...",
    "....nnn..nnn....",
  },
  {
    ".....2..........",
    "....22nnnn.n....",
    "..22222222n2n...",
    ".222122222212n..",
    "..n2211122222n..",
    "..n22222222222n.",
    ".22222cn222222n.",
    "..n22bccn22222n.",
    "...ebnbc2nn22n..",
    "...ebnbbnbcn2n..",
    "...ebbbbcbcnn...",
    "....eccccenUU...",
    ".....UcUTTTUTUU.",
    "....USSSTTUUUTTU",
    ".....UTTggecbUU.",
    ".....nhehheecn..",
    ".....nhecce2e2..",
    ".....njgeegbnn..",
    "......nlhhhl....",
    ".....nSTTUn.....",
    "......nnnn......",
  },
}

return MapmakerArt
