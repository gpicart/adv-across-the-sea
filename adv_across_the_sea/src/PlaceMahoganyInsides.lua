-- The insides of Mahogany Town, but the GYM, and those of the LAKE OF RAGE.
-- Behind the cabinet of the odd shop are the stairs of TEAM ROCKET's hideout
-- (src/PlaceRocketHideout.lua).
local TownInsides = require((...):gsub("[^.]+$", "") .. "TownInsides")
local TOWN, LAKE = "JO_MAHOGANY_TOWN", "JO_LAKE_OF_RAGE"
local INSIDE = 8

local function home(id, town, at, mats, things, people, signs)
  return { id = id, mapType = INSIDE, song = "MUS_RG_LAVENDER", things = things, people = people, signs = signs,
    room = { walls = "oldDark", width = 10, height = 8, mats = mats },
    doors = { { 4, 7, "down", to = town, at = at } } }
end

-- LANCE was first, and he asks his way: DRAGONITE throws the helper back, and
-- he takes the player to the cabinet, with the one who sells out of the way.
local STAIRS = {
  { "say", "LANCE: DRAGONITE, HYPER BEAM!" },
  { "cry", "DRAGONITE" },
  { "walk", "dragonite", "wait", "run left" },
  { "sound", "SE_M_HYPER_BEAM" },
  { "walk", "helper", "run left", "look right", "!", "look down", "look left", "look up", "look right" },
  { "say", "Aaargh! …His DRAGON POKéMON are too\nmuch…" },
  { "walk", "dragonite", "look right", "wait" },
  { "sound", "SE_BALL_OPEN" },
  { "leave", "dragonite" },
  { "walk", "lance", "down", "look down" },
  { "say", "LANCE: You took your time, {PLAYER}!\\p"
    .. "It's as I thought. The signal comes\nfrom here.\\pThe stairs are behind a cabinet." },
  { "follow", "lance", "up", "up", "up" },
  { "walk", "clerk", "!", "run left", "look right" },
  { "follow", "lance", "up", "up", "right", "right", "up" },
  { "say", "LANCE: Here they are!" },
  { "sound", "SE_BREAKABLE_DOOR" },
  { "leave", "cabinetLeft" },
  { "leave", "cabinetRight" },
  { "set", "CABINET_GONE" },
  { "walk", "lance", "look down" },
  { "say", "LANCE: We'd better split up.\nI'll go first!" },
  { "walk", "lance", "up" },
  { "sound", "SE_EXIT" },
  { "leave", "lance" },
  { "set", "LANCE_OFF_SHOP" },
  { "var", "ROCKETS", 3 },
}

-- He looks like any other shopkeeper; he is of TEAM ROCKET.
local CLERK = {
  { "ifSet", "CABINET_GONE", yes = {
    { "say", "Ugh… You found the hidden stairs…" },
  }, no = {
    { "say", "Hey, kid! Do you want a souvenir of\nMAHOGANY?\\p"
      .. "The RAGECANDYBAR is only for show.\nBut look at what else I've got!" },
    { "shop", "mahoganyRockets" },
  } },
}

local HELPER = {
  { "ifSet", "CABINET_GONE", yes = {
    { "say", "Urgh… That man's DRAGON POKéMON are\ntough…" },
  }, no = {
    { "say", "Heh heh! The experiment works like a\ncharm!\\p"
      .. "A MAGIKARP is worth nothing. But a\nGYARADOS… That's money!" },
  } },
}

local GRANNY = {
  { "say", "Those men took my shop from me. But\nnow I'm back, dear!" },
  { "shop", "mahogany" },
}

local RADIO = {
  { "ifSet", "HIDEOUT_GONE", yes = {
    { "say", "An old radio. It plays a quiet song." },
  }, no = {
    { "say", "The radio is on, but only a strange\nnoise comes out of it…" },
  } },
}

local CABINET = { { "say", "A cabinet full of sweets. There's a\ndraft behind it…" } }

-- As Crystal's: stone, two stands of goods, and the straw floor behind them.
-- Few things and bare walls: the goods are what one looks at.
local SHOP_THINGS = {
  { "shopGround", 0, 4 }, { "shopRadio", 0, 0 }, { "paperWindow", 2, 0 }, { "hiddenStairs", 6, 0 },
  { "shopCushion", 1, 2 }, { "shopCounter", 2, 2 }, { "sweetsStand", 0, 4 }, { "keepsakesStand", 6, 4 },
  { "shopMat", 3, 7 },
}

local SWEETS = "RAGECANDYBAR, in red and in blue.\nThey're only for show."
local KEEPSAKES = "Jars of sweets and MAGIKARP of clay.\n“Greetings from MAHOGANY TOWN!”"

local MAGIKARP = {
  { "ifSet", "HIDEOUT_GONE", yes = {
    { "say", "The LAKE OF RAGE is as it was, and\nthe MAGIKARP are back!\\p"
      .. "Someday I'll see the biggest one in\nthe world. It's my dream." },
  }, no = {
    { "say", "The LAKE is a hole that GYARADOS made\nin a rage, and the rain filled it.\\p"
      .. "Grandpa's grandpa told him so.\\p"
      .. "But since those men in black came,\nit hasn't been normal." },
  } },
}

local HIDDEN_POWER = {
  { "ifSet", "HIDDEN_POWER_GIVEN", yes = {
    { "say", "…I'm meditating…" },
  }, no = {
    { "say", "…You've come a long way…\\p"
      .. "I meditated here until a new power\nwoke up inside of me.\\p"
      .. "Let me share it with your POKéMON.\nTake it, child." },
    { "item", "ITEM_TM10" },
    { "set", "HIDDEN_POWER_GIVEN" },
    { "say", "Do you see it? It's HIDDEN POWER!\\p"
      .. "Its type and its strength depend on\nwho uses it. Remember that." },
  } },
}

return {
  TownInsides.center("JO_MAHOGANY_CENTER", TOWN, 3, 9, {
    { "OBJ_EVENT_GFX_POKE_MANIAC", 10, 5, "left", name = "worried", talk = {
      { "ifSet", "HIDEOUT_GONE", yes = {
        { "say", "TEAM ROCKET ran away from here? Then\nI can sleep again!" },
      }, no = {
        { "say", "People dressed in black went up to the\nLAKE OF RAGE. It gave me a chill…" },
      } },
    } },
    { "OBJ_EVENT_GFX_COOLTRAINER_F", 4, 7, "right", name = "patient", talk = {
      { "say", "I don't let mine evolve too early.\nFirst they learn what I want!\\p"
        .. "They get stronger when they evolve,\nbut they learn more slowly." },
    } },
  }),
  {
    id = "JO_MAHOGANY_SHOP",
    mapType = INSIDE,
    song = "MUS_RG_LAVENDER",
    -- From when LANCE waits here until TEAM ROCKET is gone, as in Crystal.
    busySong = { since = { "RED_GYARADOS_GONE", "LANCE_OFF_LAKE" }, unless = "HIDEOUT_GONE",
      song = "MUS_RG_ROCKET_HIDEOUT", crystal = "RocketHideout" },
    room = { walls = "oldDark", width = 10, height = 8, mats = { 0, 2, 10, 2 } },
    things = SHOP_THINGS,
    doors = {
      { 4, 7, "down", to = TOWN, at = 1 },
      { 6, 1, "opening", to = "JO_ROCKET_HIDEOUT_B1F", at = 1 },
      { 7, 1, "opening", to = "JO_ROCKET_HIDEOUT_B1F", at = 1, aside = true },
    },
    people = {
      { "OBJ_EVENT_GFX_BALDING_MAN", 4, 3, "down", name = "clerk", hidden = "HIDEOUT_GONE", talk = CLERK },
      { "OBJ_EVENT_GFX_BLACK_BELT", 1, 6, "right", name = "helper", hidden = "HIDEOUT_GONE", talk = HELPER },
      { "OBJ_EVENT_GFX_OLD_WOMAN", 1, 2, "right", name = "granny", hidden = "GRANNY_AWAY", talk = GRANNY },
      { "lance", 4, 5, "left", name = "lance", hidden = "LANCE_OFF_SHOP" },
      { "dragonite", 3, 6, "left", name = "dragonite", hidden = "LANCE_OFF_SHOP" },
      { "cabinetLeft", 6, 1, "down", name = "cabinetLeft", hidden = "CABINET_GONE", talk = CABINET },
      { "cabinetRight", 7, 1, "down", name = "cabinetRight", hidden = "CABINET_GONE", talk = CABINET },
    },
    signs = {
      { 0, 5, SWEETS }, { 1, 5, SWEETS }, { 2, 5, SWEETS }, { 3, 5, SWEETS },
      { 6, 5, KEEPSAKES }, { 7, 5, KEEPSAKES }, { 8, 5, KEEPSAKES }, { 9, 5, KEEPSAKES },
      { 0, 1, RADIO },
    },
    scenes = { { var = "ROCKETS", is = 2, steps = STAIRS } },
  },
  home("JO_MAHOGANY_NINJA_HOUSE", TOWN, 2, { 0, 4, 6, 3 }, {
    { "oldBooks", 0, 0 }, { "roundWindow", 3, 0 }, { "birdScroll", 5, 0 }, { "oldTelevision", 6, 0 },
    { "oldDrawers", 9, 0 }, { "quiltTable", 1, 4 }, { "smallPine", 9, 6 }, { "entrance", 3, 7 },
  }, {
    { "OBJ_EVENT_GFX_BLACK_BELT", 1, 3, "right", name = "ninja", talk = {
      { "say", "A red GYARADOS at the LAKE…\\p"
        .. "That's odd. Even the common ones were\nrare there." },
    } },
    { "OBJ_EVENT_GFX_LASS", 7, 4, "left", name = "listener", talk = {
      { "ifSet", "HIDEOUT_GONE", yes = {
        { "say", "My favorite radio show? The one with\nPOKéMON music!" },
      }, no = {
        { "say", "Lately I hear somebody laugh on the\nradio. It's creepy…" },
      } },
    } },
  }, { { 0, 1, "“How not to be seen”, volume 3.\nVolumes 1 and 2 can't be found." } }),
  home("JO_LAKE_GURUS_HOUSE", LAKE, 1, { 3, 3, 6, 3 }, {
    { "oldBooks", 0, 0 }, { "paperWindow", 3, 0 }, { "fishPhoto", 5, 0 }, { "oldDrawers", 7, 0 },
    { "waterTub", 9, 0 }, { "mealTable", 4, 3 }, { "smallPine", 0, 6 }, { "entrance", 3, 7 },
  }, {
    { "OBJ_EVENT_GFX_FISHER", 3, 4, "down", name = "guru", talk = MAGIKARP },
  }, { { 0, 1, "“The great book of MAGIKARP.”" }, { 1, 1, "“The great book of MAGIKARP.”" } }),
  home("JO_LAKE_HIDDEN_HOUSE", LAKE, 2, { 2, 2, 5, 4 }, {
    { "oldBooks", 0, 0 }, { "alcove", 2, 0 }, { "roundWindow", 6, 0 }, { "paperLamp", 9, 6 }, { "entrance", 3, 7 },
  }, {
    { "OBJ_EVENT_GFX_OLD_MAN_2", 4, 3, "down", name = "hermit", talk = HIDDEN_POWER },
  }, { { 0, 1, "Very old books." }, { 1, 1, "Very old books." } }),
}
