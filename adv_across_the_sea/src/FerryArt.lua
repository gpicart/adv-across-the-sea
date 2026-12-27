-- The fast ferry seen from its bow, for a harbour as narrow as Pallet Town's:
-- the games only have it from the side.  Drawn a pixel at a time: each letter
-- is a colour of COLORS and a dot is nothing.
local FerryArt = {}

FerryArt.COLORS = {
  a = { 0x63, 0x63, 0x7B }, -- edge of the stern
  b = { 0xFF, 0xFF, 0xFF }, -- white
  c = { 0x3A, 0x3A, 0x6B }, -- windows and outline
  d = { 0x9C, 0xA5, 0xBD }, -- grey in the shade
  e = { 0xDE, 0xE6, 0xEF }, -- white in the shade
  f = { 0xBD, 0xCE, 0xE6 }, -- pale blue
  g = { 0x8C, 0x8C, 0x9C }, -- roof
  h = { 0xF7, 0xD6, 0x19 }, -- yellow
  i = { 0x21, 0x4A, 0x9C }, -- water in the shade
  j = { 0xAD, 0x42, 0x6B }, -- red
}

FerryArt.ROWS = {
  "......aaaa............aaaa......",
  ".....abbbba..........abbbba.....",
  "....abeeeebaccccccccabeeeeba....",
  "...cabeeeebaffffffffabeeeebac...",
  "..cfabeeeebaddddddddabeeeebafc..",
  "..cfeabbbbaeddddddddeabbbbaefc..",
  ".cfbbeaaaaeeeeeeeeeeeeaaaaebbfc.",
  ".cfbbbbgffffffffffffffffgbbbbfc.",
  ".cfbbbgfbbbbbbbbbbbbbbbbfgbbbfc.",
  ".cfbbgfbbbbbbbbbbbbbbbbbbfgbbfc.",
  ".cfbbgbbbbffffffffffffbbbbgbbfc.",
  ".cfbbgbbbfgdgdgddgdgdgfbbbgbbfc.",
  ".cfbbgbbbfgdgdgddgdgdgfbbbgbbfc.",
  ".cfbbgbbbfgdgdgddgdgdgfbbbgbbfc.",
  ".cfbbgbbbfgdgdgddgdgdgfbbbgbbfc.",
  ".cfbbgbbbfgdgdgddgdgdgfbbbgbbfc.",
  ".cfbbgbbbfgdgdgddgdgdgfbbbgbbfc.",
  ".cfbbgbbbfgdgdgddgdgdgfbbbgbbfc.",
  ".cfbbgbbbfgdgdgddgdgdgfbbbgbbfc.",
  ".cfbbgbbbfgdgdgddgdgdgfbbbgbbfc.",
  ".cfbbgbbbfgdgdgddgdgdgfbbbgbbfc.",
  ".cfbbgbbbfgdgdgddgdgdgfbbbgbbfc.",
  ".cfbbgbbbfgdgdgddgdgdgfbbbgbbfc.",
  ".cfbbgbbbfgdgdgddgdgdgfbbbgbbfc.",
  ".cfbbgbbbfgdgdgddgdgdgfbbbgbbfc.",
  ".cfbbgbbbbffffffffffffbbbbgbbfc.",
  ".cfbbgbbbbbbbbbbbbbbbbbbbbgbbfc.",
  ".cfbbgebbbbbbbbbbbbbbbbbbegbbfc.",
  ".cfbbgfebbbbbbbbbbbbbbbbefgbbfc.",
  ".cfbbbgffeeeeeeeeeeeeeeffgbbbfc.",
  ".cfbbbgccffffffffffffffccgbbbfc.",
  ".cfbbbgdccccccccccccccccdgbbbfc.",
  ".cfbbbbgccccccccccccccccgbbbbfc.",
  ".cfbbbbegdccccccccccccdgebbbbfc.",
  ".cfbbbbbeggddddddddddggebbbbbfc.",
  ".cfbbbbbbbeeeeeeeeeeeebbbbbbbfc.",
  ".cfbbbbbbhhhebbbbbbehhhbbbbbbfc.",
  ".cfbbbbbbhhhebbbbbbehhhbbbbbbfc.",
  ".cfbbbbbbhhhebbbbbbehhhbbbbbbfc.",
  ".cfbbbbbbhhhebbbbbbehhhbbbbbbfc.",
  ".cfbbbbbbhhhebbbbbbehhhbbbbbbfc.",
  ".cfbbbbbbhhhebbbbbbehhhbbbbbbfc.",
  ".cfbbbbbbgccccccccccccgbbbbbbfc.",
  ".cfbbbbbbbggccccccccggbbbbbbbfc.",
  ".cfbbbbbbbbeeeeeeeeeebbbbbbbbfc.",
  ".cfbbbbbbbeffffffffffebbbbbbbfc.",
  ".cfbbbbbbecggggggggggcebbbbbbfc.",
  ".cfbbbbbbfccccccccccccfbbbbbbfc.",
  ".cfebbbbefdciiiiiiiicdfebbbbefc.",
  "..cfbbbbefdciiiiiiiicdfebbbbfc..",
  "..cfebbbefdc........cdfebbbefc..",
  "..cffbbbffdc........cdffbbbffc..",
  "...cfebeffdc........cdffebefc...",
  "...cffbffddc........cddffbffc...",
  "...cdffffddc........cddffffdc...",
  "...cdcfddcdc........cdcddfcdc...",
  "...cddffdddc........cdddffddc...",
  "....cddddjjc........cjjddddc....",
  "....cjjjjjjc........cjjjjjjc....",
  "....cjjjjjjc........cjjjjjjc....",
  "....icjjjjci........icjjjjci....",
  "....iiccccii........iiccccii....",
  ".....iiiiii..........iiiiii.....",
}

return FerryArt
