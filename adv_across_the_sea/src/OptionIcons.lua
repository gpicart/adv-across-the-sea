-- The drawings of OPTIONS on the POKéPAD, as those of src/PadIcons.lua: one
-- of 28 by 28 for each tile of the cover, and one of 15 by 15, `small_`, for
-- the bar of the pages.  Drawn for this mod.
local OptionIcons = {}

OptionIcons.speed = {
  colors = { K = "24223a", a = "e4e8f4", b = "a8b0c8", c = "e0a030", d = "ffe08c", e = "805018", f = "f8fafc",
    g = "8890a8", h = "ffc4b0", i = "30364c", j = "d83c34", k = "a86820" },
  rows = {
    "............................", "..........KKKKKKKK..........", "..........KaaaaaaK..........",
    "..........KKbbbbKKs.........", "..........KKbbbbKKs.........", "........KKKccccccKKKKKK.....",
    ".......KKccdddddcccKKbKK....", "......KKcdddddddccccbbbKK...", ".....KKcdddceeeecccccbbbK...",
    "....KKcdddeeffffeeccccbKKs..", "....KcdddefffghhffeccccKss..", "...KKcddeffffihhhjfecccKKs..",
    "...KcddceffffihhjhfeccccK...", "...KcddefffffihjhhhfecccKs..", "...KcddefgfffiihhhhfecccKs..",
    "...KcccefgfffiifffgfecccKs..", "...KccceffffffffffffekkcKs..", "...KcccceffffffffffeckkcKs..",
    "...KKccceffffffffffekkcKKs..", "....KccccefffggfffekkkcKss..", "....KKcccceeffffeekkkcKKss..",
    ".....KKccccceeeeckkkcKKss...", ".....sKKcccckkkkkkkcKKsss...", "......sKKccckkkkkccKKsss....",
    ".......sKKKccccccKKKsss.....", "........ssKKKKKKKKssss......", ".........ssssssssssss.......",
    "...........ssssssss.........",
  },
}

OptionIcons.small_speed = {
  colors = { A = "d89c24", B = "e4786c", C = "fcc0a8", D = "a87824", E = "e4a83c", F = "b48430", G = "c0c0cc",
    H = "303048", I = "fcd8cc", J = "d8c0c0", K = "24223a", L = "c08424", M = "b49c84", N = "a86c18",
    O = "905418", P = "a86018", Q = "b47824", R = "cc9024", a = "cccce4", b = "c0ccd8", c = "cc9c60",
    d = "c0a878", e = "d89c30", f = "fcd884", g = "f0c054", h = "9ca8c0", i = "d8a854", j = "c09048",
    k = "cc9c3c", l = "b4a89c", m = "f0cc6c", n = "b49c6c", o = "d8ccc0", p = "d8cccc", q = "d8c0a8",
    r = "b48454", t = "c09c78", u = "e4b448", v = "784818", w = "f0f0fc", x = "907878", y = "f09c90",
    z = "f0b4b4" },
  rows = {
    ".....KKKKK.....", ".....KabaK.....", "....KKcdcKKKK..", "...KKeffgeKhKK.", "..KKgfijkeelhK.",
    ".KKmfnopqreetK.", ".KumvwwxyzveAK.", ".KgjwwwxBCwDeK.", ".KEFwGwHIJwDeK.", ".KeLMwwwwwMNLK.",
    ".KAeDowGwoOPAK.", ".KKeeDMwMOPLKK.", "..KKeeQONPLKK..", "...KKARLLAKK...", "....KKKKKKK....",
  },
}

OptionIcons.sound = {
  colors = { K = "24223a", a = "6c7498", b = "ffffff", c = "98a4c4", d = "78d880", e = "d4daec", f = "48b060",
    g = "c8d0e4", h = "8c98b8", i = "5c6488" },
  rows = {
    "............................", "............................", "............................",
    ".............KKK............", "............KKaK............", "...........KKbaKs...KKK.....",
    "..........KKbcaKs..KKdKK....", ".........KKbecaKs..KdddKK...", "........KKbeecaKKKKKKdddK...",
    "...KKKKKKbeeecaKKfKKKKddKs..", "...KggggbeeeecaKKffKsKddKK..", "...KhhhheeeeecaKKffKKKKddK..",
    "...KhhhheeeeecaKKKffK.KddKs.", "...KhhhheeeeecaKsKffKsKddKs.", "...KhhhheeeeecaKsKffKsKddKs.",
    "...KhhhheeeeecaKKKffKsKddKs.", "...KhhhheeeeecaKKffKKKKddKs.", "...KiiiiceeeecaKKffKsKddKKs.",
    "...KKKKKKceeecaKKfKKKKddKss.", "....ssssKKceecaKKKKKKdddKss.", "....sssssKKcecaKsssKdddKKs..",
    ".........sKKccaKsssKKdKKss..", "..........sKKcaKs...KKKsss..", "...........sKKaKs...sssss...",
    "............sKKKs....sss....", ".............ssss...........", "..............sss...........",
    "............................",
  },
}

OptionIcons.small_sound = {
  colors = { K = "24223a", a = "6c6c90", b = "ccccd8", c = "6ccc78", d = "f0f0f0", e = "b4b4d8", f = "78d878",
    g = "c0ccd8", h = "d8e4f0", i = "e4e4f0", j = "ccd8e4", k = "3ca854", l = "8490b4", m = "a8b4cc",
    n = "48a860", o = "546084", p = "78789c", q = "909cc0" },
  rows = {
    "......KKK......", ".....KKaK.KKK..", "....KKbaK.KcKK.", "KKKKKdeaKKKcfKK", "KgghijeaKkKKfcK",
    "KllmjjeaKnKKKfK", "KllmjjeaKknKKfK", "KllmjjeaKknKKfK", "KllmjjeaKnKKKfK", "KoopejeaKkKKfcK",
    "KKKKKmeaKKKcfKK", "....KKqaK.KcKK.", ".....KKaK.KKK..", "......KKK......", "...............",
  },
}

OptionIcons.screen = {
  colors = { K = "24223a", a = "5c6488", b = "a8b4d4", c = "8c98bc", d = "80ccf4", e = "ffe060", f = "ffffff",
    g = "88a0b8", h = "68c068", i = "98dc80", j = "e8d090", k = "f86050", l = "78f078", m = "7480a4",
    n = "d0d8ec", o = "a0accc" },
  rows = {
    "............................", "............................", "............................",
    "...KKKKKKKKKKKKKKKKKKKKKK...", "..KKabbbbbbbbbbbbbbbbbbaKK..", "..KaaaaaaaaaaaaaaaaaaaaaaK..",
    "..KcaddddddddddddddddddaaKs.", "..KcaddddddddddddeeddddaaKs.", "..KcadddddfdddddeeeedddaaKs.",
    "..KcaddddfffddddeeeedddaaKs.", "..KcadddfffffddddeeddddaaKs.", "..KcadgggggggggddddddddaaKs.",
    "..KcaggggggggggghhhhhhhaaKs.", "..KcaiiiiiiiiiiiiiiiiiiaaKs.", "..KcahhhhhhhjjjjhhhhhhhaaKs.",
    "..KcahhhhhhhjjjjhhhhhhhaaKs.", "..KcahhhhhhhjjjjhhhhhhhaaKs.", "..KcaaaaaaaaaaaaaaaaaaaaaKs.",
    "..KaaaaaaaaaaaaaaaaakalaaKs.", "..KKaaaaaaaaaaaaaaaaaaaaKKs.", "...KKKKKKKKmmmmmmKKKKKKKKss.",
    "...sssKKKKKmmmmmmKKKKKsssss.", "....ssKnnnnnnnnnnnnnnKssss..", "......KooooooooooooooKs.....",
    "......KKKKKKKKKKKKKKKKs.....", ".......ssssssssssssssss.....", ".......ssssssssssssssss.....",
    "............................",
  },
}

OptionIcons.small_screen = {
  colors = { K = "24223a", a = "546084", b = "7884a8", c = "6c789c", d = "78ccf0", e = "c0e4f0", f = "9ccccc",
    g = "fcd860", h = "d8d884", i = "d8f0fc", j = "fcfcfc", k = "849cb4", l = "90b49c", m = "84c084",
    n = "78cc6c", o = "60c060", p = "a8c078", q = "e4cc90", r = "606c90", t = "786078", u = "60a878",
    v = "b4c0d8" },
  rows = {
    "KKKKKKKKKKKKKKK", "KabbbbbbbbbbbaK", "KcdddddddddddaK", "KcdddeddfghddaK", "KcddijidfghddaK",
    "KcdkkkkkdddddaK", "KcllllllmnnnnaK", "KcoooopqpooooaK", "KcoooopqpooooaK", "KraaaaaaaaatuaK",
    "KKaaaarrraaaaKK", ".KKKKKcccKKKKK.", "..KvvvvvvvvvK..", "..KKKKKKKKKKK..", "...............",
  },
}

OptionIcons.buttons = {
  colors = { K = "24223a", a = "a8b0c8", b = "7864c8", c = "b8a8f4", d = "6c6c90", e = "30304c", f = "3c3070",
    g = "ffc4b8", h = "f86058", i = "b8e8c8", j = "fff0b8", k = "f8c848", l = "4c3c94" },
  rows = {
    "............................", "............................", "............................",
    "............................", "............................", "....KKKKKKK......KKKKKKK....",
    "....KaaaaaK......KaaaaaK....", "....KaaaaaKKKKKKKKaaaaaKs...", "....KKbccccccccccccccbKKs...",
    "...KKcccbbbbbbbbbbbbcccKK...", "..KKbbbbbbbbbbbbbbbbbbbbKK..", "..KbbbbdebbbffffbbbbghbbbK..",
    "..KbbbbeebbbfiifbbbbhhbbbKs.", "..KbbdeeeeebfiifbbbbbbbbbKs.", "..KbbeeeeeebfiifbjkbbbbbbKs.",
    "..KbbbbeebbbffffbkkbbbbbbKs.", "..KbbbbeebbbbbbbbbbbbbbbbKs.", "..KbbbbbbbbbbbbbbbbbbbbbbKs.",
    "..KKbbbbbbbbffbffbbbbbbbKKs.", "...KKllllbbbbbbbbbbllllKKss.", "...sKKbbllllllllllllbbKKsss.",
    "....sKKKKKKKKKKKKKKKKKKsss..", ".....ssssssssssssssssssss...", "......ssssssssssssssssss....",
    "............................", "............................", "............................",
    "............................",
  },
}

OptionIcons.small_buttons = {
  colors = { K = "24223a", a = "a8a8c0", b = "9084d8", c = "b4a8f0", d = "7860c0", e = "605490", f = "544884",
    g = "54489c", h = "78849c", i = "f0786c", j = "6c6c90", k = "303048", l = "b4e4c0", m = "3c3c60",
    n = "fcd878", o = "b49084", p = "6054a8", q = "6c60c0", r = "3c306c", t = "483090", u = "6048a8",
    v = "543c9c" },
  rows = {
    "...............", "...............", ".KKKKK...KKKKK.", ".KaaaKKKKKaaaK.", ".KKbcccccccbKK.",
    "KKbbdddddddbbKK", "KddefdghgddiddK", "KdjkkkglgdddddK", "KdfmmfghgnodddK", "KddppdddddddddK",
    "KqddddggrddddqK", "KKtuvuuuuuvutKK", ".KKKKKKKKKKKKK.", "...............", "...............",
  },
}

OptionIcons.battle = {
  colors = { K = "24223a", a = "ffffff", b = "f8fcff", c = "c4d0e4", d = "8c9cbc", e = "b07820", f = "ffe898",
    g = "f0b840", h = "a05038", i = "70302c" },
  rows = {
    "............................", "............................", "...KKK................KKK...",
    "...KaKKK............KKKaK...", "...KabcKK..........KKcbaKs..", "...KKdbcKK........KKcbdKKs..",
    "....KKdbcKK......KKcbdKKss..", "....sKKdbcKK....KKcbdKKsss..", ".....sKKdbcKK..KKcbdKKsss...",
    "......sKKdbcKKKKcbdKKsss....", ".......sKKdbcKKcbdKKsss.....", "........sKKdbccbdKKsss......",
    ".........sKKdbcdKKsss.......", "......KKKKKKcdbcKKKKKK......", "......KefKKcbddbcKKfeK......",
    "......KKegcbdKKdbcgeKKs.....", ".......KKegdKKKKdgeKKss.....", ".......KKKegKKKKgeKKKss.....",
    "......KKhiKegKKgeKihKK......", ".....KKhiKKKeKKeKKKihKK.....", "....KKhiKKsKKKKKKsKKihKK....",
    "...KKhiKKssssssssssKKihKK...", "...KggKKsss.ssssss.sKKggK...", "...KggKsss..........sKggKs..",
    "...KKKKss............KKKKs..", "....ssss..............ssss..", "....ssss..............ssss..",
    "............................",
  },
}

OptionIcons.small_battle = {
  colors = { K = "24223a", a = "fcfcfc", b = "c0ccd8", c = "8490b4", d = "f0fcfc", e = "ccd8e4", f = "d8e4f0",
    g = "a8b4cc", h = "c09c3c", i = "d8c090", j = "c08424", k = "b4a878", l = "9c4830", m = "6c2424",
    n = "a87818", o = "e4b43c", p = "783024", q = "6c3024", r = "f0b43c" },
  rows = {
    "KKKK......KKKK.", "KabKK....KKbaK.", "KcdbK....KbdcK.", "KKceKK..KKecKK.", ".KKcfKKKKfcKK..",
    "..KKgfKKfgKK...", "...KKcebcKK....", "..KKKKgfKKKK...", "..KhifggfihK...", "..KKjkKKkjKK...",
    ".KKlmnoonmlKK..", "KKlpKKKKKKplKK.", "KlqKK....KKqlK.", "KrKK......KKrK.", "KKK........KKK.",
  },
}

OptionIcons.challenge = {
  colors = { K = "24223a", a = "fff0a8", b = "c88420", c = "d89828", d = "f0b838", e = "a86c1c", f = "ffe88c",
    g = "e04840", h = "ffb0a0", i = "a87850", j = "6c4830", k = "f0d080" },
  rows = {
    "............................", "............................", "......KKKKKKKKKKKKKKKK......",
    "......KaaaaaaaaaaaaaaK......", ".....KKbbbbbbbbbbbbbbKK.....", "...KKKcddddddddddddddeKKK...",
    "...KcccddfffdggddbbddeeeK...", "..KKccKddfffggggdbbddKeeKK..", "..KccKKKdfffghggdbbdKKKeeK..",
    "..KccKsKdffggggggbddKsKeeKs.", "..KccKKKdfffggggbbddKKKeeKs.", "..KKccKKdfffggggbbddKKeeKKs.",
    "...KccccddffdggdbbddeeeeKss.", "...KKKccKddfdddbbddeeeKKKss.", "....sKKKKKdddddbbdKKKKKsss..",
    "....sssssKdddddbddKsssssss..", "......sssKKddddddKKsssss....", "..........KKfcccKKss........",
    "..........sKfcccKsss........", "........KKKKfcccKKKK........", "......KKKddddddddddKKK......",
    "......KiiiiiiiiiiiiiiK......", "......KjjjjkkkkkkjjjjKs.....", "......KjjjjkkkkkkjjjjKs.....",
    "......KjjjjjjjjjjjjjjKs.....", "......KKKKKKKKKKKKKKKKs.....", ".......ssssssssssssssss.....",
    ".......ssssssssssssssss.....",
  },
}

OptionIcons.small_challenge = {
  colors = { A = "b4843c", B = "cc903c", C = "603c24", D = "6c4830", E = "f0cc78", F = "a88454", K = "24223a",
    a = "d8b460", b = "e4b460", c = "e4a830", d = "f0b430", e = "cc9024", f = "d89024", g = "f0cc60",
    h = "fce484", i = "f0b460", j = "d8483c", k = "e49c30", l = "c08418", m = "d89c24", n = "cc9c24",
    o = "a86c18", p = "9c6018", q = "e46c48", r = "e46054", t = "e4603c", u = "f09060", v = "cc6030",
    w = "f0c048", x = "d87824", y = "c09024", z = "e4b430" },
  rows = {
    "..KKKKKKKKKKK..", "..KabbbbbbbaK..", "KKKcdddddddeKKK", "KefcghijklmnopK", "KfKKghqrtlcKKoK",
    "KfKKghujvldKKoK", "KefewhijxldpopK", "KKKeKdwdldypKKK", "..KKKzddczKKK..", "....KKhfeKK....",
    "...KKKhfeKKK...", "..KKABBBBBAKK..", "..KCDDEEEDDCK..", "..KCDDFFFDDCK..", "..KKKKKKKKKKK..",
  },
}

OptionIcons.dex = {
  colors = { K = "24223a", a = "b02428", b = "de3834", c = "f87868", d = "f8f8f8", e = "58b0f0", f = "f8d848",
    g = "70d870", h = "ffffff", i = "60282c", j = "c8e8d0", k = "588870" },
  rows = {
    "............................", "............................", "............................",
    "......KKKKKKKKKKKKKKK.......", "......KaaabbbbbbbbbbKK......", "......KaaaccccccccccbK......",
    "......KaaabbddbbbbbbbKs.....", "......KaaabdeedbbfbgbKs.....", "......KaaadeheedbbbbbKs.....",
    "......KaaadeeeedbbbbbKs.....", "......KaaabdeedbbbbbbKs.....", "......KaaabbddbbbbbbbKs.....",
    "......KaaabbbbbbbbbbbKs.....", "......KaaabbbbbbbbbbbKs.....", "......KaaabiiiiiiiibbKs.....",
    "......KaaabijjjjjjibbKs.....", "......KaaabijkkkkjibbKs.....", "......KaaabijjjjjjibbKs.....",
    "......KaaabijkkkjjibbKs.....", "......KaaabijjjjjjibbKs.....", "......KaaabiiiiiiiibbKs.....",
    "......KaaabbbbbbbbbbbKs.....", "......KaaabbbbbbbbbbbKs.....", "......KaaabbbbbbbbbbKKs.....",
    "......KKKKKKKKKKKKKKKss.....", ".......ssssssssssssssss.....", ".......sssssssssssssss......",
    "............................",
  },
}

OptionIcons.small_dex = {
  colors = { K = "24223a", a = "a82424", b = "e45448", c = "e4483c", d = "d83030", e = "f0f0f0", f = "e49090",
    g = "c0b4c0", h = "a8d8f0", i = "78c0f0", j = "e46030", k = "c0603c", l = "a8ccf0", m = "54a8f0",
    n = "e46060", o = "b43030", p = "9c3030", q = "c0e4cc", r = "602424", t = "90b49c", u = "a8ccb4",
    v = "54846c", w = "908478" },
  rows = {
    "..KKKKKKKKKKK..", "..KaabbbbbbcK..", "..KaadefddddK..", "..KaaghifjdkK..", "..KaalmmedddK..",
    "..KaanlgddddK..", "..KaadddddddK..", "..KaaopppppdK..", "..KaapqqqqrdK..", "..KaapqtturdK..",
    "..KaapqvvqrdK..", "..KaapwwwwrdK..", "..KaadddddddK..", "..KaadddddddK..", "..KKKKKKKKKKK..",
  },
}

OptionIcons.moves = {
  colors = { K = "24223a", a = "e8b840", b = "f8d870", c = "c08c28", d = "fff4b0", e = "d0a030", f = "906020",
    g = "f8f8ff", h = "484c68" },
  rows = {
    "............................", "............................", "..........KKKKKKKK..........",
    "........KKKaaaaaaKKK........", "......KKKaabbbbbbaaKKK......", ".....KKaabbaaaaacbbaaKK.....",
    "....KKaabddeeeeeeccbaaKK....", "....KaabddeaaaaaceccbaaK....", "...KKabdeeddaaaccceecbaKK...",
    "...KabddedddffffccceccbaK...", "..KKabdedddfggggfcccecbaKK..", "..KabaedddfggggggfccaeabaK..",
    "..KabaeaafggghhgggfaaeabaKs.", "..KabaeaafgghhhhggfaaeabaKs.", "..KabaeaafgghhhhggfaaeabaKs.",
    "..KabaeaafggghhgggfaaeabaKs.", "..KabaeaccfggggggfdddeabaKs.", "..KKabcecccfggggfdddedbaKKs.",
    "...KabccecccffffdddeddbaKss.", "...KKabceeccaaaaddeedbaKKss.", "....KaabccecaaaadeddbaaKss..",
    "....KKaabcceeeeeeddbaaKKss..", ".....KKaabbaaaaaabbaaKKss...", ".....sKKKaabbbbbbaaKKKsss...",
    "......ssKKKaaaaaaKKKssss....", ".......sssKKKKKKKKsssss.....", ".........ssssssssssss.......",
    "...........ssssssss.........",
  },
}

OptionIcons.small_moves = {
  colors = { K = "24223a", a = "e4b43c", b = "f0c054", c = "f0d86c", d = "cc9c30", e = "e4c048", f = "fce49c",
    g = "e4c06c", h = "d8a830", i = "c09024", j = "d8b448", k = "fcf0a8", l = "d8c06c", m = "b48430",
    n = "b47824", o = "c08424", p = "cc9024", q = "c0a890", r = "f0f0fc", t = "d8b454", u = "9c9cb4",
    v = "b48424", w = "484860" },
  rows = {
    "....KKKKKKK....", "..KKKabbbaKKK..", ".KKabcaadcbaKK.", ".KaefghhdideaK.", "KKbfjklmnopdbKK",
    "KacgkkqrqooicaK", "KbatlqrurqvhabK", "KbahmruwurmhabK", "KbahvqrurqltabK", "KaciooqrqkkgcaK",
    "KKbdpovmlkjfbKK", ".KaedidhtgfeaK.", ".KKabcaaacbaKK.", "..KKKabbbaKKK..", "....KKKKKKK....",
  },
}

OptionIcons.day = {
  colors = { K = "24223a", a = "78c8f8", b = "ffb030", c = "f8f4e0", d = "30387c", e = "ffd848", f = "fff8c0",
    g = "ffffff", h = "f8ecb0", i = "a8b8f0" },
  rows = {
    "............................", "............................", "..........KKKKKKKK..........",
    "........KKKaaaaaaKKK........", "......KKKaaaaaaaaaaKKKKKK...", ".....KKaabbaaaaaaaaaaKKcK...",
    "....KKaaaaaaabaaaaaaadcKKs..", "....KaaaaeeaaaaaaaaadcdKss..", "...KKaaafeeeaaaaaaadcddKKs..",
    "...KabaeeeeeeabaaadcddddK...", "..KKabaeeeeeeaaaadcdddddKK..", "..KaaaaaeeeeaaaadcdddddddK..",
    "..KaaaaaaeeaaaadcddgdddddKs.", "..KaaabaaaaaaadcdddhdddddKs.", "..KaaaaaaaaaadcddddhhddddKs.",
    "..KaaaaaaaaadcdddddhhhgddKs.", "..KaaaaaaaadcdddddhhhhdddKs.", "..KKaaaaaadcdddddhhhhhddKKs.",
    "...KaaaaadcdddhhhhhhhhddKss.", "...KKaaadcdddddhhhhhhddKKss.", "....KaadcdddddidhhhhdddKss..",
    "....KKdcddddddddddddddKKss..", "....KKcdddddgddddddddKKss...", "....KcKKKddddddddgdKKKsss...",
    "....KKKsKKKddddddKKKssss....", ".....sssssKKKKKKKKsssss.....", ".....sss.ssssssssssss.......",
    "...........ssssssss.........",
  },
}

OptionIcons.small_day = {
  colors = { K = "24223a", a = "6cc0f0", b = "78c0f0", c = "b4b490", d = "fca830", e = "f0f0d8", f = "90cccc",
    g = "b4cc9c", h = "90c0c0", i = "6c84b4", j = "9090a8", k = "fcd860", l = "fcd848", m = "d8cc6c",
    n = "606090", o = "303078", p = "243078", q = "60609c", r = "909090", t = "606084", u = "c0b49c",
    v = "f0e4a8", w = "909cb4", x = "485490", y = "fcfcfc" },
  rows = {
    "....KKKKKKK....", "..KKKabbbaKKKKK", ".KKacdbbbbbaKeK", ".KabfgbhbbbijKK", "KKcfklmhbbinoKK",
    "KadglllbbojoopK", "KbbbmlfbijqoooK", "KbbhbbbinortooK", "KbbbbbinoouvwoK", "KabbbojoovvvopK",
    "KKbbijotvvvuoKK", ".KainooxtrropK.", ".KKjoowoooopKK.", ".KeKKpoooyKKK..", ".KKKKKKKKKK....",
  },
}

OptionIcons.mods = {
  colors = { K = "24223a", a = "b4d8ff", b = "6098e8", c = "3860b8", d = "ffffff" },
  rows = {
    "............................", "............................", "............................",
    ".........KKKKK..............", "........KKaaaKK.............", "........KabbbbK.............",
    "........KbbbbbKs............", "........KbbbbbKs............", "...KKKKKKbbbbcKKKKKK........",
    "...KaaaaabbbbbaaaaaK........", "...KabbbbbbbbbbbbbcKs.......", "...KabdddbbbbbbbbbcKs.......",
    "...KabdbbbbbbbbbbbcKs.......", "...KabbbbbbbbbbbbbcKKKKK....", "...KKKKKbbbbbbbbbbaaaabKK...",
    "....sssKKbbbbbbbbbbbbbbcK...", "....ssssKbbbbbbbbbbbbbbcKs..", ".......KKbbbbbbbbbbbbbbcKs..",
    "...KKKKKbbbbbbbbbbbccccKKs..", "...KabbbbbKKKbbbbbcKKKKKss..", "...KabbbbKKsKKbbbbcKssssss..",
    "...KabbbbKsssKbbbbcKsssss...", "...KabbbbKss.KbbbbcKs.......", "...KaccccKs..KcccccKs.......",
    "...KKKKKKKs..KKKKKKKs.......", "....sssssss...sssssss.......", "....sssssss...sssssss.......",
    "............................",
  },
}

OptionIcons.small_mods = {
  colors = { K = "24223a", a = "a8ccfc", b = "84b4f0", c = "6090e4", d = "5490e4", e = "4878cc", f = "b4d8fc",
    g = "a8ccf0", h = "3060b4", i = "fcfcfc", j = "6c9cd8", k = "3054b4", l = "78a8e4" },
  rows = {
    "...KKKKK.......", "...KabbKK......", "...KcccdK......", "KKKKccceKKKK...", "KfffcccbfffK...",
    "KbggcccccchK...", "KbiccccccchKKK.", "KbddccccccjaaKK", "KKKKccccccccceK", "..KKccccccccceK",
    "KKKdccccccchhkK", "KbccdKKdcchKKKK", "KbccKKKdcchK...", "KleeK.KeeehK...", "KKKKK.KKKKKK...",
  },
}

return OptionIcons
