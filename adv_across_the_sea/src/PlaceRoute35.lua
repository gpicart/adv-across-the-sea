-- Route 35, from Goldenrod City to the National Park, around a pond.  Behind
-- the tree to CUT, a narrow way goes up to Route 36.
return {
  id = "JO_ROUTE_35",
  mapType = 3, -- a road
  song = "MUS_RG_ROUTE24",
  border = "t",
  grid = [[
    ttttttttttttttttttb,tttt
    ttttttttttttttttttb,tttt
    tt,,,,,,,,ttttttttb,tttt
    tt,,,,,,,,tttttttt,,tttt
    tt,,,,,,,,tttttttt,btttt
    tt,,,,,,,,tttttttt,btttt
    ttf,,,,,,,tttttttt,btttt
    ttb,,,,,,btttttttt,,tttt
    tt,,....ffttttttttb,tttt
    tt,i....f,tttttttt,,tttt
    tt,,....,,ggggggggggtttt
    tt,,....,,ggggggggggtttt
    ttFF....FFttttttttggtttt
    tt,]....[,ttttttttggtttt
    tt,]....[,ttttttttggtttt
    tt,]....[,ttttttttggtttt
    tt,]....[,ttttttttggtttt
    tt,]....[,ttttttttggtttt
    tt,]....[.......ttggtttt
    tt,]....[.......ttggtttt
    tt,]....FFFFFFF.ttggtttt
    tt,]..........].ttggtttt
    tt,]..........].ttggtttt
    tt,]..........].ttggtttt
    tt,]..........].ttggtttt
    tt,FFFFFFF....].ttggtttt
    ttf,oooooo....].ttggtttt
    tt,,oooooo....].ttggtttt
    ttttoooooo....].,,f,tttt
    ttttoooooo....].,,,ftttt
    ttttoooooo....].fftttttt
    ttttoooooo....].,,tttttt
    ttttoooooo....].tttttttt
    ttttoooooo...i].tttttttt
    ttFFFFFFFF....FFFFFFFFtt
    ttxxxxxxxx....xxxxxxxxtt
    tttttttt,,,,,,,,tttttttt
    tttttttt,,,,,,,,tttttttt
    tttttttt,,,,,,,,tttttttt
    tttttttt,,,,,,,,tttttttt
    tttttttt,,,,,,,,tttttttt
    tttttttt,,,,,,,,tttttttt
    tttttttt,,,,,,,,tttttttt
    tttttttt,,,,,,,,tttttttt
  ]],
  connections = { { map = "JO_ROUTE_36", dir = "north", offset = 2 } },
  things = {
    { "gate", 3, 7 }, { "gateLight", 4, 8 }, { "gateBehind", 9, 43 }, { "gateLightBehind", 10, 35 },
  },
  doors = {
    { 11, 35, "down", to = "JO_ROUTE_35_GATE", at = 2 },
    { 5, 7, "opening", to = "JO_NATIONAL_PARK_GATE", at = 1 },
    { 12, 35, "down", to = "JO_ROUTE_35_GATE", at = 2, aside = true },
    { 6, 7, "opening", to = "JO_NATIONAL_PARK_GATE", at = 1, aside = true },
  },
  people = {
    { "OBJ_EVENT_GFX_CUT_TREE", 19, 8, "down", name = "cut1" },
    { "OBJ_EVENT_GFX_CAMPER", 6, 21, "right", name = "ivan", trainer = "ivan", sight = 3, talk = {
      { "say", "The music on the radio changes the\nmood of wild POKéMON. Try it!" },
    } },
    { "OBJ_EVENT_GFX_CAMPER", 10, 22, "down", name = "elliot", trainer = "elliot", sight = 3, talk = {
      { "say", "And in front of my girlfriend, too!\nHow am I going to look at her now?" },
    } },
    { "OBJ_EVENT_GFX_PICNICKER", 9, 22, "down", name = "brooke", trainer = "brooke", sight = 3, talk = {
      { "say", "I'd rather trust my POKéMON than my\nboyfriend, really." },
    } },
    { "OBJ_EVENT_GFX_PICNICKER", 12, 28, "left", name = "kim", trainer = "kim", sight = 3, talk = {
      { "say", "I collect GYM BADGES. They're so\npretty when they shine!" },
    } },
    { "OBJ_EVENT_GFX_YOUNGSTER", 16, 30, "right", name = "bryan", trainer = "bryan", sight = 3, talk = {
      { "say", "Some POKéMON are too fast to catch.\nKURT makes a BALL for those." },
    } },
    { "OBJ_EVENT_GFX_ROCKER", 7, 12, "left", name = "irwin", trainer = "irwin", sight = 3, talk = {
      { "say", "I wanted to leave you speechless, and\nit was you who did that to me!" },
    } },
    { "OBJ_EVENT_GFX_BUG_CATCHER", 18, 9, "up", name = "arnie", trainer = "arnie", sight = 1, talk = {
      { "say", "Look at all those YANMA!\\pI can't even move, they're so\nbeautiful…" },
    } },
    { "OBJ_EVENT_GFX_FAT_MAN", 4, 12, "left", name = "walt", trainer = "walt", sight = 3, talk = {
      { "say", "There's a march they play on the\nradio that brings POKéMON out." },
    } },
    { "OBJ_EVENT_GFX_POLICEMAN", 8, 8, "left", name = "officer", talk = {
      { "say", "I watch over the road when it gets\ndark.\\p"
        .. "Night has its charm, but don't stay\nup too late, all right?" },
    } },
    { "fruitTree", 3, 27, "down", talk = { { "fruit", "TREE_ROUTE_35", "ITEM_LEPPA_BERRY" } } },
    { "OBJ_EVENT_GFX_ITEM_BALL", 15, 18, "down", hidden = "ROUTE_35_BALL", found = "ITEM_NEST_BALL" },
  },
  signs = {
    { 3, 9, "NATIONAL PARK through the gate" },
    { 13, 33, "ROUTE 35\nGOLDENROD CITY - NATIONAL PARK" },
  },
  scenes = {},
}
