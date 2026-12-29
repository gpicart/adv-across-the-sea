-- The things on the screen of the PC, a letter a pixel, as in
-- src/PadIcons.lua.  src/PcPainter.lua puts them together.  Drawn for this mod.
local PcPictures = {}

PcPictures.crate_back = {
  colors = { A = "a87444", B = "5c3c24", C = "442a1c", K = "24223a" },
  rows = {
    "..................................................", "..................................................",
    ".......KKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKK.......", "......KKAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKK......",
    "......KBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBK......", ".....KKBBBCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCBBBKK.....",
    ".....KBBBBCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCBBBBK.....", "....KKBBBCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCBBBKK....",
    "....KBBBBCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCBBBBK....", "...KKBBBCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCBBBKK...",
    "...KBBBBCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCBBBBK...", "..KKBBBCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCBBBKK..",
    "..KBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBK..", "..KKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKs.",
    "...ssssssssssssssssssssssssssssssssssssssssssssss.", "...ssssssssssssssssssssssssssssssssssssssssssssss.",
    "..................................................", "..................................................",
    "..................................................", "..................................................",
    "..................................................", "..................................................",
    "..................................................", "..................................................",
    "..................................................", "..................................................",
  },
}

PcPictures.crate_front = {
  colors = { A = "d8a868", B = "a87038", C = "f4d094", D = "7c4c28", E = "cc9450", F = "f8e0b0", G = "5c3820",
    H = "8c5c30", I = "f8f0d8", J = "e4b470", K = "24223a", L = "b0a080" },
  rows = {
    "..................................................", "..................................................",
    "..KKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKK..", "..KABBBBBCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCABBBBBK..",
    "..KABBBBDEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEABBBBDKs.", "..KABBBBDEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEABBBBDKs.",
    "..KABFBBDEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEABFBBDKs.", "..KABBGBDEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEABBGBDKs.",
    "..KABBBBDEEEEEEEEEEDDDDDDDDDDDDEEEEEEEEEEABBBBDKs.", "..KABBBBDHHHHHHHHHDIIIIIIIIIIIIDHHHHHHHHHABBBBDKs.",
    "..KABBBBDJJJJJJJJJDIIIIIIIIIIIIDJJJJJJJJJABBBBDKs.", "..KABBBBDEEEEEEEEEDIILLLLLLLLIIDEEEEEEEEEABBBBDKs.",
    "..KABBBBDEEEEEEEEEDIIIIIIIIIIIIDEEEEEEEEEABBBBDKs.", "..KABBBBDEEEEEEEEEDIILLLLLLLLIIDEEEEEEEEEABBBBDKs.",
    "..KABBBBDEEEEEEEEEDIIIIIIIIIIIIDEEEEEEEEEABBBBDKs.", "..KABBBBDEEEEEEEEEDIILLLLLIIIIIDEEEEEEEEEABBBBDKs.",
    "..KABBBBDHHHHHHHHHDIIIIIIIIIIIIDHHHHHHHHHABBBBDKs.", "..KABBBBDJJJJJJJJJDIIIIIIIIIIIIDJJJJJJJJJABBBBDKs.",
    "..KABBBBDEEEEEEEEEEDDDDDDDDDDDDEEEEEEEEEEABBBBDKs.", "..KABBBBDEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEABBBBDKs.",
    "..KABFBBDEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEABFBBDKs.", "..KABBGBDEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEABBGBDKs.",
    "..KABBBBDEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEABBBBDKs.", "..KABBBBDHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHABBBBDKs.",
    "..KKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKs.", "...ssssssssssssssssssssssssssssssssssssssssssssss.",
  },
}

PcPictures.potion = {
  colors = { A = "e8ecf8", B = "f0a040", C = "98a4c4", D = "b8c0d8", E = "9c78e0", F = "b89cf0", G = "d0b8fc",
    H = "6448a8", I = "f8f8fc", J = "e84c48", K = "24223a" },
  rows = {
    "......................", "......................", ".............KKK......", "..KKKKKKKKKKKKAK......",
    "..KBAAAAAAAAAAAKs.....", "..KBAAAAAAAAAAAKK.....", "..KKAAAAAAAAAAAAK.....", "...KKKKCCCCCCCCCKs....",
    "...ssKCKADDDDDKKKs....", "....KKCKADDDDDKsss....", "....KCCCADDDDDKKKs....", "....KCCCEEEEEEEEKK....",
    "...KKEFEEEEEEEEEEKK...", "...KEGFEEEEEEEEEEHK...", "...KEGFEEEEEEEEEEHKs..", "...KEGFIIIIIIIIIEHKs..",
    "...KEGFIIIJJJIIIEHKs..", "...KEGFIIJJJJJIIEHKs..", "...KEGFIIJJJJJIIEHKs..", "...KEGFIIJJJJJIIEHKs..",
    "...KEGFIIIJJJIIIEHKs..", "...KEGFIIIIIIIIIEHKs..", "...KEGFEEEEEEEEEEHKs..", "...KEGFEEEEEEEEEEHKs..",
    "...KKEFEEEEEEEEEEKKs..", "....KKHHHHHHHHHHKKss..", "....sKKKKKKKKKKKKsss..", ".....ssssssssssssss...",
  },
}

PcPictures.up = {
  colors = { A = "58c068", B = "c0f4b8", C = "a0e8a0", D = "30884c", K = "24223a" },
  rows = {
    ".................", ".......KKK.......", "......KKAKK......", ".....KKABAKK.....", "....KKABAAAKK....",
    "...KKABAAAAAKK...", "..KKABAAAAAAAKK..", ".KKABAAAAAAAAAKK.", "KKABAAAAAAAAAAAKK", "KABAAACAAAAAAAAAK",
    "KKKKKACAAAADKKKKK", ".sssKACAAAADKssss", ".sssKACAAAADKssss", "....KACAAAADKs...", "....KACAAAADKs...",
    "....KACAAAADKs...", "....KACAAAADKs...", "....KDDDDDDDKs...", "....KKKKKKKKKs...", ".....sssssssss...",
  },
}

PcPictures.down = {
  colors = { A = "c8e4ff", B = "5898ec", C = "a4ccfc", D = "3060b0", K = "24223a" },
  rows = {
    ".................", "....KKKKKKKKK....", "....KAAAAAAAK....", "....KBCBBBBDKs...", "....KBCBBBBDKs...",
    "....KBCBBBBDKs...", "....KBCBBBBDKs...", "....KBCBBBBDKs...", "....KBCBBBBDKs...", "KKKKKBCBBBBDKKKKK",
    "KBAAAACBBBBDBBBBK", "KKBBBBBBBBBBBBDKK", ".KKBBBBBBBBBBDKKs", ".sKKBBBBBBBBDKKss", "..sKKBBBBBBDKKsss",
    "...sKKBBBBDKKsss.", "....sKKBBDKKsss..", ".....sKKBKKsss...", "......sKKKsss....", ".......sssss.....",
  },
}

PcPictures.right = {
  colors = { A = "f8c040", B = "fff0a8", C = "c07820", D = "ffe080", K = "24223a" },
  rows = {
    ".........KKK........", ".........KAKK.......", ".........KBAKK......", ".........KABAKK.....",
    ".KKKKKKKKKAABAKK....", ".KCAAAAAAAAAABAKK...", ".KCDDDDDDDDAAABAKK..", ".KCAAAAAAAAAAAABAKK.",
    ".KCAAAAAAAAAAAAABAK.", ".KCAAAAAAAAAAAAAAKKs", ".KCAAAAAAAAAAAAAKKss", ".KCCCCCCCCAAAAAKKsss",
    ".KKKKKKKKKAAAAKKsss.", "..sssssssKAAAKKsss..", "..sssssssKAAKKsss...", ".........KAKKsss....",
    ".........KKKsss.....",
  },
}

PcPictures.left = {
  colors = { A = "f8c040", B = "fff0a8", C = "c07820", D = "ffe080", K = "24223a" },
  rows = {
    "........KKK.........", ".......KKAK.........", "......KKABKs........", ".....KKABAKs........",
    "....KKABAAKKKKKKKKK.", "...KKABAAAAAAAAAACK.", "..KKABAAADDDDDDDDCKs", ".KKABAAAAAAAAAAAACKs",
    ".KABAAAAAAAAAAAAACKs", ".KKAAAAAAAAAAAAAACKs", "..KKAAAAAAAAAAAAACKs", "..sKKAAAAACCCCCCCCKs",
    "...sKKAAAAKKKKKKKKKs", "....sKKAAAKsssssssss", ".....sKKAAKsssssssss", "......sKKAKs........",
    ".......sKKKs........",
  },
}

PcPictures.letter = {
  colors = { A = "fcf8ec", B = "b8a880", C = "ffffff", D = "dcd0b0", E = "e04c44", F = "ffb0a0", G = "c8bc98",
    K = "24223a" },
  rows = {
    "............................", ".KKKKKKKKKKKKKKKKKKKKKKKKKK.", ".KAAAAAAAAAAAAAAAAAAAAAAAAK.",
    ".KABCAAAAAAAAAAAAAAAAAAABDKs", ".KAABCAAAAAAAAAAAAAAAAABADKs", ".KAAABCCAAAAAAAAAAAAABBAADKs",
    ".KAAAAABCAAAAAAAAAAABAAAADKs", ".KAAAAAABCAAAEEAAAABAAAAADKs", ".KAAAAAAABCCFFEEAABAAAAAADKs",
    ".KAAAAAAAABEEEEEEBAAAAAAADKs", ".KAAAAAAAADEEEEEEDAAAAAAADKs", ".KAAAAAAADAAEEEEAADAAAAAADKs",
    ".KAAAAADDAAAAEEAAAADDAAAADKs", ".KAAAADAAAAAAAAAAAAAADAAADKs", ".KAAADAAAAAAAAAAAAAAAADAADKs",
    ".KAADAAAAAAAAAAAAAAAAAADADKs", ".KADAAAAAAAAAAAAAAAAAAAADDKs", ".KGGGGGGGGGGGGGGGGGGGGGGGDKs",
    ".KKKKKKKKKKKKKKKKKKKKKKKKKKs", "..ssssssssssssssssssssssssss",
  },
}

PcPictures.mailbox = {
  colors = { A = "b8c0d8", B = "ff9c88", C = "e84c48", D = "a82c34", E = "5890dc", F = "c0dcfc", G = "90bcf4",
    H = "34548c", I = "20345c", J = "3c6cb0", K = "24223a", L = "f0c050", M = "b8a880", N = "fcf8ec",
    O = "c8bc98", P = "305c9c", Q = "d8a868", R = "a87444", T = "74482c", U = "a8dc80", V = "78b858" },
  rows = {
    "............................................", "............................................",
    "............................KKKKKKKKKKKK....", "............................KAABBBBBBBBK....",
    "............................KAACCCCCCCCKs...", "............................KAACCCCCCCCKs...",
    "............................KAACCCCCCCCKs...", "............................KAACCCCCCCCKs...",
    "............................KAACCCCCCCCKs...", "...........KKKKKKKKKKKKKKKKKKAADDDDDDDDKs...",
    ".........KKKEFFFFFFFFFFFFFFFFAAFKKKKKKKKs...", ".......KKKGGGGGGGGGGGGGGGGGGGAAGGEKKKssss...",
    "......KKEEEEEEEEEEEEEEEEEEEEEAAEEEEEKKsss...", "......KEEEHHHHHHHEEEEEEEEEEEEAAEEEEEEK......",
    ".....KKEEHHHHHHHHHEEEEEEEEEEEAAEEEEEEKK.....", ".....KEEHHHHIIIHHHHEEEEEEEEEEAAEEEEEEEK.....",
    "....KKEHHHIIIIIIIHHHEEEEEEEEEAAEEEEEEEKK....", "....KEEHHHIIIIIIIHHHEEEEEEEEEAAEEEEEEEEK....",
    "....KEEHHIIIIIIIIIHHEEEEEEEEEAAEEEEEEEJKs...", ".KKKKEEHHIIIIIIIIIHHEEEEEEEELLLLEEEEEEJKs...",
    ".KMNNNNNNNNNNNNMIIHHEEEEEEEELLLLEEEEEEJKs...", ".KNMMNNNNNNNNMMNIIHHEEEEEEEELLLLEEEEEEJKs...",
    ".KNNNMNNNNNNMNNNIIHHEEEEEEEELLLLEEEEEEJKs...", ".KNNNNMMNNMMNNNNIIHHEEEEEEEEEEEEEEEEEEJKs...",
    ".KNNNNNNMMNNNNNNIIHHEEEEEEEEEEEEEEEEEEJKs...", ".KNNNNNNNNNNNNNNIIHHEEEEEEEEEEEEEEEEEEJKs...",
    ".KNNNNNNNNNNNNNNIIHHEEEEEEEEEEEEEEEEEEJKs...", ".KOOOOOOOOOOOOOOIIHHEEEEEEEEEEEEEEEEEEJKs...",
    ".KKKKEEHHHHHHHHHHHHHEEEEEEEEEEEEEEEEEEJKs...", "..ssKEEHHHHHHHHHHHHHEEEEEEEEEEEEEEEEEEJKs...",
    "..ssKPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPJKs...", "....KKKKKKKKKKKKKKKQRRRRTKKKKKKKKKKKKKKKs...",
    ".....sssssssssssssKQRRRRTKsssssssssssssss...", ".....sssssssssssssKQRRRRTKsssssssssssssss...",
    "..................KQRRRRTKs.................", "..................KQRRRRTKs.................",
    "..................KQRRRRTKs.................", "..................KQRRRRTKs.................",
    "..................KQRRRRTKs.................", "..................KQRRRRTKs.................",
    "..................KQRRRRTKs.................", "..............KKKKKQRRRRTKKKKK..............",
    ".............KKUUUUQRRRRTKUUUKKK............", ".............KVVVVVVVVVVVVVVVVVK............",
    ".............KVVVVVVVVVVVVVVVVVKs...........", ".............KVVVVVVVVVVVVVVVVVKs...........",
    ".............KKKKKKKKKKKKKKKKKKKs...........", "..............sssssssssssssssssss...........",
  },
}

PcPictures.plant = {
  colors = { A = "88d078", B = "48a058", C = "2c7048", D = "ffc498", E = "e89460", F = "a04c30", G = "d87848",
    H = "f4ac7c", K = "24223a" },
  rows = {
    "........................................", "...................KKK..................",
    "...................KAK..................", "..................KKAKK.................",
    ".......KKK........KAAAK........KKK......", ".......KBKK......KKABAKK......KKBK......",
    ".......KBBKKK....KAABAAK....KKKBBKs.....", ".......KBBBBKK...KAABAAKs..KKBBBBKs.....",
    ".......KBABBBKK.KKAABAAKK.KKBBBABKs.....", ".......KBBABBBKKKAAABAAAKKKBBBABBKs.....",
    ".......KBBABBBBKKAAABAAAKKBBBBABBKs.....", ".......KKBBABBBBAAAABAAAABBBBABBKKs.....",
    "........KBBABBBBAAAABAAAABBBBABBKss.....", ".KKK....KBBBABBAAAAABAAAAABBABBBKss..KKK",
    ".KCKKKK.KBBBABBAAAAABAAAAABBABBBKsKKKKCK", ".KCCCCKKKBBBBABAAAAABAAAAABABBBBKKKCCCCK",
    ".KKCBCCCCBBBBABBAAAABAAAABBABBBBCCCCBCKK", "..KCCBCCCBBBBBABAAAABAAAABABBBBBCCCBCCKs",
    "..KKCCBCCCBBBBABAAAABAAAABABBBBCCCBCCKKs", "...KCCCBCCCBBBBABAAABAAABABBBBCCCBCCCKss",
    "...KCCCCBCCCBBBABAAABAAABABBBCCCBCCCCKss", "...KKCCCCBCCBBBBAAAABAAAABBBBCCBCCCCKKs.",
    "....KCCCCCBCCBBBABAABAABABBBCCBCCCCCKss.", "....KKCCCCCBCCBBBAAABAAABBBCCBCCCCCKKss.",
    ".....KCCCCCCBCCBBAAABAAABBCCBCCCCCCKss..", ".....KKKCCCCCBCCBBAABAABBCCBCCCCCKKKss..",
    "......sKKKKCCCBCCBAABAABCCBCCCKKKKsss...", "......sKKKKKKCCBCBBABABBCBCCKKKKKssss...",
    ".......KDDDDDDDDDDDDDDDDDDDDDDDDKss.....", ".......KEEEEEEEEEEEEEEEEEEEEEEEEKs......",
    ".......KEEEEEEEEEEEEEEEEEEEEEEEEKs......", ".......KEEEEEEEEEEEEEEEEEEEEEEEEKs......",
    ".......KEEEEEEEEEEEEEEEEEEEEEEEEKs......", ".......KKFFFFFFFFFFFFFFFFFFFFFFKKs......",
    "........KKGGGGGGGGGGGGGGGGGGGGKKss......", "........sKGGHGGGGGGGGGGGGGGFGGKsss......",
    ".........KGGHGGGGGGGGGGGGGGFGGKss.......", ".........KGGGHGGGGGGGGGGGGGFGGKs........",
    ".........KKGGHGGGGGGGGGGGGGFGKKs........", "..........KGGHGGGGGGGGGGGGGFGKss........",
    "..........KGGHGGGGGGGGGGGGFGGKss........", "..........KGGGHGGGGGGGGGGGFGGKs.........",
    "..........KGGGHGGGGGGGGGGGFGGKs.........", "..........KKGGHGGGGGGGGGGGFGKKs.........",
    "...........KGGGGGGGGGGGGGGFGKss.........", "...........KGGGGGGGGGGGGGGGGKss.........",
    "...........KKKKKKKKKKKKKKKKKKs..........", "............ssssssssssssssssss..........",
  },
}

PcPictures.power = {
  colors = { A = "8c98b8", B = "d4daec", C = "a82c34", D = "e8544c", E = "ffa898", F = "fff8f0", K = "24223a" },
  rows = {
    "............................................", "............................................",
    ".................KKKKKKKKKK.................", "..............KKKKAAAAAAAAKKKK..............",
    "............KKKAAABBBBBBBBAAAKKK............", "..........KKKAABBBBBBBBBBBBBBAAKKK..........",
    ".........KKAABBBBBBBBBBBBBBBBBBAAKK.........", "........KKABBBBBBBCCCCCCCCBBBBBBBAKK........",
    ".......KKABBBBBBCCDDDDDDDDCCBBBBBBAKK.......", "......KKABBBBBCCDDDDDDDDDDDDCCBBBBBAKK......",
    ".....KKABBBBBCDDDDDEEDDDDDDDDDCBBBBBAKK.....", ".....KABBBBBCDDDEEEDFFFFDDDDDDDCBBBBBAK.....",
    "....KKABBBBCDDDEEEEDFFFFDDDDDDDDCBBBBAKK....", "....KABBBBCDDDEEEDDDFFFFDDDDDDDDDCBBBBAK....",
    "...KKABBBCDDDEEDDDDDFFFFDDDDDDDDDDCBBBAKK...", "...KABBBBCDDEEDDDDDDFFFFDDDDDDDDDDCBBBBAK...",
    "...KABBBCDDEEEDDFDDDFFFFDDDFDDDDDDDCBBBAKs..", "..KKBBBBCDDEEDDFFFDDFFFFDDFFFDDDDDDCBBBBKK..",
    "..KABBBCDDDEEDFFFFDDFFFFDDFFFFDDDDDDCBBBAK..", "..KABBBCDDDDDDFFFDDDFFFFDDDFFFDDDDDDCBBBAKs.",
    "..KABBBCDDDDDFFFFDDDFFFFDDDFFFFDDDDDCBBBAKs.", "..KABBBCDDDDDFFFDDDDFFFFDDDDFFFDDDDDCBBBAKs.",
    "..KABBBCDDDDDFFFDDDDDDDDDDDDFFFDDDDDCBBBAKs.", "..KABBBCDDDDDFFFDDDDDDDDDDDDFFFDDDDDCBBBAKs.",
    "..KABBBCDDDDDFFFDDDDDDDDDDDDFFFDDDDDCBBBAKs.", "..KABBBCCDDDDFFFFDDDDDDDDDDFFFFDDDDCCBBBAKs.",
    "..KKABBBCDDDDDFFFDDDDDDDDDDFFFDDDDDCBBBAKKs.", "...KABBBCCDDDDFFFFDDDDDDDDFFFFDDDDCCBBBAKss.",
    "...KAABBBCDDDDDFFFFFDDDDFFFFFDDDDDCBBBAAKss.", "...KKABBBCCDDDDDFFFFFFFFFFFFDDDDDCCBBBAKKs..",
    "....KAABBBCCDDDDDFFFFFFFFFFDDDDDCCBBBAAKss..", "....KKABBBBCCDDDDDDFFFFFFDDDDDDCCBBBBAKKss..",
    ".....KAABBBBCCDDDDDDDDDDDDDDDDCCBBBBAAKss...", ".....KKAABBBBCCCDDDDDDDDDDDDCCCBBBBAAKKss...",
    "......KKAABBBBCCCCDDDDDDDDCCCCBBBBAAKKss....", "......sKKAABBBBBCCCCCCCCCCCCBBBBBAAKKsss....",
    ".......sKKAAABBBBBCCCCCCCCBBBBBAAAKKsss.....", "........sKKAAAABBBBBBBBBBBBBBAAAAKKsss......",
    ".........sKKKAAAAABBBBBBBBAAAAAKKKsss.......", "..........ssKKKAAAAAAAAAAAAAAKKKssss........",
    "...........sssKKKKAAAAAAAAKKKKsssss.........", ".............ssssKKKKKKKKKKssssss...........",
    "...............ssssssssssssssss.............", "..................ssssssssss................",
  },
}

PcPictures.bin = {
  colors = { A = "f0f4fc", B = "b8c4dc", C = "6c7498", D = "98a4c4", E = "5c6488", F = "c8d0e4", K = "24223a" },
  rows = {
    "..................................", "..................................",
    "..................................", "..................................",
    "..KKKKKKKKKKKKKKKKKKKKKKKKKKKKKK..", "..KAAAAAAAAAAAAAAAAAAAAAAAAAAAAK..",
    "..KBBBBBBBBBBBBBBBBBBBBBBBBBBBBKs.", "..KBBBBBBBBBBBBBBBBBBBBBBBBBBBBKs.",
    "..KBBBBBBBBBBBBBBBBBBBBBBBBBBBBKs.", "..KCCCCCCCCCCCCCCCCCCCCCCCCCCCCKs.",
    "..KKKDDDDDDDDDDDDDDDDDDDDDDEDKKKs.", "...sKDDDDDDDDDDDDDDDDDDDDDDEDKsss.",
    "...sKDDDDDEFDDDEFDDEFDDEFDDEDKsss.", "....KKDDDDEFDDDEFDDEFDDEFDDEKKs...",
    ".....KDDDDEFDDDEFDDEFDDEFDDEKss...", ".....KDDDDEFDDDEFDDEFDDEFDEDKss...",
    ".....KDDDDEFDDDEFDDEFDDEFDEDKs....", ".....KDDDDDEFDDEFDDEFDEFDDEDKs....",
    ".....KDDDDDEFDDEFDDEFDEFDDEDKs....", ".....KDDDDDEFDDEFDDEFDEFDDEDKs....",
    ".....KKDDDDEFDDEFDDEFDEFDDEKKs....", "......KDDDDEFDDDEFEFDDEFDDEKss....",
    "......KDDDDEFDDDEFEFDDEFDDEKss....", "......KDDDDEFDDDEFEFDDEFDDEKs.....",
    "......KDDDDEFDDDEFEFDDEFDDEKs.....", "......KDDDDDEFDDEFEFDEFDDEDKs.....",
    "......KDDDDDEFDDEFEFDEFDDEDKs.....", "......KDDDDDEFDDEFEFDEFDDEDKs.....",
    "......KKDDDDEFDDEFEFDEFDDEKKs.....", ".......KDDDDEFDDEFEFDEFDDEKss.....",
    ".......KDDDDDDDDDDDDDDDDDEKss.....", ".......KEEEEEEEEEEEEEEEEEEKs......",
    ".......KKKKKKKKKKKKKKKKKKKKs......", "........ssssssssssssssssssss......",
  },
}

PcPictures.star = {
  colors = { A = "ffe070", B = "fffbd8", K = "24223a" },
  rows = {
    "...KKAK....", "...KAAKK...", "KKKKAAAKKKK", "AAAAABAAAAK", "KKAABAAAKKK", ".KKAAAAKKss", ".sKAAAAKsss",
    ".KKAAAAKKs.", ".KAAKKAAK..", ".KAKKKKAKs.", ".KKKssKKKs.",
  },
}

PcPictures.trophy = {
  colors = { A = "ffe890", B = "f0b83c", C = "a06c28", D = "fff8d8", E = "c88424", F = "b47c54", G = "7c4c34",
    K = "24223a" },
  rows = {
    "..................................", ".....KKKKKKKKKKKKKKKKKKKKKKKK.....",
    ".....KAAAAAAAAAAAAAAAAAAAAAAK.....", ".....KBBBBBBBBBBBBBBBBBBBBBBKs....",
    ".....KBBBBBBBBBBBBBBBBBBBBBBKs....", ".....KCCCCCCCCCCCCCCCCCCCCCCKs....",
    "...KKKBBBBBBBBBBDBBBBEEEEEEEKKK...", "..KKBBBBBBAABBBBDBBBBEEEEEEEEEKK..",
    "..KBBBBBBBAABBBDDDBBBEEEEEEEEEEK..", ".KKBBBKBBBAABBBDDDBBBEEEEEEKEEEKK.",
    ".KBBBKKKBBAADDDDDDDDDEEEEEKKKEEEK.", ".KBBBKsKBBAABDDDDDDDBEEEEEKsKEEEKs",
    ".KBBBKsKBBAABBDDDDDBBEEEEEKsKEEEKs", ".KBBBKsKBBAABBDDDDDBBEEEEEKsKEEEKs",
    ".KBBBKKKBBAABDDBBBDDBEEEEEKKKEEEKs", ".KKBBBKKBBBABDBBBBBDBEEEEEKKEEEKKs",
    "..KBBBBBBBBAABBBBBBBEEEEEEEEEEEKss", "..KKBBBBBBBBABBBBBBBEEEEEEEEEEKKss",
    "...KKKBBBKBBAABBBBBBEEEEKEEEKKKss.", "...ssKKKKKBBBABBBBBEEEEEKKKKKssss.",
    "....sssssKKBBAABBBBEEEEKKsssssss..", "......ssssKBBBBBBBEEEEEKssssss....",
    "..........KKBBBBEEEEEEKKss........", "...........KKKKBEEEKKKKss.........",
    "...........sssKBEEEKsssss.........", "............ssKBEEEKssss..........",
    "..........KKKKKBEEEKKKKK..........", "..........KAAAAAAAAAAAAK..........",
    "..........KBBBBBBBBBBBBKs.........", "......KKKKKBBBBBBBBBBBBKKKKK......",
    "......KFFFFFFFFFFFFFFFFFFFFK......", "......KGGGGGGGGGGGGGGGGGGGGKs.....",
    "......KGGGGGAAAAAAAAAAGGGGGKs.....", "......KGGGGGAAAAAAAAAAGGGGGKs.....",
    "......KGGGGGAAAAAAAAAAGGGGGKs.....", "......KGGGGGAAAAAAAAAAGGGGGKs.....",
    "......KGGGGGGGGGGGGGGGGGGGGKs.....", "......KGGGGGGGGGGGGGGGGGGGGKs.....",
    "......KKKKKKKKKKKKKKKKKKKKKKs.....", ".......ssssssssssssssssssssss.....",
  },
}

-- Who works in a house of the player's, behind a counter: the whole screen.
PcPictures.clerk = {
  colors = {
    K = "24223a", A = "a08040", B = "98cce4", C = "d0b468", D = "6c5030", E = "e0a0a0", F = "b0a0d0", G = "a8d0a0",
    H = "5c90b0", I = "fcdcb8", J = "e04848", L = "a83038", M = "f8a890", N = "fcfcfc", O = "ecb48c", P = "d4d4e4",
    Q = "d08c68", R = "f8d060", S = "943c30", T = "a8acc8", U = "c85838", V = "fcf8ec", W = "a880e8", X = "6c4cb0",
    Y = "d0b8fc", Z = "ffb890", a = "f08858", b = "f0c488", c = "c08a54", d = "8c5c38",
  },
  rows = {
    "..........................................................................",
    "................................KKKKKKKKKKK...............................",
    "..............................KKAAAAAAAAAAAKK.............................",
    "............................KKAAAAAAAAAAAAAAAK............................",
    "...........BBB.............KAAACCCCAAAAAAAAAADK..........BBB..............",
    "...........BBB............KAAACAAAAACCCAAAAAADDK.........BBB..............",
    "...EEE.....BBB...........KAAACAAAAAADAAAADAAADDDK........BBB.....EEE......",
    "..EEEEE...FFFFF..........KAACAACAAAADAAAAADAADDDDK......GGGGG...EEEEE.....",
    ".EEEEEEE..FFFFH.........KAAACACAAAADAAAAAADAADDDDK......GGGGH..EEEEEEE....",
    ".HHHBHHH..FFFFH.........KAAAAAAAAAAAAAAAAAAAADDDDDK.....GGGGH..HHHBHHH....",
    ".BBBBBBB..FFFFH........KAAAAAAAAAAAAAADDDDDDDDDDDDK.....GGGGH..BBBBBBB....",
    "..BBBBBB..FFFFH........KAAAAAAAAAAAKKKDDDDKKDDDDDDK.....GGGGH...BBBBBB....",
    "...BBBB...FFFFF........KAAAAAAKKAAKIIIKDDKIIKDDDDDK.....GGGGG....BBBB.....",
    "BBBBBBBBBBBBBBBBBBBB...KAAAAAKIIKKIIIIIKKIIIIKDDDDK...BBBBKKKKKBBBBBBBBBBB",
    "HHHHHHHHHHHHHHHHHHHH...KAAAAKIDDDIIIIIIIIDDDIKDDDDK...HHKKJJJJJKKHHHHHHHHH",
    "HHHHHHHHHHHHHHHHHHHH....KAAAKIIIIIIIIIIIIIIIIKDDDDK...HKJJJJJJJLLKHHHHHHHH",
    "........................KAAAKIKKKKIIIIIIKKKKIIKDDKK...KJJMMJJJJLLLK.......",
    ".......................KKAAKIIINKIIIIIIIINKIIIKDDKIK..KJJMJKKKJLLLK.......",
    ".......................KKAAKIIIKKIIIIIIIIKKIIIOKDKIK.KJJMJKNNNKLLLLKEEEEH.",
    "FFFFFFFH...............KIKKIIIIKKIIIIIIIIKKIIIOOKOIIKKJJJKNNNNNKLLLKEEEEH.",
    "FFFFFFFH...............KIKIIIIIKDIIIIIIIIKDIIIOOKOOIKKKKKKNNNPNKKKKKEEEEH.",
    "FFFFFFFH..GGGGGGH......KIKIIIIIIIIIIIQIIIIIIIIOOKIIK.KKKKKNNNPNKKKKKEEEEH.",
    "FFFFFFFH..GGGGGGH......KIIKIMMMIIIIIIQIIIIIMMMOKIIIK.KNNNNKNPNKNPPPKEEEEH.",
    "BBBBBBBH..GGGGGGH.......KKKIIMIIIIIIIIIIIIIIMIOKKKK..KKKNNNKKKNNPKKKBBBBH.",
    "FFFFFFFH..BBBBBBH..........KIIIIIIKIIIIIKIIIIIK.....KIIIKNNNNNNNKIIIKEEEH.",
    "FFFFFKKKKKKKKGGGH...........KIIIIIIKNNNKIIIIIIK.....KIIIKPPPPPPPKIIIKEEEH.",
    "FFFFKRNNNNNNNKGGH............KIIIIISSSSSIIIIKK......KIIIKKPPPPPKKIIIKEEEH.",
    "FFFFKRNNNNNNNKGGH.............KOOOOOOOOOOOOK........KIIIKIKKKKKIKIIIKEEEH.",
    "BBBBKTTTTTTTTKBBBBBB...........KOOOOOOOOOOK.........KIIIKIIIIIIIKIIIKBBBBB",
    "HHHHHKKKKKKKKHHHHHHH..........TNKKKKKKKKKKNT........KIIIKIIQIIQIKIIIKHHHHH",
    "HHHHHHKPPPPPKHHHHHHH.........TNNNTOOOOOOTNNNT........KIIIIIQIIQIOIIKHHHHHH",
    "......KPPPPPK.............KKTUUNNNTOOOOTNNNUUTKK......KIIIIIIIIIOOK.......",
    "......KPPPPPK............KVVVUUNNNNTOOTNNNNUUVVVK.....KOOOOOOOOOOOK.......",
    ".....KWKKKKKXK..........KVVVVUUNNNNNTTNNNNNUUVVVVK.....KOOOOOOOOOK........",
    "....KWWWWWWWXXK........KVVVVVUUUNNNNTNNNNNNUUVVKKKKKK...KKKKKKKKK.........",
    "....KWYWWWWWXXK.......KVVVVVVVUUNNNNTTNNNNUUVVKVVVVVVK..KIIIIOOOK.........",
    "....KWYWWWWWXXK......KPVVVVVVVUUTNTTVVTTNNUUVVKVVVVVVKK.KIIIIOOK..........",
    "....KNYNNNNNXXK.....KPPVVVVVVKUUKKKKKKKKKKUUKVVKVVVVKVKKKIIIIOOK..........",
    "....KNYNJNNNXXK.....KPPVVVVVKZZZZZZZZZZZZZZZZKVKVVVVKVVVKIIIIOOK..........",
    "....KNYJJJNNXXK.....KPPVVVVVKaaSSSSSSaaaaaaUUKVKVVVKVVVVVKKIIOOK..........",
    "....KNYNJNNNXXK.....KPPVVVVKaaSNNNNNNSaaaaaUUUKVKVVKVVVVVVVKKOOK..........",
    "....KNYNNNNNXXK.....KPPVVVVKaaSNTTTTNSaaaaaUUUKVKVVKVVVVVVVVVKK...........",
    "....KWYWWWWWXXK.....KPPVVVVKaaSNNNNNNSaaaaaUUUKVKVVKVVVVVVVVVVK...........",
    "KKKKKWWWWWWWXXKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKVVVVVVVVVVVVKKKKKKKKKKK",
    "bbbbbKWWWWWWXKbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbKKPPPPPPPPPPPPKbbbbbbbbbb",
    "bbbbbbKKKKKKKbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbKKPPPPPPPPPPKbbbbbbbbbbb",
    "ccccccccccccccccccccccccccccccccccccccccccccccccccccKKKPPPPPPKcccccccccccc",
    "KKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKPPPKKKKKKKKKKKKKK",
    "ddddddddKdddddddddddddddKdddddddddddddddKdddddddddddddddKKKKddddddddddddKd",
    "ddddddddKdddddddddddddddKdddddddddddddddKdddddddddddddddKdddddddddddddddKd",
    "ddddddddKdddddddddddddddKdddddddddddddddKdddddddddddddddKdddddddddddddddKd",
    "ddddddddKdddddddddddddddKdddddddddddddddKdddddddddddddddKdddddddddddddddKd",
  },
}

return PcPictures
