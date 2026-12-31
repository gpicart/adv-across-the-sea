-- Route 38, from Ecruteak City's gate to the MOOMOO FARM's road: tall grass
-- above, and a way below for who has no time.
return {
  id = "JO_ROUTE_38",
  mapType = 3, -- a road
  song = "MUS_RG_ROUTE24",
  border = "t",
  grid = [[
    tttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttt
    tt,]FFFFFFFFFFFFtttttttttttttttttttttttttttt
    tt,]..........,,tttttttttttttttttttttttttttt
    tt,]..tttttttt,,bbbbbbbbbbtttttttttttttttttt
    tt,]..tttttttt,,,,,,,,,,,,tttttttttttttttttt
    tt,]..gggggggg,,,,tttttt,,bbbbbbbbtttttttttt
    tt,]..gggggggg,,,,tttttt,,,,,,,,,,tttttttttt
    ,,,]..ttggttttttgggggggggggggg,ff,,,,,,,,,,,
    FFFF..ttggttttttgggggggggggggg,,,i,,,,,,,,,,
    ......ttgg<,,,FFFFFFFFFFFFFFFF......,,,,,,,,
    ......ttgg<,ff[.....................,,,,,,,,
    .......>gg<,f,[...................,,,,,,,,,,
    .......>gg<,,,FF..FFFFFFFFFF..FFFFFFFFFFFFFF
    FFF]...>gg<,,,,,,,,,,>..,,ff,,tttttttttttttt
    ,,,].i.>ggLvvvvvvvvvvJ..bbbbbbtttttttttttttt
    tt,]...>,,,,............tttttttttttttttttttt
    tt,]VVVJ,,,,..FFFFFFFFFFtttttttttttttttttttt
    tt,]..........[,f,tttttttttttttttttttttttttt
    tt,]FFFFFFFFFF[,,ftttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttt
  ]],
  connections = {
    { map = "JO_ROUTE_39", dir = "west", offset = 0 },
  },
  things = {
    { "sideGate", 35, 12 },
  },
  doors = {
    { 35, 11, "right", to = "JO_ROUTE_38_GATE", at = 1 },
  },
  people = {
    { "OBJ_EVENT_GFX_YOUNGSTER", 12, 17, "right", name = "toby", trainer = "toby", sight = 3, talk = {
      { "say", "I train in CIANWOOD to teach my\nPOKéMON how to FLY." },
    } },
    { "OBJ_EVENT_GFX_LASS", 15, 5, "down", name = "dana", trainer = "dana", sight = 3, talk = {
      { "say", "Do you want to know something good?\\pThe milk of MOOMOO FARM tastes like\n"
        .. "no other." },
    } },
    { "OBJ_EVENT_GFX_SAILOR", 24, 7, "up", name = "harry", trainer = "harry", sight = 4, talk = {
      { "say", "All over the world there are people\nwho live happily with their POKéMON." },
    } },
    { "OBJ_EVENT_GFX_BOY", 4, 3, "right", name = "chad", trainer = "chad", sight = 4, talk = {
      { "say", "I have so many exams that I hardly\nsee my POKéMON.\\p"
        .. "So when we do battle, I give it all\nI've got." },
    } },
    { "OBJ_EVENT_GFX_BEAUTY", 19, 11, "right", name = "valerie", trainer = "valerie", sight = 4, talk = {
      { "say", "Just looking at POKéMON calms me\ndown. Doesn't it happen to you?" },
    } },
    { "OBJ_EVENT_GFX_BEAUTY", 5, 10, "up", name = "olivia", trainer = "olivia", sight = 3, talk = {
      { "say", "MOOMOO MILK is good for your skin and\nfor your health.\\p"
        .. "It's a pity that so few bottles\nare left!" },
    } },
    { "fruitTree", 12, 12, "down", name = "tree", talk = { { "fruit", "TREE_ROUTE_38", "ITEM_LEPPA_BERRY" } } },
  },
  signs = {
    { 33, 9, "ROUTE 38\nOLIVINE CITY - ECRUTEAK CITY" },
    { 5, 15, "TIPS FOR TRAINERS\\pDon't want your POKéMON to evolve?\\p"
      .. "Press the B BUTTON while it changes.\nIt will be startled, and stop." },
  },
  scenes = {},
}
