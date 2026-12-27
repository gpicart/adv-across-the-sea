-- The POKéPAD's drawings, a letter a pixel: "." is see-through and "s" the
-- soft shadow of the thing.  The big ones go on a tile (src/PadPainter.lua),
-- the three small ones in the top bar.  Drawn for this mod.
local PadIcons = {}

PadIcons.dex = {
  colors = { A = "b02428", B = "de3834", C = "f87868", D = "f8f8f8", E = "58b0f0", F = "f8d848", G = "70d870",
    H = "ffffff", I = "60282c", J = "c8e8d0", K = "24223a", L = "588870" },
  rows = {
    "............................", "............................", "............................",
    "......KKKKKKKKKKKKKKK.......", "......KAAABBBBBBBBBBKK......", "......KAAACCCCCCCCCCBK......",
    "......KAAABBDDBBBBBBBKs.....", "......KAAABDEEDBBFBGBKs.....", "......KAAADEHEEDBBBBBKs.....",
    "......KAAADEEEEDBBBBBKs.....", "......KAAABDEEDBBBBBBKs.....", "......KAAABBDDBBBBBBBKs.....",
    "......KAAABBBBBBBBBBBKs.....", "......KAAABBBBBBBBBBBKs.....", "......KAAABIIIIIIIIBBKs.....",
    "......KAAABIJJJJJJIBBKs.....", "......KAAABIJLLLLJIBBKs.....", "......KAAABIJJJJJJIBBKs.....",
    "......KAAABIJLLLJJIBBKs.....", "......KAAABIJJJJJJIBBKs.....", "......KAAABIIIIIIIIBBKs.....",
    "......KAAABBBBBBBBBBBKs.....", "......KAAABBBBBBBBBBBKs.....", "......KAAABBBBBBBBBBKKs.....",
    "......KKKKKKKKKKKKKKKss.....", ".......ssssssssssssssss.....", ".......sssssssssssssss......",
    "............................",
  },
}

PadIcons.ball = {
  colors = { A = "e23834", B = "ff9682", C = "f8f8f8", D = "c8ccd8", E = "f4f4f8", F = "c4c8d6", K = "24223a" },
  rows = {
    "............................", "............................", "............................",
    "............................", "..........KKKKKKKK..........", "........KKKAAAAAAKKK........",
    ".......KKAAAAAAAAAAKK.......", "......KKAAAABAAAAAAAKK......", ".....KKAAABBBAAAAAAAAKK.....",
    ".....KAAABBBAAAAAAAAAAK.....", "....KKAABBAAAAAAAAAAAAKK....", "....KAAABBAAAKKAAAAAAAAK....",
    "....KAAAAAAAKCCKAAAAAAAKs...", "....KKKKKKKKCDCCKKKKKKKKs...", "....KKKKKKKKCCCCKKKKKKKKs...",
    "....KEEEEEEEKCCKEEEEEEEKs...", "....KEEEEEEEEKKEEEEFFEEKs...", "....KKEEEEEEEEEEEEEFFEKKs...",
    ".....KEEEEEEEEEEEEFFEEKss...", ".....KKEEEEEEEEEFFFFEKKss...", "......KKEEEFFFFFFFEEKKss....",
    "......sKKEEFFFFFFEEKKsss....", ".......sKKKEEEEEEKKKsss.....", "........ssKKKKKKKKssss......",
    ".........ssssssssssss.......", "...........ssssssss.........", "............................",
    "............................",
  },
}

PadIcons.bag = {
  colors = { A = "78542c", B = "48a068", C = "88d098", D = "ecb848", E = "f8f0d0", F = "d89830", G = "f8d878",
    H = "c88c2c", K = "24223a" },
  rows = {
    "............................", "............................", "...........KKKKKK...........",
    "..........KKAAAAKK..........", "..........KAAAAAAK..........", ".........KKAAKKAAKK.........",
    ".........KAAKKKKAAK.........", ".......KKKAAKKKKAAKKK.......", "......KKBBBBBBBBBBBBKK......",
    ".....KKBCCCCCCCCCCCCBKK.....", ".....KBBBBBBBBBBBBBBBBK.....", ".....KBBBBBBBBBBBBBBBBKs....",
    ".....KBBBBBBAAAABBBBBBKs....", ".....KDBBBBBAEEABBBBBDKs....", ".....KDDBBBBAEEABBBBDDKs....",
    ".....KDDDDDDAEEADDDDDDKs....", ".....KDDDDDDAAAADDDDDDKs....", ".....KDDDDFFFFFFFFDDDDKs....",
    ".....KDDDFGGGGGGGGFDDDKs....", ".....KDDDFFFFFFFFFFDDDKs....", ".....KDHDFFFFFFFFFFDDDKs....",
    ".....KKHDDFFFFFFFFDDDKKs....", "......KHDDDDDDDDDDDDDKss....", "......KKKDDDDDDDDDDKKKss....",
    ".......sKKKKKKKKKKKKsss.....", ".......ssssssssssssssss.....", ".........ssssssssssss.......",
    "............................",
  },
}

PadIcons.map = {
  colors = { A = "f8eecc", B = "e4d6ac", C = "60a0e8", D = "68b870", E = "c83c34", K = "24223a" },
  rows = {
    "............................", "............................", "............................",
    "............................", "............................", "...KKK..........KKKK........",
    "...KAKKKKKKKKKKKKBAKKKKKKK..", "...KAAAAAAABBBBBBBAAAAACAK..", "...KADAAAAABBBBBBBCCCCCCAKs.",
    "...KADDDDDABBBBBBBCCCCCCAKs.", "...KADDDDDABBBBBEBACCCCCAKs.", "...KADDDDDABBBEBBBECCCCCAKs.",
    "...KADDDDAABBBBBBBACCCCCAKs.", "...KADDDDAABEBBBBDAAAAACAKs.", "...KAAAADAABBBBDDDAAAAAAAKs.",
    "...KAAAAAAEBDDDDDDAEAAEAAKs.", "...KAAAAAAABDDDDDDAAEEAAAKs.", "...KAAAAEAABDDDDDDAAEEAAAKs.",
    "...KAAAAAAABDDDDDDAEAAEAAKs.", "...KAAAAAAABDDDDDDAAAAAAAKs.", "...KAAAAAAABDDDDDDAAAAAAAKs.",
    "...KAAAAAAABDBBBBBAAAAAAAKs.", "...KKKKKKKABKKKKKKKKKKKKAKs.", "....sssssKKKKssssssssssKKKs.",
    "....sssssssssssssssssssssss.", "..........ssss..........sss.", "............................",
    "............................",
  },
}

PadIcons.dexnav = {
  colors = { A = "e8ecf4", B = "2c8060", C = "a0f4b0", D = "54b07c", E = "78d898", F = "fff078", G = "68d060",
    K = "24223a" },
  rows = {
    "............................", "............................", "..........KKKKKKKK..........",
    "........KKKAAAAAAKKK........", ".......KKAAAAAAAAAAKK.......", "......KKAAABBBCCCAAAKK......",
    ".....KKAAABBBDCCCCAAAKK.....", "....KKAABBBBBDCCCCCCAAKK....", "....KAAABBBBEDCCCCCCAAAK....",
    "...KKAABBBBEBDCCCCCBBAAKK...", "...KAABBBBEBBDCCCCBBBBAAK...", "...KAABBBEBBBDCCBBEBBBAAKs..",
    "...KAABDDDDDDDCDDDDDDBAAKs..", "...KAABBBEBBBDBBBBEBBBAAKs..", "...KAABBBFFBBDBBBBEBBBAAKs..",
    "...KAABBBFFBBDBBBEBBBBAAKs..", "...KKAABBBBEBDBBEBBBBAAKKs..", "....KAAABBBBEDEEBBBBAAAKss..",
    "....KKAABBBBBDBBBBBBAAKKss..", ".....KKAAABBBDBBBBAAAKKss...", ".....KKKAGABBBBGBAAAKGKss...",
    ".....KGKKGAAGAAGAAGKKGKK....", ".....KGGGGGAGGGGGKGGGGGK....", "....KKGGGGGKGGGGGKGGGGGKK...",
    "....KGGGGGGGGGGGGGGGGGGGK...", "....KGGGGGGGGGGGGGGGGGGGKs..", "....KKKKKKKKKKKKKKKKKKKKKs..",
    ".....sssssssssssssssssssss..",
  },
}

PadIcons.phone = {
  colors = { A = "f8d848", B = "e04038", C = "f88070", D = "f8f0e0", E = "a82830", K = "24223a" },
  rows = {
    "............................", "..................KK........", "...........K.....KAAKK......",
    ".........KKBK.....KKAAK.....", "......KKKCCDBK..K.ssKKAK....", ".....KBCDDDDBBKKAKKsssKAK...",
    ".....KCBBDDDDBBKKAAK.sKAKs..", "....KBBBBDDDBBKssKKAK..KAK..", "....KBBBBBDBBKssssKAKs.KAKs.",
    "...KBBCBBBBBBKss..sKss..Kss.", "...KBECBBBBBKss....sss..sss.", "...KBEBCBBBBKss.....s....s..",
    "....KBECBBBKss..............", "....KBECBBBKss..............", "....KBEBCBBBK........K......",
    ".....KBECBBBBK......KBK.....", ".....KBEBCBBBBK...KKBBBK....", "......KBEBCBBBBKKKBBBDBBK...",
    "......sKBECBBBBBBBBDDDBBBK..", ".......sKEBCBBBBBBBDDDDBBKs.", "........KBEBCBBBBBBDDDDBKss.",
    ".........KBEBCCBBBDDDDBBKss.", ".........sKBEEBCCBDDDDBKss..", "..........sKKBEEBCBBBBBKss..",
    "...........ssKKBEBBBKKKss...", "............sssKKBKKsssss...", "..............sssKssssss....",
    "................sssss.......",
  },
}

PadIcons.radio = {
  colors = { A = "d8483c", B = "f48c74", C = "9c2830", D = "3c3450", E = "6c6484", F = "b8c0d4", G = "f0f4fc",
    H = "fce8a0", I = "fff8d8", R = "e83028", Y = "f0c048", W = "fff4c0", K = "24223a" },
  rows = {
    "......................KK....", ".....................KRRK...", ".....................KRRKs..",
    "........KKKKKKKKK....KGKss..", ".......KGGGGGGGGGK...KGKss..", ".......KFFFFFFFFFK..KGKss...",
    ".......KFFKKKKKFFK..KGKss...", ".......KFFK...KFFKsKGKss....", ".......KFFK...KFFKsKGKss....",
    ".....KKKFFKKKKKFFKKGKKs.....", ".....KBBBBBBBBBBBBBBBBK.....", "....KBAAAAAAAAAAAAAAAACK....",
    "....KBAAADDDAAAAIIIIIACKs...", "....KBADDFEDDDAAHHRHHACKs...", "....KBADDEDEDDAAHHRHHACKs...",
    "....KBDDEDEDEDDAHHRHHACKs...", "....KBDEDEDEDEDAAAAAAACKs...", "....KBDDEDEDEDDAAAAAAACKs...",
    "....KBADDEDEDDAAWYAWYACKs...", "....KBADDDEDDDAAYYAYYACKs...", "....KBAAADDDAAAAAAAAAACKs...",
    "....KCCCCCCCCCCCCCCCCCCKs...", ".....KCCCCCCCCCCCCCCCCKss...", ".....sKKKKKKKKKKKKKKKKsss...",
    "......ssssssssssssssssss....", ".......ssssssssssssssss.....", "............................",
    "............................",
  },
}

PadIcons.passport = {
  colors = { A = "1c2860", B = "2c3e84", C = "f8eecc", D = "f0c458", E = "a88c48", K = "24223a" },
  rows = {
    "............................", "............................", "............................",
    ".....KKKKKKKKKKKKKKK........", ".....KAABBBBBBBBBBBKKKK.....", ".....KAABBBBBBBBBBBBCCK.....",
    ".....KAABBBBBBBBBBBBCCKs....", ".....KAABBBDDDDBBBBBCCKs....", ".....KAABBDBDBBDBBBBCCKs....",
    ".....KAABDBBDBBBDBBBCCKs....", ".....KAABDDDDDDDDBBBCCKs....", ".....KAABDBBDBBBDBBBCCKs....",
    ".....KAABDBBDBBBDBBBCCKs....", ".....KAABBDBDBBDBBBBCCKs....", ".....KAABBBDDDDBBBBBCCKs....",
    ".....KAABBBBBBBBBBBBCCKs....", ".....KAABBBBBBBBBBBBCCKs....", ".....KAABDDDDDDDDBBBCCKs....",
    ".....KAABBBBBBBBBBBBCCKs....", ".....KAABBEEEEEEBBBBCCKs....", ".....KAABBBBBBBBBBBBCCKs....",
    ".....KAABBBBBBBBBBBBCCKs....", ".....KAABBBBBBBBBBBCCCKs....", ".....KKKCCCCCCCCCCCCCCKs....",
    "......sKKKKKKKKKKKKKKKKs....", "......ssssssssssssssssss....", "........ssssssssssssssss....",
    "............................",
  },
}

PadIcons.save = {
  colors = { A = "5c70c8", B = "d8dce8", C = "98a8f0", D = "e24840", E = "f8f4e8", F = "a0a4b8", K = "24223a" },
  rows = {
    "............................", "............................", "............................",
    "....KKKKKKKKKKKKKKKKK.......", "....KAAAABBBBBBBBBAAKK......", "....KACCCBBBBBAAABCAAKK.....",
    "....KAAAABBBBBAAABAAAAKK....", "....KAAAABBBBBAAABAAAAAK....", "....KAAAABBBBBAAABAAAAAKs...",
    "....KAAAABBBBBAAABAAAAAKs...", "....KAAAABBBBBBBBBAAAAAKs...", "....KAAAAAAAAAAAAAAAAAAKs...",
    "....KAAAAAAAAAAAAAAAAAAKs...", "....KAAAAAAAAAAAAAAAAAAKs...", "....KAAADDDDDDDDDDDDAAAKs...",
    "....KAAAEEEEEEEEEEEEAAAKs...", "....KAAAEEEEEEEEEEEEAAAKs...", "....KAAAEEFFFFFFFFEEAAAKs...",
    "....KAAAEEEEEEEEEEEEAAAKs...", "....KAAAEEEEEEEEEEEEAAAKs...", "....KAAAEEFFFFFFEEEEAAAKs...",
    "....KAAAEEEEEEEEEEEEAAAKs...", "....KAAAEEEEEEEEEEEEAAAKs...", "....KAAAEEEEEEEEEEEEAAAKs...",
    "....KKKKKKKKKKKKKKKKKKKKs...", ".....ssssssssssssssssssss...", ".....ssssssssssssssssssss...",
    "............................",
  },
}

PadIcons.gear = {
  colors = { A = "b0b8cc", B = "ccd2e2", C = "f8f8ff", D = "545c7c", E = "282c44", F = "8c94b0", K = "24223a" },
  rows = {
    "............................", "...........KKKKK............", "..........KKAAAKK...........",
    "..........KAAAAAK...........", ".....KKKKKKAAAAAKKKKKK......", "....KKAAAKKAAAAAKKAAAKK.....",
    "....KAAAAAKBBBBBBAAAAAK.....", "....KAAAAABBCCCBBBAAAAKs....", "....KAAABBCCCCCBBBBBAAKs....",
    "....KKAABCCCBBBBBBBBAKKs....", "..KKKKKBCCBBDDDDBBBBBKKKK...", ".KKAAABBCCBDDDDDDBBBBBAAKK..",
    ".KAAAABCCBDDDEEDDDBBBBAAAK..", ".KAAAABBBBDDEEEEDDBBBBAAAKs.", ".KAAAABBBBDDEEEEDDBBBBAAAKs.",
    ".KKAAABBBBDDDEEDDDBFFBAAKKs.", "..KKKKBBBBBDDDDDDBFFBBKKKss.", "..ssKKABBBBBDDDDBBFFBKKssss.",
    "...sKAAABBBBBBBBFFFBAAKsss..", "....KAAABBBBFFFFFFBBAAKs....", "....KAAAAABBFFFFBBAAAAKs....",
    "....KKAAAKKBBBBBBKAAAKKs....", ".....KKKKKKAAAAAKKKKKKss....", ".....sssssKAAAAAKsssssss....",
    "......ssssKKAAAKKssssss.....", "...........KKKKKss..........", "...........sssssss..........",
    "............sssss...........",
  },
}

PadIcons.today = {
  colors = { A = "c8ccd8", B = "e24840", C = "ff8c7c", D = "f09828", E = "faf8f0", F = "fac838", G = "fff4b4",
    K = "24223a" },
  rows = {
    "............................", "............................", "........KKKK....KKKK........",
    "........KAAK....KAAK........", "........KAAKs...KAAKs.......", "....KKKKKAAKKKKKKAAKKKKK....",
    "....KBBBBAABBBBBBAABBBBK....", "....KBCCCAACCCCCCAACCCBKs...", "....KBBBBAABBBBBBAABBBBKs...",
    "....KBBBBBBBBBBBBBBBBBBKs...", "....KBBBBBBBBBBBBBBBBBBKs...", "....KBBBBBBBBDBBBBBBBBBKs...",
    "....KEEEEDEEEEEEEDEEEEEKs...", "....KEEEEEEEFFFFEEEEEEEKs...", "....KEEEEEEFFFFFFEEEEEEKs...",
    "....KEEEEEFFGFFFFFEEEEEKs...", "....KEEEDEFFFFFFFFDEEEEKs...", "....KEEEEEFFFFFFFFEEEEEKs...",
    "....KEEEEEFFFFFFFFEEEEEKs...", "....KEEEEEEFFFFFFEEEEEEKs...", "....KEEEEDEEFFFFEDEEEEEKs...",
    "....KEEEEEEEEDEEEEEEEEEKs...", "....KEEEEEEEEEEEEEEEEEEKs...", "....KKEEEEEEEEEEEEEEEEKKs...",
    ".....KKKKKKKKKKKKKKKKKKss...", ".....ssssssssssssssssssss...", "......ssssssssssssssssss....",
    "............................",
  },
}

PadIcons.box = {
  colors = { A = "e23834", B = "ff9682", C = "3454a4", D = "f8f8f8", E = "24346c", F = "f6f6fa", G = "94bcff",
    H = "d6e6ff", I = "5484e0", J = "faf6e8", K = "24223a", L = "e24840" },
  rows = {
    "............................", "............................", "..........KKKKKKK...........",
    "........KKKAAAAAKKK.........", ".......KKAAAAAAAAAKK........", ".......KAABAAAAAAAAK........",
    "......KKABAAAAAAAAAKK.......", "......KAABAAAAAAAAAAK.......", "....KKKAAAAAKKKAAAAAKKKK....",
    "....KCCKKKKKKDKKKKKKCCCK....", "...KKEEFFFFFKKKFFFFFEEEKK...", "..KKEEEFFFFFFFFFFFFFEEEEKK..",
    "..KGHHHHHHHHHHHHHHHHHHHGGK..", "..KGGGGGGGGGGGGGGGGGGGGGGKs.", "..KGGGGGGGGGGGGGGGGGGGGGGKs.",
    "..KCCCCCCCCCCCCCCCCCCCCCCKs.", "..KKGIIIIIIIIIIIIIIIIICCKKs.", "...KGIIIICCCCCCCCCCIIICCKss.",
    "...KGIIIICJJJJJJJJCIIICCKss.", "...KGIIIICJLLLLLLJCIIICCKs..", "...KGIIIICJJJJJJJJCIIICCKs..",
    "...KGIIIICCCCCCCCCCIIICCKs..", "...KGIIIIIIIIIIIIIIIIICCKs..", "...KCCCCCCCCCCCCCCCCCCCCKs..",
    "...KKKKKKKKKKKKKKKKKKKKKKs..", "....ssssssssssssssssssssss..", "....ssssssssssssssssssssss..",
    "............................",
  },
}

PadIcons.pokenav = {
  colors = { A = "ff9c8c", B = "de4840", C = "58202c", D = "a8e0f0", E = "68c070", F = "f8e8c8", G = "de2828",
    H = "ffe060", I = "f8f0c8", J = "f8f8ff", K = "24223a", L = "ffbeaa", M = "a0282c" },
  rows = {
    "............................", "............................", "............................",
    "............................", "............................", "......KKKKKKKKKKKKKKKK......",
    "....KKKAAAAAAAAAAAAAAKKK....", "....KBBBBBBBBBBBBBBBBBBK....", "...KKBBBCCCCCCCCCCCCBBBKK...",
    "...KBBBBCDDDDDDDEEECBBBBK...", "...KBBBBCDDDEDDDEEECBBBBKs..", "...KBFFBCDDEEEDDGEECBHBBKs..",
    "...KBFFBCDEEEEEDEEECBBBBKs..", "...KBFFBCEEEEEEDDDECBBBBKs..", "...KBFFBCEEEEIIIIJDCBHBBKs..",
    "...KBBBBCEEEEEEDDDDCBBBBKs..", "...KBBBBCEEEEEEDDDDCBBBBKs..", "...KBBBBCCCCCCCCCCCCBBBBKs..",
    "...KBBBBBBBBBBBBBBBBBBBBKs..", "...KKBBBBLLLLBBLLLLBBBBKKs..", "....KBBBBBBBBBBBBBBBBBBKss..",
    "....KKMMMMMMMMMMMMMMMMKKss..", ".....KKKKKKKKKKKKKKKKKKss...", ".....ssssssssssssssssssss...",
    "......ssssssssssssssssss....", "............................", "............................",
    "............................",
  },
}

PadIcons.ribbons = {
  colors = { A = "e43c40", B = "ff8c7c", C = "a82034", D = "b87820", E = "facc48", F = "fff4b8", G = "fffcec",
    H = "4070d8", I = "88b8ff", J = "2848a0", K = "24223a" },
  rows = {
    ".........KKKKKKKKK..........", "........KKAAAKAAAKK.........", "......KKKAAAABAAAAKKK.......",
    ".....KKAABAAABAAACAAKK......", ".....KAAABAAABAAACAAAK......", "....KKAAAABDDDDDCAAAAKK.....",
    "...KKABBAADEFFFEDAACCAKK....", "...KAAAABDFFEGEEEDCAAAAK....", "...KAAAADEFEEGEEEEDAAAAKs...",
    "...KAAAADFGGGGGGGEDAAAAKs...", "...KKBBBDFEGGGGGEEDCCCKKs...", "...KAAAADEEGGGGGEEDAAAAKs...",
    "...KAAAADEEGGGGGEEDAAAAKs...", "...KAAAABDEGEEEGEDCAAAAKs...", "...KKABBAADEEEEEDAACCAKKs...",
    "....KKAAAACDDDDDCAAAAKKss...", "....sKAAACAAACAAACAAAKsss...", ".....KKAACAAACAAACAAHKKs....",
    ".....KHHIAAAACAAAAHJHHK.....", "....KKHIHHAAAKAAAHHHJHKK....", "....KHHIHHHJHKKHHHHHJHHK....",
    "...KKHIHHHHJKKKKHHHHHJHKK...", "...KHHIHHHJHKssKHHHHHJHHK...", "...KHKKKKHJHKssKHHHKKKKHKs..",
    "...KKKssKHHKKs.KKHHKssKKKs..", "....ssssKKHKss..KHKKssssss..", "....sss..KKKss..KKKss..sss..",
    ".........ssss....ssss.......",
  },
}

PadIcons.exit = {
  colors = { A = "cc9c60", B = "96683c", C = "fcdc96", D = "282c4c", E = "e8b460", F = "b8803c", G = "58c068",
    H = "b0f0a8", I = "fff8d2", J = "30884c", K = "24223a", L = "6e4020" },
  rows = {
    "............................", "............................", "....KKKKKKKKKKKKKKKK........",
    "....KAAAAAAAAAAAAAAK........", "....KABBBBBBBBBBBBBKs.......", "....KABBBBBBBBBBBBBKs.......",
    "....KABBCDDDDDDDDBBKs.......", "....KABBCEEDDDDDDBBKs.......", "....KABBCEEEEEDDDBBKK.......",
    "....KABBCEEEEFDDDBBGKK......", "....KABBCEEEEFDDDBBGGKK.....", "....KABBCEEEEFDDDBBGHGKK....",
    "....KABBCEEEEFDGGGGGHGGKK...", "....KABBCEEEEFDGHHHHHGGGKK..", "....KABBCEEEEFDGGGGGGGGGGK..",
    "....KABBCEEIEFDGGGGGGGJGKKs.", "....KABBCEELEFDGJJJJGJGKKss.", "....KABBCEEEEFDDDBBGJGKKsss.",
    "....KABBCEEEEFDDDBBGGKKsss..", "....KABBCEEEEFDDDBBGKKsss...", "....KABBCEEEEFDDDBBKKsss....",
    "....KABBCEEEEFDDDBBKsss.....", "....KABBCEEEEFDDDBBKss......", "....KABBCEEEEFDDDBBKs.......",
    "....KKKKKKKEEFKKKKKKs.......", ".....sssssKKKEKssssss.......", ".....sssssssKKKssssss.......",
    "...........sssss............",
  },
}

PadIcons.mods = {
  colors = { A = "b4d8ff", B = "6098e8", C = "3860b8", D = "ffffff", K = "24223a" },
  rows = {
    "............................", "............................", "............................",
    ".........KKKKK..............", "........KKAAAKK.............", "........KABBBBK.............",
    "........KBBBBBKs............", "........KBBBBBKs............", "...KKKKKKBBBBCKKKKKK........",
    "...KAAAAABBBBBAAAAAK........", "...KABBBBBBBBBBBBBCKs.......", "...KABDDDBBBBBBBBBCKs.......",
    "...KABDBBBBBBBBBBBCKs.......", "...KABBBBBBBBBBBBBCKKKKK....", "...KKKKKBBBBBBBBBBAAAABKK...",
    "....sssKKBBBBBBBBBBBBBBCK...", "....ssssKBBBBBBBBBBBBBBCKs..", ".......KKBBBBBBBBBBBBBBCKs..",
    "...KKKKKBBBBBBBBBBBCCCCKKs..", "...KABBBBBKKKBBBBBCKKKKKss..", "...KABBBBKKsKKBBBBCKssssss..",
    "...KABBBBKsssKBBBBCKsssss...", "...KABBBBKss.KBBBBCKs.......", "...KACCCCKs..KCCCCCKs.......",
    "...KKKKKKKs..KKKKKKKs.......", "....sssssss...sssssss.......", "....sssssss...sssssss.......",
    "............................",
  },
}

PadIcons.card = {
  colors = { A = "faf6e8", B = "ccc4ac", C = "f8c040", D = "ffec96", E = "d8ceb4", F = "a0a4b8", K = "24223a" },
  rows = {
    "............................", "............................", "............................",
    ".....KKKKKKKKKKKKKK.........", ".....KAAAAAAAAAAABKK........", ".....KAAAAAAAAAAABBKK.......",
    ".....KAAAAAAAAAAABBBKK......", ".....KAAAAAAAAAAABBBBKK.....", ".....KAAAAAAACAAABBBBBK.....",
    ".....KAAAAAAADAAAAAAAEKs....", ".....KAAAAAACDCAAAAAAEKs....", ".....KAAAAAACDCAAAAAAEKs....",
    ".....KAACCCCCDCCCCCAAEKs....", ".....KAAAACCDDCCCAAAAEKs....", ".....KAAAAACCCCCAAAAAEKs....",
    ".....KAAAAACCCCCAAAAAEKs....", ".....KAAAAACCCCCAAAAAEKs....", ".....KAAAACCAAACCAAAAEKs....",
    ".....KAAAACAAAAACAAAAEKs....", ".....KAAAAAAAAAAAAAAAEKs....", ".....KAAAAAAAAAAAAAAAEKs....",
    ".....KAAAFFFFFFFFFFAAEKs....", ".....KAAAAAAAAAAAAAAAEKs....", ".....KAEEEEEEEEEEEEEEEKs....",
    ".....KKKKKKKKKKKKKKKKKKs....", "......ssssssssssssssssss....", "......ssssssssssssssssss....",
    "............................",
  },
}

PadIcons.sun = {
  colors = { A = "ffd648", B = "e89028", C = "fff6be" },
  rows = {
    ".....A.....", ".A.......A.", "....BBB....",
    "...BAAAB...", "..BACAAAB..", "A.BAAAAAB.A",
    "..BAAAAAB..", "...BAAAB...", "....BBB....",
    ".A.......A.", ".....A.....",
  },
}

PadIcons.dusk = {
  colors = { A = "ffa848", B = "e06038", C = "ffe296", D = "ffc478", E = "e07860" },
  rows = {
    ".....A.....", "...........", ".A..BBB..A.",
    "...BAAAB...", "..BACAAAB..", "A.BAAAAAB.A",
    "..BAAAAAB..", "DDDDDDDDDDD", "...........",
    "..EEEEEEE..", "...........",
  },
}

PadIcons.moon = {
  colors = { A = "f8ecb0", B = "c8d8ff", C = "fffce0", D = "d0bc78" },
  rows = {
    "...........", "....A......", "..AA....B..",
    "..AA.......", ".AAC.......", ".AAA......B",
    ".ADAA......", "..AAAA.....", "..AAADAAA..",
    "....AAA....", "...........",
  },
}

return PadIcons
