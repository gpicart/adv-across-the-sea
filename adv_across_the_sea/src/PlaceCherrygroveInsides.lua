-- The insides of Cherrygrove City.
local TownInsides = require((...):gsub("[^.]+$", "") .. "TownInsides")
local TOWN = "JO_CHERRYGROVE_CITY"

return {
  TownInsides.center("JO_CHERRYGROVE_CENTER", TOWN, 1, 1, {
    { "OBJ_EVENT_GFX_FISHER", 10, 6, "right", talk = {
      { "say", "The PC over there keeps your POKéMON.\\p"
        .. "In KANTO they say that a boy invented\nit. A boy! I can't even turn it on." },
    } },
    { "OBJ_EVENT_GFX_LASS", 4, 7, "down", restless = true, talk = {
      { "say", "It's all free here. All of it!\\p"
        .. "I ask every time, just in case." },
    } },
  }),
  TownInsides.mart("JO_CHERRYGROVE_MART", TOWN, 2, {
    { "ifSet", "BALLS_GIVEN", yes = { { "shop", "cherrygroveBalls" } }, no = {
      { "say", "We're out of POKé BALLS.\nThey should be here soon!" },
      { "shop", "cherrygrove" },
    } },
  }, {
    { "OBJ_EVENT_GFX_COOLTRAINER_M", 6, 5, "right", restless = true, talk = {
      { "ifSet", "BALLS_GIVEN", yes = {
        { "say", "The POKé BALLS came in! Now I can\ncatch what I saw last night." },
      }, no = {
        { "say", "They haven't got a single POKé BALL.\nWhen will they come?" },
      } },
    } },
    { "OBJ_EVENT_GFX_YOUNGSTER", 9, 3, "up", talk = {
      { "say", "A BUG POKéMON poisoned mine with its\nsting. It was fine, and then not.\\p"
        .. "Take an ANTIDOTE with you!" },
    } },
  }),
  {
    id = "JO_CHERRYGROVE_GYM_HOUSE",
    mapType = 8, -- an inside
    song = "MUS_RG_VERMILLION",
    room = { walls = "bright", width = 10, height = 8 },
    things = {
      { "bookcase", 0, 0 },
      { "smallWindow", 3, 0 },
      { "brightTelevision", 5, 0 },
      { "graySink", 7, 0 },
      { "fridge", 9, 0 },
      { "greenTable", 2, 3 },
      { "plant", 9, 6 },
      { "mat", 3, 7 },
    },
    doors = { { 4, 7, "down", to = TOWN, at = 3 } },
    people = {
      { "OBJ_EVENT_GFX_MAN", 2, 3, "down", talk = {
        { "say", "You're training your POKéMON?\nThen you want a GYM.\\p"
          .. "There are eight of them in JOHTO.\nThe nearest is in VIOLET CITY." },
      } },
      { "OBJ_EVENT_GFX_BUG_CATCHER", 7, 5, "down", restless = true, talk = {
        { "say", "When I'm older I'll be a GYM LEADER!\\p"
          .. "I'll only use the best POKéMON, and\nnobody will get my BADGE." },
      } },
    },
    signs = {
      { 0, 1, "“All about GYMS”. Somebody has\nunderlined every page." },
      { 1, 1, "“All about GYMS”. Somebody has\nunderlined every page." },
      { 5, 1, "A battle, seen from very far away.\nWho's winning?" },
    },
  },
  {
    id = "JO_CHERRYGROVE_EVOLUTION_HOUSE",
    mapType = 8,
    song = "MUS_RG_VERMILLION",
    room = { walls = "wooden", width = 10, height = 8 },
    things = {
      { "woodenCupboard", 0, 0 },
      { "woodenWindow", 3, 0 },
      { "map", 5, 0 },
      { "woodenSink", 8, 0 },
      { "woodenTable", 4, 4 },
      { "plant", 0, 6 },
      { "mat", 3, 7 },
    },
    doors = { { 4, 7, "down", to = TOWN, at = 4 } },
    people = {
      { "OBJ_EVENT_GFX_LASS", 3, 4, "right", talk = {
        { "say", "My CATERPIE went stiff one morning.\nI cried all day!\\p"
          .. "It was only a METAPOD. Some POKéMON\nchange when they grow." },
      } },
      { "OBJ_EVENT_GFX_YOUNGSTER", 8, 4, "left", talk = {
        { "say", "It's called evolution!\\p"
          .. "Some do it by growing, some with a\nstone, and some when they are happy." },
      } },
    },
    signs = {
      { 0, 1, "Plates with a CATERPIE on them.\nAnd one with a BUTTERFREE." },
      { 1, 1, "Plates with a CATERPIE on them.\nAnd one with a BUTTERFREE." },
      { 5, 1, "A map of JOHTO, with a red line from\nhere to VIOLET CITY." },
      { 6, 1, "A map of JOHTO, with a red line from\nhere to VIOLET CITY." },
    },
  },
  {
    id = "JO_CHERRYGROVE_GUIDE_HOUSE",
    mapType = 8,
    song = "MUS_RG_VERMILLION",
    room = { walls = "wooden", width = 10, height = 8 },
    things = {
      { "woodenBookcase", 0, 0 },
      { "woodenBookcase", 2, 0 },
      { "painting", 5, 0 },
      { "woodenWindow", 6, 0 },
      { "stove", 9, 0 },
      { "woodenTable", 3, 3 },
      { "plant", 9, 6 },
      { "mat", 3, 7 },
    },
    doors = { { 4, 7, "down", to = TOWN, at = 5 } },
    people = {
      { "OBJ_EVENT_GFX_OLD_MAN_1", 2, 4, "down", name = "guide", hidden = "GUIDE_OUTSIDE", talk = {
        { "say", "GUIDE: Ah, it's you! When I was young\nI travelled a lot, like you.\\p"
          .. "What I know now I learnt on the road.\nMostly, to bring good shoes." },
      } },
    },
    signs = {
      { 0, 1, "“A hundred walks in JOHTO”.\nHe has done them all, twice." },
      { 1, 1, "“A hundred walks in JOHTO”.\nHe has done them all, twice." },
      { 2, 1, "Jars with sand from every beach." },
      { 3, 1, "Jars with sand from every beach." },
      { 5, 1, "A painting of the sea.\nIt's signed “GUIDE”." },
    },
  },
}
