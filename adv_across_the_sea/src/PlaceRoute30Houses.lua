-- The two houses of Route 30.
-- The errand: the EGG, PROF. OAK with a POKéDEX, and a call from Elm.
local errand = {
  { "walk", "player", "up", "up", "up", "look left" },
  { "walk", "host", "look right" },
  { "say", "Hello, hello! You must be {PLAYER}.\nPROF. ELM said you'd be here.\\p"
    .. "This is what I want him to see!" },
  { "got", "{PLAYER} received the\nMYSTERY EGG!" },
  { "say", "MR. POKéMON: A couple I know look\nafter other people's POKéMON.\\p"
    .. "One day this was in the straw.\nNobody knows whose it is!\\p"
    .. "If there's something new about how\nPOKéMON change, ELM will know." },
  { "walk", "host", "look down" },
  { "say", "MR. POKéMON: Isn't that so, OAK?" },
  { "walk", "oak", "left", "left", "look up" },
  { "walk", "player", "look down" },
  { "say", "OAK: So you're {PLAYER}!\nI'm OAK. I study POKéMON.\\p"
    .. "I was visiting my old friend, and\nI heard ELM had sent somebody.\\p"
    .. "And you've got a POKéMON with you…\nLet me see. Hm. I see!\\p"
    .. "He gave it to you because you treat\nit well. He's right about that." },
  { "ifSet", "FLAG_SYS_POKEDEX_GET", yes = {
    { "say", "OAK: Oh, you carry a POKéDEX!\nThen it only needs this…\\p"
      .. "There! Now it knows about the\nPOKéMON of JOHTO as well." },
  }, no = {
    { "say", "OAK: Would you do something for me?\\p"
      .. "This is a POKéDEX. It writes down\nevery POKéMON that you meet." },
    { "got", "{PLAYER} received the POKéDEX!" },
    { "pokedex" },
  } },
  { "say", "OAK: Go and meet a lot of them!\\p"
    .. "I have to go. They're waiting for me\nat the radio in GOLDENROD CITY.\\p"
    .. "{PLAYER}, I'm counting on you!" },
  { "walk", "oak", "down", "down" },
  { "sound", "SE_DOOR" },
  { "leave", "oak" },
  { "set", "OAK_LEFT" },
  { "walk", "host", "look right" },
  { "walk", "player", "look left" },
  { "say", "MR. POKéMON: Are you going back?\nLet your POKéMON rest first." },
  { "rest" },
  { "sound", "SE_PIN" },
  { "walk", "host", "!", "look up", "wait" },
  { "say", "MR. POKéMON: The telephone! Yes?…\nIt's for you. It's ELM!\\p"
    .. "ELM: {PLAYER}? It's terrible!\nI turned round for one moment, and…\\p"
    .. "Oh, dear. Please, come back as soon\nas you can!" },
  { "walk", "host", "look right" },
  { "say", "MR. POKéMON: He sounded upset.\nHurry! And careful with the EGG." },
  { "var", "ELM", 3 },
}

return {
  {
    id = "JO_BERRY_HOUSE",
    mapType = 8, -- an inside
    song = "MUS_RG_ROUTE1",
    room = { walls = "oldFresh", width = 9, height = 7, mats = { 3, 3, 5, 2 } },
    things = {
      { "stairChest", 0, 0 }, { "paperWindow", 3, 0 }, { "clayStove", 5, 0 }, { "oldSink", 7, 0 },
      { "lowTable", 4, 3 }, { "smallPine", 0, 5 }, { "smallPine", 8, 5 }, { "entrance", 3, 6 },
    },
    doors = { { 4, 6, "down", to = "JO_ROUTE_30", at = 1 } },
    people = {
      { "OBJ_EVENT_GFX_FAT_MAN", 2, 3, "down", talk = {
        { "ifSet", "BERRY_GIVEN", yes = {
          { "say", "Look at the trees with something on\nthem. They have more every day!" },
        }, no = {
          { "say", "POKéMON eat BERRIES, did you know?\\p"
            .. "Mine was ill, and it ate one and got\nup. Here, have one of mine!" },
          { "item", "ITEM_ORAN_BERRY" },
          { "set", "BERRY_GIVEN" },
        } },
      } },
    },
    signs = {
      { 0, 1, "Little drawers, all with a name:\n“Sweet”, “Sour”, “Don't”." },
      { 1, 1, "Little drawers, all with a name:\n“Sweet”, “Sour”, “Don't”." },
      { 2, 1, "Little drawers, all with a name:\n“Sweet”, “Sour”, “Don't”." },
      { 5, 1, "Something red is boiling.\nIt smells wonderful." },
      { 6, 1, "Something red is boiling.\nIt smells wonderful." },
    },
  },
  {
    id = "JO_MR_POKEMONS_HOUSE",
    mapType = 8,
    song = "MUS_RG_ROUTE1",
    room = { walls = "oldFresh", width = 11, height = 8, mats = { 6, 4, 5, 2 } },
    things = {
      { "oldBooks", 0, 0 }, { "stairChest", 2, 0 }, { "paperWindow", 5, 0 }, { "oldDesk", 7, 0 },
      { "oldBooks", 9, 0 }, { "letterTable", 7, 4 }, { "smallPine", 0, 6 }, { "smallPine", 10, 6 },
      { "entrance", 4, 7 },
    },
    doors = { { 5, 7, "down", to = "JO_ROUTE_30", at = 2 } },
    people = {
      { "OBJ_EVENT_GFX_GENTLEMAN", 4, 4, "right", name = "host", talk = {
        { "ifIs", "ELM", 3, yes = {
          { "say", "MR. POKéMON: ELM is waiting for you.\nCareful with the EGG!" },
        }, no = {
          { "say", "MR. POKéMON: Life is wonderful!\nThere's always something to find." },
        } },
      } },
      { "OBJ_EVENT_GFX_PROF_OAK", 7, 5, "left", name = "oak", hidden = "OAK_LEFT", talk = {
        { "say", "OAK: Hm? Oh, hello! We were talking\nabout something very odd." },
      } },
    },
    signs = {
      { 0, 1, "Magazines from far away. You can't\nread even the titles." },
      { 1, 1, "Magazines from far away. You can't\nread even the titles." },
      { 2, 1, "A box of old coins. They're from\nplaces that aren't there any more." },
      { 3, 1, "A box of old coins. They're from\nplaces that aren't there any more." },
      { 7, 1, "It's a big computer. The screen says\n“Please wait”. There's dust on it." },
      { 8, 1, "It's a big computer. The screen says\n“Please wait”. There's dust on it." },
      { 9, 1, "“Things nobody believed me about”,\nbooks one to nine." },
      { 10, 1, "“Things nobody believed me about”,\nbooks one to nine." },
    },
    scenes = { { var = "ELM", is = 2, steps = errand } },
  },
}
