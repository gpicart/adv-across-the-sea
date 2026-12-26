-- Route 39, with the MOOMOO FARM and its MILTANK, down to Olivine City.
local function cow(x, y, name)
  return { "miltank", x, y, "down", name = name, talk = {
    { "cry", "MILTANK" },
    { "say", "MILTANK: Mooo!" },
  } }
end

return {
  id = "JO_ROUTE_39",
  mapType = 3, -- a road
  song = "MUS_RG_ROUTE24",
  border = "t",
  grid = [[
    tttttttttttttttttttttttt
    tttttttttttttttttttttttt
    tt,,,,,,,,,,FFF,tttttttt
    tt,,,,,,,,,,,,,]tttttttt
    tt,,,,,,,,,,,,,]tttttttt
    tt,,,,,,,,,,,,,]tttttttt
    tt.............]..,,[,tt
    ttFFFFFF.....iFF..,,[,tt
    tt................,,[,,,
    tt................,iFFFF
    ttFFFFFF....FFFF........
    tt[............]........
    tt[.,,,,,,,,,,.]........
    tt[.,ff,,,,,,,.]........
    tt[.,,,,,,,,,,.]..,,FFFF
    tt[.,,,,,,ff,,.]..,,[,,,
    tt[.,,,f,,,,,,.]..,,[,tt
    tt[.,,,,,,,,,,.]..,,[,tt
    tt[............]..,,[,tt
    ttFFFFFFFFFFFFFF..,,[,tt
    ttttttttttttff,,..,,[,tt
    tttttttttttt,,f,..,,[,tt
    ttttttttgg<,......ff[,tt
    ttttttttgg<,......f,[,tt
    ttttttttgg<,..,,,,tttttt
    ttttttttggLv..vvvvtttttt
    ttttttttgg<,..,,,,tttttt
    ttttttttggLv..vvvvtttttt
    ttttttttgg<,..,,,,tttttt
    ttttttttggLv..vvvvtttttt
    ttttttbb,,,,,,,,fftttttt
    ttttttb,,,,,,,,,f,tttttt
    ttttttb,,,,,,,,,f,tttttt
    tttttt,,,i,,,,,,,ftttttt
    tttttt............tttttt
    tttttt............tttttt
    ttttttFFFFFF....[Ftttttt
    tttttt,,,,,]....[,tttttt
  ]],
  connections = {
    { map = "JO_ROUTE_38", dir = "east", offset = 0 },
    { map = "JO_OLIVINE_CITY", dir = "south", offset = -6 },
  },
  things = {
    { "barn", 2, 5 }, { "farmHome", 8, 5 },
  },
  doors = {
    { 4, 5, "opening", to = "JO_MOOMOO_BARN", at = 1 },
    { 9, 5, "door", to = "JO_MOOMOO_FARMHOUSE", at = 1 },
  },
  people = {
    cow(7, 14, "cow1"), cow(10, 13, "cow2"), cow(8, 17, "cow3"), cow(12, 15, "cow4"),
    { "OBJ_EVENT_GFX_BOY", 17, 9, "left", name = "norman", trainer = "norman", sight = 4, talk = {
      { "say", "Each POKéMON can do something else.\\p"
        .. "It's the same with people. Everybody\nhas something in them." },
    } },
    { "OBJ_EVENT_GFX_WOMAN_1", 15, 21, "right", name = "ruth", trainer = "ruth", sight = 3, talk = {
      { "say", "Have you heard of baby POKéMON?\nThey must be adorable!" },
    } },
    { "OBJ_EVENT_GFX_GENTLEMAN", 14, 24, "left", name = "derek", trainer = "derek", sight = 3, talk = {
      { "say", "You go on about your POKéMON? Well,\nI'm not listening!\\p"
        .. "We FANS never listen to somebody\nelse's bragging." },
    } },
    { "OBJ_EVENT_GFX_SAILOR", 17, 31, "left", name = "eugene", trainer = "eugene", sight = 3, talk = {
      { "say", "I found my POKéMON in lands far away.\nOn long trips they keep me company." },
    } },
    { "OBJ_EVENT_GFX_WOMAN_3", 8, 24, "right", name = "jaime", trainer = "jaime", sight = 4, talk = {
      { "say", "I met my MEOWTH right here, one night.\\p"
        .. "It loves it when we train on this\nroad. I don't know why!" },
    } },
    { "fruitTree", 13, 5, "down", name = "tree", talk = { { "fruit", "TREE_ROUTE_39", "ITEM_ORAN_BERRY" } } },
  },
  buried = { { 9, 15, "ITEM_NUGGET", hidden = "ROUTE_39_HIDDEN_NUGGET" } },
  signs = {
    { 13, 7, "MOOMOO FARM\nFresh milk, straight from the MILTANK" },
    { 19, 9, "TIPS FOR TRAINERS\\pA MILTANK that is well fed gives milk\nto the whole region.\\p"
      .. "It loves BERRIES of any kind." },
    { 9, 33, "ROUTE 39\nOLIVINE CITY - ECRUTEAK CITY" },
  },
  scenes = {},
}
