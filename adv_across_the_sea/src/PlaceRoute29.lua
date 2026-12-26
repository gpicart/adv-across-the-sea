-- Route 29, between New Bark Town and Cherrygrove City.  To the west the way
-- is the low one, through the tall grass; back to the east there is a long
-- ledge to jump down from, and no grass at all.
return {
  id = "JO_ROUTE_29",
  mapType = 3, -- a route
  song = "MUS_RG_ROUTE1",
  border = "t",
  grid = [[
    tttttttttttttttttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttt,,,,,,,,tttttttttttttttttttttttttttt
    tttttttttttttttttttttttt,,,,,,,,tttttttttttttttttttttttttttt
    ttttttttttbbbbtttttttttt,,,,,,,,tttttttttttttttttttttttttttt
    ttttttttttb,,,tttttttttt,,,,,,,,tttttttttttttttttttttttttttt
    ttttttttttb,,,,>,,,bbbtt,,,,,,ttttttttgggggggg,,,btttttttttt
    tttttttttt,,ff,>,,,,,,tt,,,,,,ttttttttggggggggbbbbtttttttttt
    tt,,,,bbtt,,,,,>gggg,,,bff,,,,bbttgg,,ggggggtttttttttttttttt
    tt,i,,,bttv,vvvJggggb,,,,f,,,,,bttgg,,ggggggtttttttttttttttt
    ........<,ggggggggbbb,,,,,,,,,,,ggggggtt,,ttttbbb,,,,,tttttt
    ........<,ggggggggbbbbb,,,,,,,,,ggggggtt,,ttttb,,,,i,,tttttt
    tttt,,..<,,,,,,bbbbbbbb,,,,,,b,,bbbbggttgg,>,,,,,,..........
    tttt,,..Lvv,vvbbbbbbbbbbvvvvbb,bbbbbggttgg,>,,,,,,..........
    ttttgg......,,,,,,,,,bbb,,,,<,,,ff,,,,,,gg,>gggg,,ff,,tttttt
    ttttgg......,,,,,bbb,,,,,,,,<,,,,f,,,,,,gg,>gggg,,f,,,tttttt
    ttttggggggttb,,,,,bbbbb,,,,,<,,,,,,btt,,,,,>ggggggggggtttttt
    ttttggggggttbbvvvvbbbb,,,,,,Lvv,vvbbttvvvvvJggggggggggtttttt
    ttttggggtttttt,,,,,,,,,,,,ff,,..,,ttttggggggggggtttttttttttt
    ttttggggtttttt,,,,,,,,,,,,,f,,..,,ttttggggggggggtttttttttttt
    tttttttttttttttttttttttt,,,,,,......,,,,ggggtttttttttttttttt
    ttttttttttttttttttttttttbb,,,,......,,,,ggggtttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttttttttttttttttt
  ]],
  things = {
    { "gate", 25, 5 }, { "gateLight", 26, 6 },
  },
  doors = {},
  connections = {
    { map = "JO_NEW_BARK_TOWN", dir = "east", offset = -2 },
    { map = "JO_CHERRYGROVE_CITY", dir = "west", offset = 0 },
  },
  people = {
    { "OBJ_EVENT_GFX_CUT_TREE", 30, 13, "down", name = "cut1" },
    { "OBJ_EVENT_GFX_CUT_TREE", 21, 15, "down", name = "cut2" },
    { "OBJ_EVENT_GFX_COOLTRAINER_M", 50, 16, "down", restless = true, talk = {
      { "ifSet", "BALLS_GIVEN", yes = {
        { "say", "You've got POKé BALLS! Then listen.\\p"
          .. "A tired POKéMON is easier to catch.\nJust don't tire it all the way out!" },
      }, no = {
        { "say", "You can't catch a wild POKéMON with\nyour bare hands.\\p"
          .. "I tried. It wasn't pretty. Come back\nwhen you have some POKé BALLS." },
      } },
    } },
    { "OBJ_EVENT_GFX_YOUNGSTER", 27, 20, "up", wanders = true, talk = {
      { "say", "Yo! How are your POKéMON?\\p"
        .. "If they're worn out, stay on the\npath. The grass bites!" },
    } },
    { "OBJ_EVENT_GFX_FISHER", 25, 7, "down", talk = {
      { "say", "See that ledge? You can jump off it,\nbut don't try to climb it.\\p"
        .. "From CHERRYGROVE it takes you home to\nNEW BARK without touching the grass." },
    } },
    { "OBJ_EVENT_GFX_COOLTRAINER_F", 15, 15, "down", restless = true, talk = {
      { "say", "I'm waiting for the night. HOOTHOOT\nwon't come out while the sun is up.\\p"
        .. "The early ones and the late ones are\nnot the same POKéMON, you know?" },
    } },
    { "OBJ_EVENT_GFX_WOMAN_2", 29, 16, "down", name = "tuscany", talk = {
      { "ifDay", "tuesday", yes = {
        { "ifSet", "TUSCANY_GAVE", yes = {
          { "say", "TUSCANY: MONICA of Monday is my big\nsister, and WESLEY my little brother.\\p"
            .. "There are seven of us. Mother found\nit easy to remember." },
        }, no = {
          { "say", "TUSCANY: I believe we haven't met.\nI am TUSCANY, of Tuesday.\\p"
            .. "Do accept this. It would be rude\nof me not to insist!" },
          { "item", "ITEM_SILK_SCARF" },
          { "set", "TUSCANY_GAVE" },
          { "say", "TUSCANY: Isn't it adorable? It makes\nNORMAL-type moves stronger, too." },
        } },
      }, no = {
        { "say", "TUSCANY: It isn't Tuesday today.\nHow unfortunate…" },
      } },
    } },
    { "OBJ_EVENT_GFX_HIKER", 27, 6, "down", talk = {
      { "say", "ROUTE 46 starts behind this house.\\p"
        .. "It is full of rocks. Nobody goes\nthrough until I clear the way!" },
    } },
    { "fruitTree", 12, 6, "down", talk = { { "fruit", "TREE_ROUTE_29", "ITEM_ORAN_BERRY" } } },
    { "OBJ_EVENT_GFX_ITEM_BALL", 48, 6, "down", hidden = "ROUTE_29_POTION", found = "ITEM_POTION" },
  },
  signs = {
    { 51, 11, "ROUTE 29\nWest to CHERRYGROVE CITY" },
    { 3, 9, "ROUTE 29\nEast to NEW BARK TOWN" },
  },
  scenes = {},
}
