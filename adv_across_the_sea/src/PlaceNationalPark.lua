-- The National Park, a clearing with a fountain between Routes 35 and 36.
return {
  id = "JO_NATIONAL_PARK",
  mapType = 3, -- a road
  song = "MUS_RG_VIRIDIAN_FOREST",
  border = "t",
  grid = [[
    tttttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttt,HHHHHHHHHHHHHHHtttttttttttttttttttt
    tttttttttttt,HlllllllllllllHtttttttttttttttttttt
    tttttttttt,HHHlllllllllllllHHH,,tttttttttttttttt
    ttttttttttHHlllllllllllllllllHH,tttttttttttttttt
    ttttttttHHHllgggggggggggggggllHHH,tttttttttttttt
    ttttttttHlllggggggggggggggggglllH,tttttttttttttt
    tttttt,HHllgggggggggggggggggggllHH,,tttttttttttt
    ttttttHHllgggggggggggggggggggggllHH,tttttttttttt
    tttt,HHllgggggggggggggggggggggggllHH,,tttttttttt
    ttttHHllgggggggggglllllggggggggggllHH,tttttttttt
    tt,,HllgggggggggglllllllggggggggggllH,tttttttttt
    tt,HHlggggggggglllllllllllggggggggglHHtttttttttt
    tt,HllgggggggglllooooooolllggggggggllHtttttttttt
    tt,HllgggggggllllooooooollllgggggggllHtttttttttt
    tt,HllgggggglllooooooooooolllggggggllH,,,,tttttt
    tt,HllgggggglllooooooooooolllggggggllHHHH,tttttt
    tt,HlllllllllooooooooooooooollllllllllllH,tttttt
    tt,HlllllllllooooooooooooooollllllllllllH,tttttt
    tt,HlllllllllooooooooooooooollllllllllllH,tttttt
    tt,HllgggggglllooooooooooolllggggggllHHHH,tttttt
    tt,HllgggggglllooooooooooolllggggggllHtttttttttt
    tt,HllgggggggllllooooooollllgggggggllHtttttttttt
    tt,HHlgggggggglllooooooolllgggggggglHHtttttttttt
    tt,,HlggggggggglllllllllllggggggggglH,tttttttttt
    ttttHHlgggggggggglllllllgggggggggglHH,tttttttttt
    tttt,HllgggggggggggggggggggggggggllH,,tttttttttt
    tttt,HHllgggggggggggggggggggggggllHHtttttttttttt
    tttt,,HHllgggggggggggggggggggggllHH,tttttttttttt
    tttttt,HHllgggggggggggggggggggllHHtttttttttttttt
    tttttt,,HHllgggggggggggggggggllHH,tttttttttttttt
    tttttttt,HHllgggggggggggggggllHHtttttttttttttttt
    tttttttt,,HHlllllllllllllllllHH,tttttttttttttttt
    tttttttttt,HHlllllllllllllllHHtttttttttttttttttt
    tttttttttt,,HHHHHHlllllHHHHHH,tttttttttttttttttt
    tttttttttttttttt,HlllllHtttttttttttttttttttttttt
    tttttttttttttttt,HlllllHtttttttttttttttttttttttt
    tttttttttttttttt,HlllllHtttttttttttttttttttttttt
    tttttttttttttttt,HlllllHtttttttttttttttttttttttt
    tttttt,HHHHHHHHHHHlllllHHHHHHHHHHHtttttttttttttt
    tttttt,HlllllllllllllllllllllllllHtttttttttttttt
    tttttt,HlllllllllllllllllllllllllHtttttttttttttt
    tttttt,HlllllllllllllllllllllllllHtttttttttttttt
    tttttt,HlllllllllllllllllllllllllHtttttttttttttt
    tttttt,HlllllllllllllllffffffffllHtttttttttttttt
    tttttt,HlllllllllllllllffffffffllHtttttttttttttt
    tttttt,HlllllllllllllllllllllllllHtttttttttttttt
    tttttt,HlllllllllllllllllllllllllHtttttttttttttt
    tttttt,HHlllllllHHHHHHHHHHHHHHHHHHtttttttttttttt
    ttttttttHHHHHHHHH,tttttttttttttttttttttttttttttt
    tttttttt,,,,,,,,,,tttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttttt
  ]],
  things = {
    { "gateBehind", 9, 57 }, { "parkGateLight", 10, 49 }, { "parkGate", 39, 20 }, { "fountain", 19, 20 },
    { "bench", 9, 42 }, { "bench", 12, 42 }, { "bench", 24, 42 }, { "bench", 27, 42 },
    { "parkSign", 14, 46 }, { "parkSign", 25, 33 },
  },
  doors = {
    { 11, 49, "down", to = "JO_NATIONAL_PARK_GATE", at = 2 },
    { 39, 19, "right", to = "JO_ROUTE_36_GATE", at = 1 },
    { 12, 49, "down", to = "JO_NATIONAL_PARK_GATE", at = 2, aside = true },
  },
  people = {
    { "OBJ_EVENT_GFX_WOMAN_2", 16, 44, "down", name = "teacher", talk = {
      { "ifSet", "SOOTHE_BELL_GIVEN", yes = {
        { "say", "Let one of your POKéMON wear that\nBELL. It'll grow fond of you sooner." },
      }, no = {
        { "say", "Silence, please!\\p…Oh, sorry. I'm a teacher even on my\ndays off.\\p"
          .. "Look how well you treat your POKéMON.\nThis is for you." },
        { "item", "ITEM_SOOTHE_BELL" },
        { "set", "SOOTHE_BELL_GIVEN" },
      } },
    } },
    { "OBJ_EVENT_GFX_YOUNGSTER", 23, 28, "left", name = "jack", trainer = "jack", sight = 3, talk = {
      { "say", "There's so much to learn!\\pFor example, a traded POKéMON grows\nfaster than the others." },
    } },
    { "OBJ_EVENT_GFX_LASS", 8, 17, "down", name = "krise", trainer = "krise", sight = 2, talk = {
      { "say", "I thought you were looking at me\nbecause I'm cute!" },
    } },
    { "OBJ_EVENT_GFX_GENTLEMAN", 16, 4, "right", name = "william", trainer = "william", sight = 4, talk = {
      { "say", "I lost the battle, but for being\nlovely nobody beats mine." },
    } },
    { "OBJ_EVENT_GFX_BEAUTY", 21, 4, "left", name = "beverly", trainer = "beverly", sight = 3, talk = {
      { "say", "A friend of mine has a MARILL.\\pI'd love to have one that round!" },
    } },
    { "OBJ_EVENT_GFX_MAN", 19, 36, "down", name = "leo", trainer = "leofay", sight = 3, talk = {
      { "say", "LEO: I wanted to show her how well I\nbattle. Well, she saw it." },
    } },
    { "OBJ_EVENT_GFX_BEAUTY", 20, 36, "down", name = "fay", trainer = "leofay", sight = 3, talk = {
      { "say", "FAY: He was so nervous that he forgot\nwhich POKéMON was his!" },
    } },
    { "OBJ_EVENT_GFX_LITTLE_BOY", 9, 44, "right", name = "boy", talk = {
      { "say", "We're playing with cards of POKéMON.\nWhoever wins keeps the other's card!" },
    } },
    { "OBJ_EVENT_GFX_YOUNGSTER", 10, 44, "left", name = "player", talk = {
      { "say", "I've got one that shines. No, you\ncan't touch it!" },
    } },
    { "OBJ_EVENT_GFX_WOMAN_3", 26, 43, "right", name = "walker", talk = {
      { "say", "I come for a walk every day, but I\nnever step on the grass.\\p"
        .. "There's always a TRAINER in there who\nwants to battle." },
    } },
    { "OBJ_EVENT_GFX_MEOWTH", 27, 43, "left", talk = { { "say", "MEOWTH: Fsshaa!" } } },
    { "OBJ_EVENT_GFX_ITEM_BALL", 8, 47, "down", name = "ball1", hidden = "PARK_HEAL", found = "ITEM_PARALYZE_HEAL" },
    { "OBJ_EVENT_GFX_ITEM_BALL", 31, 12, "down", name = "ball2", hidden = "PARK_DIG", found = "ITEM_TM28" },
  },
  buried = { { 30, 48, "ITEM_FULL_HEAL", hidden = "PARK_HIDDEN_HEAL" } },
  signs = {
    { 14, 46, "A SQUARE TO REST\nNATIONAL PARK" },
    { 25, 33, "There's a notice here…\\pBattles only on the grass, please.\nTHE WARDEN" },
  },
  scenes = {},
}
