-- Route 36, from the National Park to Violet City, with the tree that is not
-- one where it meets the road to Ecruteak City, and the way down to the RUINS
-- OF ALPH.  By the Park's gate a narrow way goes down to Route 35.
local SHAKES = { "walk", "tree", "hop down", "hop down" }

local FALLS = {
  SHAKES,
  { "say", "That odd tree doesn't like water at\nall! It comes at you!" },
  { "wild", "SUDOWOODO", 23 },
  { "set", "TREE_FELL" },
  { "leave", "tree" },
}

return {
  id = "JO_ROUTE_36",
  mapType = 3, -- a road
  song = "MUS_RG_ROUTE24",
  border = "t",
  grid = [[
    tttttttttttttttttttttttt,,..,,,,tttttttttttttttttttttttttttt
    tttttttttttttttttttttttt,,..,i,,tttttttttttttttttttttttttttt
    tttttttttttttttttttttttt,,......tttttttttttttttttttttttttttt
    tttttttttttttttttttttttt,,......tttttttttttttttttttttttttttt
    ttttttttttttttttttttf,tt,,,,tt,,ttttttttgggggg,,bbbbbbtttttt
    tttttttttttttttttttt,,tt,,,,tt,,ttttttttgggggg,,,,,,,btttttt
    tttttttttt,,,,,,,,,,,,tttt,,,f,,,,tttttt,,ff,,ff,,ff,,,,,,f,
    tttttttttt,,,,,,,,,,,itttt,,f,,,,,tttttt,,f,,,f,,,f,,,,i,,,,
    tttttttttt,,,,,,,,....tttttttttt,bbbbbbb,,..................
    tttttttttt,,,,,,,,....tttttttttt,,,,,,,,,,..................
    tttttttttttttttttttt..ttttttttttttb,tttttttt,,....tttttttttt
    tttttttttttttttttttt..ttttttttttttb,tttttttt,i....tttttttttt
    tttttttttttttttttttt..,,ggggtttt,,,ftttttttttt....tttttttttt
    tttttttttttttttttttt..,,ggggtttt,,f,tttttttttt....tttttttttt
    ttttttttttttttttb,f,............f,tttttttttt,,,,,,,,^^tttttt
    ttttttttttttttttb,,,............,ftttttttttt,,,,,,,,^^tttttt
    ttttttttttttttttb,tttttttttttttttttttttttttt,,,,,,,,^^^^^^tt
    ttttttttttttttttb,tttttttttttttttttttttttttt,,,,,,,,^^^^^^tt
    ttttttttttttttttb,tttttttttttttttttttttttttt,,,,,,,,^^^^^^tt
    ttttttttttttttttb,tttttttttttttttttttttttttt,,,,,,,,^^^^^^tt
    ttttttttttttttttb,tttttttttttttttttttttttttt,,,,,,,,^^^^^^tt
    ttttttttttttttttb,tttttttttttttttttttttttttt,,,,,,,,^^^^^^tt
  ]],
  connections = {
    { map = "JO_VIOLET_CITY", dir = "east", offset = -4 },
    { map = "JO_ROUTE_37", dir = "north", offset = 16 },
    { map = "JO_ROUTE_35", dir = "south", offset = -2 },
  },
  things = {
    { "sideGate", 11, 9 }, { "gateBehind", 45, 21 }, { "gateLightBehind", 46, 13 },
  },
  doors = {
    { 18, 8, "left", to = "JO_ROUTE_36_GATE", at = 2 },
    { 47, 13, "down", to = "JO_RUINS_NORTH_GATE", at = 2 },
    { 48, 13, "down", to = "JO_RUINS_NORTH_GATE", at = 2, aside = true },
  },
  people = {
    { "sudowoodo", 35, 9, "down", name = "tree", hidden = "TREE_FELL", talk = {
      { "ifItem", "ITEM_SQUIRTBOTTLE", yes = {
        { "ask", "It's a tree, but it looks at you.\nUse the SQUIRTBOTTLE?", yes = FALLS },
      }, no = {
        SHAKES,
        { "say", "It's a very strange tree.\\pDid it just move?" },
      } },
    } },
    { "OBJ_EVENT_GFX_LASS", 33, 12, "right", name = "floria", hidden = "FLORIA_OFF_ROAD", talk = {
      { "say", "I'm FLORIA, from the FLOWER SHOP.\nListen to this!\\p"
        .. "I sprinkled some water on that tree,\nand it jumped!\\p"
        .. "It must be a POKéMON. If somebody\nsoaked it, it would show itself!\\p"
        .. "I know! I'll ask my sister to lend us\nher bottle. See you at the shop!" },
      { "ifFacing", "up", yes = {
        { "walk", "floria", "left", "down", "down", "left", "left", "left", "left", "left", "left", "left", "left" } },
        no = { { "walk", "floria", "down", "down",
          "left", "left", "left", "left", "left", "left", "left", "left", "left" } } },
      { "leave", "floria" },
      { "set", "FLORIA_OFF_ROAD" },
      { "clear", "FLORIA_OFF_SHOP" },
    } },
    { "OBJ_EVENT_GFX_BOY", 20, 13, "left", name = "mark", trainer = "mark", sight = 3, talk = {
      { "say", "If I could only tell what the others\nare thinking, I'd be so strong!" },
    } },
    { "OBJ_EVENT_GFX_YOUNGSTER", 28, 15, "up", name = "alan", trainer = "alan", sight = 3, talk = {
      { "say", "And I study five hours a day!\\pI suppose not everything is in the\nbooks." },
    } },
    { "OBJ_EVENT_GFX_BLACK_BELT", 44, 9, "up", name = "smasher", talk = {
      { "ifSet", "ROCK_SMASH_GIVEN", yes = {
        { "say", "It's called ROCK SMASH. If a rock\nstands in your way, break it!" },
      }, no = { { "ifSet", "TREE_FELL", yes = {
        { "say", "Was it you who took that tree away?\nNot bad at all! Have this." },
        { "item", "ITEM_HM06" },
        { "set", "ROCK_SMASH_GIVEN" },
        { "say", "It's ROCK SMASH. One good punch, and\nthere's no rock left." },
      }, no = {
        { "say", "Haaa!\\pI was going to break that tree with\nmy fist. And my fist broke!" },
      } } } },
    } },
    { "OBJ_EVENT_GFX_BUG_CATCHER", 46, 6, "down", name = "arthur", talk = {
      { "ifDay", "thursday", yes = {
        { "ifSet", "ARTHUR_GAVE", yes = {
          { "say", "ARTHUR: Of the seven of us I'm the\nsecond boy. They call me the calm one." },
        }, no = {
          { "say", "ARTHUR: Hm? Who are you? I'm ARTHUR\nof Thursday. Here, it's yours." },
          { "item", "ITEM_HARD_STONE" },
          { "set", "ARTHUR_GAVE" },
          { "say", "ARTHUR: It goes well with a POKéMON\nthat fights with ROCK-type moves." },
        } },
      }, no = {
        { "say", "ARTHUR: Today isn't Thursday.\nWhat a pity." },
      } },
    } },
    { "OBJ_EVENT_GFX_WOMAN_1", 51, 8, "down", name = "shopper", talk = {
      { "ifSet", "TREE_FELL", yes = {
        { "say", "That odd tree is gone! It was a\nPOKéMON? You don't say!" },
      }, no = {
        { "say", "There's a tree in the way, and I can't\ngo shopping to GOLDENROD.\\p"
          .. "Somebody should do something!" },
      } },
    } },
    { "OBJ_EVENT_GFX_SCIENTIST", 46, 12, "right", name = "scholar", talk = {
      { "say", "The RUINS OF ALPH are down there. Four\nchambers, and a picture in each!\\p"
        .. "Somebody broke the pictures in pieces\nlong ago. We need patient people." },
    } },
    { "fruitTree", 21, 4, "down", talk = { { "fruit", "TREE_ROUTE_36", "ITEM_RAWST_BERRY" } } },
  },
  signs = {
    { 21, 7, "ROUTE 36\nNATIONAL PARK to the west" },
    { 29, 1, "ROUTE 37 to the north\nECRUTEAK CITY" },
    { 45, 11, "RUINS OF ALPH\nNorth way in" },
    { 55, 7, "TRAINER TIPS\\pTwo POKéMON of one kind are never\nexactly alike.\\p"
      .. "The more they grow, the more it\nshows." },
  },
  scenes = {},
}
