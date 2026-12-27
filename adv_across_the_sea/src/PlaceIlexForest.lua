-- Ilex Forest, where the trees are so close together that the sky isn't seen.
-- The charcoal maker's FARFETCH'D has run away in it: it is only caught by who
-- comes from behind, and the tree in the middle has to be CUT to go on.
local SHADE = 11 -- constants/weather.h

-- It runs to where the flag `there` hides it.
local function runs(duck, here, there)
  return {
    { "say", "FARFETCH'D: Kwaa!" },
    { "sound", "SE_FLEE" },
    { "leave", duck },
    { "set", here },
    { "clear", there },
  }
end

local SHRINE = {
  { "say", "ILEX FOREST SHRINE\\pFor the one who protects the forest." },
}

local CAUGHT = {
  { "say", "You came up without a sound.\nFARFETCH'D was caught!\\p"
    .. "FARFETCH'D: …Kwaa.\\p"
    .. "It walks back to the young man by the\ngate, dragging its feet." },
  { "leave", "duck3" },
  { "set", "DUCK_3_GONE" },
  { "clear", "DUCK_HOME_GONE" },
  { "clear", "COLLIER_AWAY" },
  { "var", "DUCK", 2 },
}

local THANKS = {
  { "say", "My boss's FARFETCH'D! You caught it!\\pWithout it we can't cut wood for the\ncharcoal. Thank you!" },
}

local APPRENTICE = {
  { "ifIs", "DUCK", 2, yes = THANKS, no = {
    { "ifIs", "DUCK", 1, yes = {
      { "say", "It bolts when it sees somebody coming.\\pMaybe from behind, where it can't\nsee you…" },
    }, no = {
      { "say", "Oh, no… My boss will be furious!\\p"
        .. "The FARFETCH'D that cuts our trees\nran off, and I'm to blame.\\p"
        .. "It doesn't obey me, I have no BADGE.\nCould you look for it? Please?" },
      { "var", "DUCK", 1 },
      { "clear", "DUCK_1_GONE" },
      { "appear", "duck1" },
    } },
  } },
}

local COLLIER = {
  { "ifSet", "CUT_GIVEN", yes = {
    { "say", "Want to learn to make charcoal with\nme? In ten years you'd be good at it!" },
  }, no = {
    { "say", "So it was you who found my FARFETCH'D?\nWe'd be lost without it.\\p"
      .. "How can I thank you… I know!\nThis is for you." },
    { "item", "ITEM_HM01" },
    { "set", "CUT_GIVEN" },
    { "say", "It teaches CUT, for small trees that\nare in the way.\\p"
      .. "Only who has AZALEA's BADGE may use it\nout here, though." },
  } },
}

return {
  id = "JO_ILEX_FOREST",
  mapType = 3, -- a road
  song = "MUS_RG_VIRIDIAN_FOREST",
  border = "D",
  weather = SHADE,
  grid = [[
    DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD
    DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD
    DDDD,,,,,,DDDDbbbbb,,,,,,,,,ffbbDDDDDD
    DDDD,,,,,,DDDDbm,,,,bbbbbbm,f,,,DDDDDD
    DDDD,,,,,,DDDDDDDD,bDDDDDD,,,,DDDDDDDD
    DDDD,,,,,,DDDDDDDD,bDDDDDDv,vvDDDDDDDD
    DDDD,,,,,,DDDD,,,m,bDDDDDD,,,,,,,bDDDD
    DDDD,,,,,,DDDD,,bbbbDDDDDD,,bbbb,,DDDD
    DDDD,,,,bbbb,,,,DDDDbbDDDD,bDDDDb,DDDD
    DDDD,m,,,,,,,,m,DDDDb,DDDD,bDDDDb,DDDD
    DDDDff,,ooooooDDDDDDb,ffbb,bDDDDb,DDDD
    DDDD,,ffooooooDDDDDDbbf,,,,bDDDDb,DDDD
    DDDDDDDDoooooo,,m,,,,,,m,bDDDDDDb,DDDD
    DDDDDDDDoooooo,,,,,bbbbbb,DDDDDD,,DDDD
    DDDDDDDDoooo,,,bb,DDDDDDDDDDDDb,,bDDDD
    DDDDDDDDoooo,,bbb,DDDDDDDDDDDD,,,bDDDD
    DDDDDDb,,,,,,bDDb,<,b,DDDD,,,,,mDDDDDD
    DDDDDD,,,m,mbbDDb,<,,,DDDD,,bbbbDDDDDD
    DDDDbb,,DDffbbDDDD,,b,,,,m,,DDDDDDDDDD
    DDDDb,,iDDf,,,DDDD,,bbbbbbbbDDDDDDDDDD
    DDDD,,m,DDDDDDDDDDDDDDDDDDDDDDDDDDDDDD
    DDDD,,,bDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD
    DDDD,bDDDDDD,,,,,,DDDDDDDDDDDDDDDDDDDD
    DDDD,bDDDDDD,,,,,,DDDDDDDDDDDDDDDDDDDD
    DDDD,bDDDDb,,,,,,,bbbbbb,,<,,,,>,,DDDD
    DDDDmbDDDDb,,,,,,,b,,,,,,,Lvv,vJ,,DDDD
    DDDD,,,m,,,,,,DDDDb,DDDD,m,,,,,,,,DDDD
    DDDDbbbbbbbb,bDDDD,,DDDDbbbbbbbbb,DDDD
    DDDDDDDDDDDD,bDDDDffDDDDDDDDDDDDb,DDDD
    DDDDDDDDDDDD,bDDDD,,DDDDDDDDDDDDbmDDDD
    DDDDDD,,f,f,,bDDDDf,f,m,,,,bDDDD,,DDDD
    DDDDDD,,,f,,,bDDDD,f,,,,,,,bDDDD,,DDDD
    DDDDDD,,DDDD,bDDDD,,DDDDDD,,bbbb,,DDDD
    DDDDDDm,DDDD,bDDDD,,DDDDDD,,,,,,,,DDDD
    DDDDbb,,DDDD,bDDDD,bDDDD,,,bDDDD,,DDDD
    DDDD,,,,DDDD,bDDDD,bDDDD,,,bDDDD,,DDDD
    DDDD,,DDDDDD,m,,m,,bDDDD,,bbbbbb,bDDDD
    DDDD,,DDDDDD,,,,,,,bDDDD,m,,,,,,,bDDDD
    DDDD,,DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD
    DDDDm,DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD
    DDDD,,,,,,,,,,,,DDDDDDDDDDDDDDDDDDDDDD
    DDDD,,,,,,,,,,,,DDDDDDDDDDDDDDDDDDDDDD
    DDDD,,f,,,,,,,,,DDDDDDDDDDDDDDDDDDDDDD
    DDDD,,f,,,,,,,,,DDDDDDDDDDDDDDDDDDDDDD
    DDDD,m,,,,,,,,,,DDDDDDDDDDDDDDDDDDDDDD
    DDDD,,,,,,,,,,,,DDDDDDDDDDDDDDDDDDDDDD
    DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD
    DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD
    DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD
    DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD
  ]],
  things = {
    { "gate", 4, 7 }, { "gateLight", 5, 8 }, { "sideGate", 7, 45 }, { "shrine", 12, 25 },
  },
  doors = {
    { 7, 44, "right", to = "JO_AZALEA_GATE", at = 1 },
    { 6, 7, "opening", to = "JO_ROUTE_34_GATE", at = 1 },
    { 7, 7, "opening", to = "JO_ROUTE_34_GATE", at = 1, aside = true },
  },
  people = {
    { "OBJ_EVENT_GFX_CUT_TREE", 12, 27, "down", name = "cut1" },
    { "OBJ_EVENT_GFX_YOUNGSTER", 11, 30, "left", name = "apprentice", talk = APPRENTICE },
    { "OBJ_EVENT_GFX_BLACK_BELT", 9, 30, "right", name = "collier", hidden = "COLLIER_AWAY", talk = COLLIER },
    { "farfetchd", 8, 30, "right", name = "home", hidden = "DUCK_HOME_GONE", talk = {
      { "say", "FARFETCH'D: Kwaa?" },
    } },
    { "farfetchd", 18, 33, "left", name = "duck1", hidden = "DUCK_1_GONE",
      talk = runs("duck1", "DUCK_1_GONE", "DUCK_2_GONE") },
    { "farfetchd", 28, 33, "left", name = "duck2", hidden = "DUCK_2_GONE",
      talk = runs("duck2", "DUCK_2_GONE", "DUCK_3_GONE") },
    { "farfetchd", 24, 37, "left", name = "duck3", hidden = "DUCK_3_GONE", talk = {
      { "ifFacing", "left", yes = CAUGHT, no = runs("duck3", "DUCK_3_GONE", "DUCK_2_GONE") },
    } },
    { "OBJ_EVENT_GFX_BUG_CATCHER", 16, 3, "up", name = "wayne", trainer = "wayne", talk = {
      { "say", "It fell out of a tree, and I had never\nseen one like it. It's gone now." },
    } },
    { "OBJ_EVENT_GFX_LITTLE_GIRL", 12, 8, "down", name = "tia", trainer = "tializ", sight = 1, talk = {
      { "say", "TIA: The way out is right there. I saw\nit first!" },
    } },
    { "OBJ_EVENT_GFX_LITTLE_GIRL", 13, 8, "down", name = "liz", trainer = "tializ", sight = 1, talk = {
      { "say", "LIZ: It's so dark in the forest. But\nwe hold hands all the way." },
    } },
    { "OBJ_EVENT_GFX_LASS", 15, 23, "left", talk = {
      { "say", "It's so quiet today… Has something\nhappened to the forest's guardian?" },
    } },
    { "OBJ_EVENT_GFX_ROCKER", 19, 16, "up", talk = {
      { "say", "What am I doing? Shaking trees with my\nhead. Sometimes a POKéMON falls out!\\p"
        .. "It hurts a bit, yes." },
    } },
    { "OBJ_EVENT_GFX_ITEM_BALL", 24, 34, "down", name = "ball1", hidden = "ILEX_REVIVE", found = "ITEM_REVIVE" },
    { "OBJ_EVENT_GFX_ITEM_BALL", 13, 19, "down", name = "ball2", hidden = "ILEX_X_ATTACK", found = "ITEM_X_ATTACK" },
    { "OBJ_EVENT_GFX_ITEM_BALL", 21, 9, "down", name = "ball3", hidden = "ILEX_ANTIDOTE", found = "ITEM_ANTIDOTE" },
    { "OBJ_EVENT_GFX_ITEM_BALL", 31, 3, "down", name = "ball4", hidden = "ILEX_ETHER", found = "ITEM_ETHER" },
  },
  buried = {
    { 15, 9, "ITEM_ETHER", hidden = "ILEX_HIDDEN_ETHER" },
    { 26, 16, "ITEM_SUPER_POTION", hidden = "ILEX_HIDDEN_POTION" },
    { 5, 19, "ITEM_FULL_HEAL", hidden = "ILEX_HIDDEN_HEAL" },
  },
  signs = {
    { 7, 19, "ILEX FOREST\\pThe trees are so thick that the sky is\nhidden. Mind what lies on the ground." },
    { 12, 25, SHRINE }, { 13, 25, SHRINE },
  },
}
