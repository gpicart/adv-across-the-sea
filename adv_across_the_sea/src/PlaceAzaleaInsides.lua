-- The insides of Azalea Town and the CENTER of Route 32.
local folder = (...):gsub("[^.]+$", "")
local TownInsides = require(folder .. "TownInsides")
local WayLists = require(folder .. "WayLists")
local step, times = WayLists.step, WayLists.times
local TOWN = "JO_AZALEA_TOWN"
local INSIDE = 8

-- What he says and does with APRICORNS (src/KurtsWork.lua).
local TAKES = {
  { "ask", "KURT: {STR_VAR_1}S, eh?\nI can make {STR_VAR_2} with them.\\pShall I?", yes = {
    { "call", "kurtBegins" },
    { "say", "KURT: Good, give them here.\\p"
      .. "It'll take me a day. A BALL made in a\nhurry is a BALL that breaks." },
  }, no = { { "say", "KURT: As you like. Don't let them rot." } } },
}
local ASKS = {
  { "say", "KURT: You've brought me APRICORNS!\nWhich do I make BALLS of?" },
  { "menu", "kurtKinds" },
  { "call", "kurtChosen", cases = { TAKES }, no = {
    { "say", "KURT: As you like. Don't let them rot." },
  } },
}
local GIVES = {
  { "say", "KURT: {PLAYER}! Here you are. My hands\nstill know what they're doing." },
  { "gift", yes = {
    { "call", "kurtDone" },
    { "say", "KURT: Look after them. There aren't\ntwo alike." },
  }, no = { { "say", "KURT: You've no room for them. I'll\nkeep them here for you." } } },
}
local ALWAYS = {
  { "say", "KURT: I make my BALLS by hand, out of\nAPRICORNS, a day at a time.\\p"
    .. "They grow on trees. There's one here\nin town, and more on ROUTE 37 and\\lon ROUTE 42.\\p"
    .. "Each colour makes a different BALL.\nBring me some!" },
}

-- Out by the door, round whoever stands before him, who sees him go.
local function toDoor(...)
  return {
    step({ "walk", "kurt" }, ...),
    { "walk", "player", "look down" },
    { "walk", "kurt", "down" },
    { "sound", "SE_EXIT" },
    { "leave", "kurt" },
  }
end

local kurt = {
  { "ifIs", "WELL", 0, yes = {
    { "say", "KURT: Hm? And who are you?\\p"
      .. "{PLAYER}, eh? You want me to make you\nsome BALLS. It'll have to wait.\\p"
      .. "Do you know TEAM ROCKET? I'll tell you\nanyway: people who live off POKéMON.\\p"
      .. "They broke up, that's what everybody\nsaid. But they're in our well!\\p"
      .. "They cut off the SLOWPOKE's tails to\nsell them. I'll give them something!\\p"
      .. "Hold on, SLOWPOKE! KURT is coming!" },
    { "ifFacing", "up", yes = toDoor({ "left" }, times(4, "down"), { "right" }), no = toDoor(times(4, "down")) },
    { "set", "KURT_OUT" },
    { "set", "WELL_OPEN" },
    { "clear", "KURT_IN_WELL" },
    { "var", "WELL", 1 },
  }, no = {
    { "call", "kurtWork", cases = { ASKS, {
      { "say", "KURT: I'm at it, I'm at it! Come back\ntomorrow for your {STR_VAR_1}." },
    }, GIVES }, no = ALWAYS },
  } },
}

local HERO = {
  { "walk", "player", "look up" },
  { "say", "KURT: {PLAYER}, what you did in that\nwell was worthy of a hero!\\p"
    .. "I like you. It would be an honour to\nmake BALLS for somebody like you.\\p"
    .. "This one is finished. Here!" },
  { "item", "ITEM_LURE_BALL" },
  { "say", "KURT: What bites your hook won't get\naway from that one.\\p"
    .. "Bring me APRICORNS, and I'll make you\nmore. There's a tree of them in town." },
  { "var", "WELL", 3 },
}

local GIRL = {
  { "ifIs", "WELL", 0, yes = { { "say", "The SLOWPOKE are gone…\nDid somebody bad take them?" } }, no = {
    { "ifIs", "WELL", 1, yes = { { "say", "Grandpa went off shouting, and now\nI'm all alone…" } }, no = {
      { "say", "The SLOWPOKE that dad gave me is home!\nIts tail is growing back, look." },
    } },
  } },
}

local MASTER = {
  { "ifSet", "ROCKETS_GONE", yes = {
    { "ifSet", "CUT_GIVEN", yes = {
      { "ifSet", "CHARCOAL_GIVEN", yes = {
        { "say", "This charcoal comes from the trees of\nILEX FOREST. Nothing burns better." },
      }, no = {
        { "say", "It was you who caught my FARFETCH'D?\nYou got my apprentice out of trouble!\\p"
          .. "Take some of our charcoal. A POKéMON\nof FIRE that holds it burns brighter." },
        { "item", "ITEM_CHARCOAL" },
        { "set", "CHARCOAL_GIVEN" },
      } },
    }, no = {
      { "say", "Now I have only one thing to worry\nabout: my apprentice.\\p"
        .. "He went into the forest with my\nFARFETCH'D, and he isn't back!" },
    } },
  }, no = {
    { "say", "Every SLOWPOKE in town has gone.\\p"
      .. "What if the spirit of the forest is\nangry with us? Better stay in." },
  } },
}

return {
  TownInsides.center("JO_ROUTE_32_CENTER", "JO_ROUTE_32", 1, 3, {
    { "OBJ_EVENT_GFX_FISHER", 10, 6, "right", name = "angler", talk = {
      { "ifSet", "OLD_ROD_GIVEN", yes = {
        { "say", "Is anything biting?\nPatience! That's the whole secret." },
      }, no = {
        { "ask", "This is a good place to fish. You saw\nthem out there? Want to try?", yes = {
          { "say", "Ha! I like that. Take my old one!" },
          { "item", "ITEM_OLD_ROD" },
          { "set", "OLD_ROD_GIVEN" },
          { "say", "Try it wherever there's water.\nIt's old, but it knows the way." },
        }, no = { { "say", "Oh. What a shame…" } } },
      } },
    } },
    { "OBJ_EVENT_GFX_COOLTRAINER_F", 4, 7, "down", restless = true, talk = {
      { "say", "What should I give my POKéMON to\nhold? Something against POISON?\\p"
        .. "There are ZUBAT in the cave." },
    } },
  }),
  TownInsides.center("JO_AZALEA_CENTER", TOWN, 2, 4, {
    { "OBJ_EVENT_GFX_GENTLEMAN", 10, 6, "right", talk = {
      { "say", "With the right BADGE, your POKéMON use\ntheir HM moves outside a battle." },
    } },
    { "OBJ_EVENT_GFX_LASS", 4, 7, "down", restless = true, talk = {
      { "say", "Azalea has a stranger smell when the\nkiln is lit. I like it, now." },
    } },
  }),
  TownInsides.mart("JO_AZALEA_MART", TOWN, 3, { { "shop", "azalea" } }, {
    { "OBJ_EVENT_GFX_COOLTRAINER_M", 6, 5, "right", restless = true, talk = {
      { "say", "GREAT BALLS aren't sold here. I've\nasked. Twice." },
    } },
    { "OBJ_EVENT_GFX_BUG_CATCHER", 9, 3, "up", talk = {
      { "say", "My METAPOD is about to evolve!\nI don't take my eyes off it." },
    } },
  }),
  {
    id = "JO_KURTS_HOUSE",
    mapType = INSIDE,
    song = "MUS_RG_FUCHSIA",
    room = { walls = "wooden", width = 13, height = 9 },
    things = {
      { "woodenBookcase", 0, 0 },
      { "woodenWindow", 3, 0 },
      { "painting", 6, 0 },
      { "woodenCupboard", 8, 0 },
      { "woodenSink", 11, 0 },
      { "woodenTable", 6, 4 },
      { "plant", 0, 7 },
      { "plant", 12, 7 },
      { "mat", 3, 8 },
    },
    doors = { { 4, 8, "down", to = TOWN, at = 1 } },
    people = {
      { "kurt", 4, 3, "down", hidden = "KURT_OUT", talk = kurt },
      { "OBJ_EVENT_GFX_LITTLE_GIRL", 10, 4, "left", talk = GIRL },
      { "OBJ_EVENT_GFX_SLOWPOKE", 10, 6, "left", hidden = "SLOWPOKE_AWAY", talk = {
        { "say", "SLOWPOKE: … Yawn?" },
      } },
    },
    signs = {
      { 0, 1, "Books on wood, on metal, and on what\neach POKéMON is afraid of." },
      { 1, 1, "Books on wood, on metal, and on what\neach POKéMON is afraid of." },
      { 6, 1, "A photo: a young PROF. OAK with a\nBALL, and KURT not smiling." },
    },
    scenes = { { var = "WELL", is = 2, steps = HERO } },
  },
  {
    id = "JO_CHARCOAL_KILN",
    mapType = INSIDE,
    song = "MUS_RG_FUCHSIA",
    room = { walls = "oldClay", width = 10, height = 8 },
    things = {
      { "clayStove", 0, 0 },
      { "bales", 2, 0 },
      { "paperWindow", 5, 0 },
      { "oldBooks", 8, 0 },
      { "hearth", 5, 2 },
      { "bales", 0, 4 },
      { "smallPine", 9, 6 },
      { "entrance", 3, 7 },
    },
    doors = { { 4, 7, "down", to = TOWN, at = 5 } },
    people = {
      { "OBJ_EVENT_GFX_BALDING_MAN", 2, 3, "down", name = "master", talk = MASTER },
    },
    signs = {
      { 0, 1, "The kiln. Charcoal takes days to make\nand a moment to spoil." },
      { 8, 1, "“The spirit that watches over ILEX\nFOREST crosses time.”" },
      { 9, 1, "“The spirit that watches over ILEX\nFOREST crosses time.”" },
    },
  },
}
