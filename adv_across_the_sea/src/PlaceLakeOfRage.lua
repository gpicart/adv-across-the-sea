-- The LAKE OF RAGE, where GYARADOS go wild: a red one in the middle, LANCE,
-- who comes to find out why, and WESLEY of Wednesday.
local function trainer(who, name, x, y, facing, sight, says)
  return { who, x, y, facing, name = name, trainer = name, sight = sight, talk = { { "say", says } } }
end

local RED_ONE = {
  { "cry", "GYARADOS" },
  { "say", "GYARADOS: Gyaaaaaah!" },
  { "wild", "GYARADOS", 35, shiny = true },
  { "set", "RED_GYARADOS_GONE" },
  { "leave", "red" },
  { "say", "It left something behind…" },
  { "item", "ITEM_RED_SCALE" },
  { "ifIs", "ROCKETS", 0, yes = {
    { "var", "ROCKETS", 1 },
    { "clear", "LANCE_OFF_LAKE" },
    { "place", "lance", 21, 37 },
    { "appear", "lance" },
    { "walk", "lance", "up", "up", "up", "up", "up", "up", "up" },
    { "place", "lance", 21, 30 },
    { "say", "Somebody is watching you from the\nshore…" },
  } },
}

-- Down to ROUTE 43, until he is not seen.
local TO_THE_ROAD = { "down", "down", "down", "down", "down", "down", "down", "down" }

local GOES = {
  { "say", "LANCE: Good! Somebody is making the\nMAGIKARP of this LAKE evolve.\\p"
    .. "I think it's a strange signal on the\nradio, and it comes from MAHOGANY.\\p"
    .. "I'll be waiting for you there,\n{PLAYER}. Look for the odd shop!" },
  { "ifFacing", "up", yes = { { "walk", "lance", "left", unpack(TO_THE_ROAD) } },
    no = { { "walk", "lance", unpack(TO_THE_ROAD) } } },
  { "leave", "lance" },
  { "set", "LANCE_OFF_LAKE" },
  { "clear", "LANCE_OFF_SHOP" },
  { "var", "ROCKETS", 2 },
}

local REFUSED = { { "say", "LANCE: Oh… Well, if you change your\nmind, I'll be here." } }

local LANCE = {
  { "ifSet", "LANCE_ASKED", yes = {
    { "ask", "LANCE: Hm? Will you help me after\nall?", yes = GOES, no = REFUSED },
  }, no = {
    { "say", "Did the rumors bring you here, too?\\p"
      .. "You're {PLAYER}? I'm LANCE, and I'm a\nTRAINER, like you.\\p"
      .. "I came to see what's wrong with this\nLAKE. And I saw how you battled.\\p"
      .. "You're really good!" },
    { "set", "LANCE_ASKED" },
    { "ask", "LANCE: Would you help me look into\nit?", yes = GOES, no = REFUSED },
  } },
}

local WESLEY = {
  { "ifDay", "wednesday", yes = {
    { "ifSet", "WESLEY_GAVE", yes = {
      { "say", "WESLEY: You found me, so you've met\nmy brothers and sisters.\\p"
        .. "Or were you just lucky?" },
    }, no = {
      { "say", "WESLEY: Good day! If it's Wednesday,\nyou'll find WESLEY here.\\p"
        .. "I bring something for whoever comes\nthis far." },
      { "item", "ITEM_BLACK_BELT" },
      { "set", "WESLEY_GAVE" },
      { "say", "WESLEY: A BLACK BELT. It makes the\nmoves of FIGHTING POKéMON stronger." },
    } },
  }, no = {
    { "say", "WESLEY: Today isn't Wednesday.\nWhat a pity." },
  } },
}

return {
  id = "JO_LAKE_OF_RAGE",
  mapType = 3, -- a road
  song = "MUS_RG_ROUTE24",
  border = "t",
  grid = [[
    tttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttt
    ttttttbbbbbbttttttttttttttttbbbbbbbbbbtttttt
    tttttt,,,,bbttttttttttttttttbbbbbbbbbbtttttt
    ttttbb,,,,bbbbttttbbbbbbbbbbbbb,,,,,bbtttttt
    ttttbb,,,,bbbbttttbb,,,,bbb,,,,,bbbbbbtttttt
    ttbb,b,,,bbbb,,,,,,,,bb,,,,,bbttttbbbbbbtttt
    ttbb,bb,bbb,,,bbbbbbbb,,bbbbbbttttb,,,,btttt
    ttbb,fb,bbb,bbb,,,,,,b,bbbttttoooooo,f,btttt
    ttb,,bb,,,,,bb,,bbbb,b,,bbttttoooooo,,fbtttt
    tt,,bbbbbbbbb,,bbb,,,bb,ttoooooooooob,,btttt
    tt,bbbbbb,,,,,bbbb,bbbb,ttoooooooooobb,btttt
    tt,bbbb,,,bfbbb,,ff,,,,,ttoooooooooobb,,tttt
    tt,bbbbbbbb,,,,,bbbbbbbbttoooooooooobb,,tttt
    tt,,bbbbbbb,bbbbbbttoooooooooooooooob,,,tttt
    ttb,,,bbbb,,,,bbbbttoooooooooooooooo,ff,tttt
    ttttb,bbbbbbb,bbttoooooooooooooooobb,,,btttt
    tttt,,ff,,,,,,bbttoooooooooooooooob,,,bbtttt
    ttttbbbbb,bbttttttoooooooooooooooob,,btttttt
    ttttbbb,,,bbttttttoooooooooooooooo,,,btttttt
    ttttttb,bbttttoooooooooooooooooooo,btttttttt
    ttttttb,bbttttoooooooooooooooooooo,btttttttt
    tttttt,,bbttoooooooooooooooooobb,,,btttttttt
    tttttt,bbbttoooooooooooooooooo,b,,,btttttttt
    ttbbbb,,ttttoooooooooooooooooo,,f,tttttttttt
    tt,ffbb,ttttoooooooooooooooooo,f,,tttttttttt
    tt,b,,,,ttttoooooooooooooobb,,,,,,^^^^^^^^^^
    tt,bbbbbtttt,,oooooooooooobb,,,,,b^^^^^^^^^^
    tt,bbbttttttttoooooo,,,,,,,,ff,btt^^^^^^^^^^
    tt,,bbtttttttt,,oooo,i..,,,,,,bbtt^^^^^^^^^^
    tt,,,,,,,,,,ttttb,,,,,..ff,,,,,,tt^^^^^^^^^^
    ttbbvvv,bbbbttttb,..........bb,,tt^^^^^^^^^^
    ttbb,,,,bbttttttb,..........,,,,^^^^^^^^^^^^
    ttbbv,vvbbttttttb,....,,,i,,,,,,^^^^^^^^^^^^
    tttt,,,,,bbftttttt.......f...btt^^^^^^^^^^^^
    ttttbb,,,,f,tttttt...........btt^^^^^^^^^^^^
    ttttttttb,,,tttttt....tttttttttt^^^^^^^^^^^^
    ttttttttbb,,tttttt....tttttttttt^^^^^^^^^^^^
  ]],
  connections = {
    { map = "JO_ROUTE_43", dir = "south", offset = 6 },
  },
  things = {
    { "oldHome", 6, 5 }, { "home", 26, 33 },
  },
  doors = {
    { 27, 33, "door", to = "JO_LAKE_GURUS_HOUSE", at = 1 },
    { 7, 5, "door", to = "JO_LAKE_HIDDEN_HOUSE", at = 1 },
  },
  people = {
    { "OBJ_EVENT_GFX_CUT_TREE", 23, 6, "down", name = "cut1" },
    { "OBJ_EVENT_GFX_CUT_TREE", 18, 11, "down", name = "cut2" },
    { "OBJ_EVENT_GFX_CUT_TREE", 11, 14, "down", name = "cut3" },
    { "OBJ_EVENT_GFX_CUT_TREE", 5, 16, "down", name = "cut4" },
    { "OBJ_EVENT_GFX_CUT_TREE", 6, 23, "down", name = "cut5" },
    { "redGyarados", 18, 24, "down", name = "red", floats = true, hidden = "RED_GYARADOS_GONE", talk = RED_ONE },
    { "lance", 21, 30, "down", name = "lance", hidden = "LANCE_OFF_LAKE", talk = LANCE },
    { "OBJ_EVENT_GFX_OLD_MAN_1", 20, 28, "down", name = "gramps", talk = {
      { "ifSet", "HIDEOUT_GONE", yes = {
        { "say", "Ha ha! The MAGIKARP are biting\nagain!" },
      }, no = {
        { "say", "The GYARADOS are furious!\nThat's a bad omen!" },
      } },
    } },
    { "OBJ_EVENT_GFX_LITTLE_GIRL", 25, 31, "left", name = "girl", talk = {
      { "ifSet", "RED_GYARADOS_GONE", yes = {
        { "say", "You met the red one? Then I didn't\ndream it!" },
      }, no = {
        { "say", "Something red jumped out of the LAKE!\nA GYARADOS, as big as a house!\\p"
          .. "I thought they only came in blue." },
      } },
    } },
    { "OBJ_EVENT_GFX_MAN", 36, 15, "up", name = "reader", talk = {
      { "say", "They say GYARADOS in a rage made this\nLAKE. Does it have to do with this?" },
    } },
    trainer("OBJ_EVENT_GFX_FISHER", "andre", 30, 25, "down", 2,
      "I'm a great angler and a terrible\nTRAINER…"),
    trainer("OBJ_EVENT_GFX_FISHER", "raymond", 24, 28, "down", 2,
      "Why don't I ever get a good one?"),
    trainer("OBJ_EVENT_GFX_COOLTRAINER_M", "aaron", 38, 13, "up", 4,
      "You and your POKéMON grow by\nbattling, over and over."),
    trainer("OBJ_EVENT_GFX_COOLTRAINER_F", "lois", 36, 9, "down", 4,
      "Now that I think of it, I once saw a\npink BUTTERFREE."),
    { "OBJ_EVENT_GFX_MAN", 4, 6, "down", name = "wesley", talk = WESLEY },
    { "OBJ_EVENT_GFX_ITEM_BALL", 7, 12, "down", name = "ball1", hidden = "LAKE_ELIXIR", found = "ITEM_ELIXIR" },
    { "OBJ_EVENT_GFX_ITEM_BALL", 35, 4, "down", name = "ball2", hidden = "LAKE_TORMENT", found = "ITEM_TM41" },
  },
  buried = {
    { 11, 30, "ITEM_FULL_RESTORE", hidden = "LAKE_HIDDEN_RESTORE" },
    { 4, 6, "ITEM_RARE_CANDY", hidden = "LAKE_HIDDEN_CANDY" },
    { 35, 7, "ITEM_MAX_POTION", hidden = "LAKE_HIDDEN_POTION" },
  },
  signs = {
    { 21, 29, "LAKE OF RAGE\nAlso known as the LAKE OF GYARADOS" },
    { 25, 33, "HOUSE OF THE FISHING GURU" },
  },
  scenes = {},
}
