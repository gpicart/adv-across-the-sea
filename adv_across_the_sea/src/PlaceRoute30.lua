-- Route 30, north of Cherrygrove City: the house where they give BERRIES, a
-- pond, and MR. POKéMON's at the end of a path to the right.  Further north
-- two boys are fighting in the middle of the road until Elm has his EGG.
local function busy(who, y, facing, talk)
  return { who, 7, y, facing, name = "road" .. y, hidden = "ROAD_QUIET", talk = talk }
end

local function fights(species)
  return { { "cry", species }, { "say", "It doesn't take its eyes off\nthe other one." } }
end

return {
  id = "JO_ROUTE_30",
  mapType = 3, -- a route
  song = "MUS_RG_ROUTE1",
  border = "t",
  grid = [[
    tttttt..,,ttttttttbbbbbbtt
    tttttt..,,tttttttt,,,,,,tt
    tttttt..,,tttttttt,,,,,,tt
    ttttttVV,,tttttttt,,,,,btt
    tttttt..,,tt,,,,,,,,,,,btt
    tttttt..,,tt,,,,,i,,,,,btt
    ttgg,,..,,,,,,,,,,,,,,tttt
    ttgg,,..,bb,,,,,,,,,fftttt
    ttgg,,..bbtt,,,,f,,,f,tttt
    ttgg,,..bbtt,,,,ff,,,,tttt
    ttgg,,..tttttt,,,,,,tttttt
    ttggvvVVtttttt,,,,,,tttttt
    ttgggg..ttttttttggggggtttt
    ttgggg..ttttttttggggggtttt
    tt,,gg..ttttttggttggggtttt
    tt,,gg..ttttttggttggggtttt
    ttttgg..,,tttt,,ttttggtttt
    ttttggVVvvtttt,,ttttggtttt
    ttttgg..,,ttggttttggggtttt
    ttttgg..,,ttggttttggggtttt
    tttt,,..ffttggtt,,,,tttttt
    tttt,i..,fttggtt,,,,tttttt
    tttt,,..tttt,,ggggtttttttt
    tttt,,..tttt,,ggggtttttttt
    tttt,,...,ttttgg,,tttttttt
    ttttvvv..,ttttgg,,tttttttt
    tttt,,..ggtttttt,,tttttttt
    tttt,,..ggtttttt,,tttttttt
    tttt,,..ggggtt,,..tttttttt
    tttt,,..ggggtt,i..tttttttt
    tttt,,..,,,,f,....,,tttttt
    tttt,,..,,,,ff....,,tttttt
    tttt............ggggtttttt
    tttt............ggggtttttt
    tttt..tttt,,ggggggtttttttt
    tttt..tttt,,ggggggtttttttt
    tttt..tt,,,,,,ggggtttttttt
    ttttVVtt,,,,,,ggggtttttttt
    tttt..,,,,,,,,ggooootttttt
    tttt..,,,,,,,,ggooootttttt
    tttt..........,,ooootttttt
    tttt..........,,ooootttttt
    tttttttt,,,,..,,ooootttttt
    tttttttt,,,i..,,,,,,tttttt
    tttttttt......,,tttttttttt
    tttttttt......,,tttttttttt
    tttttttt..,,,,ggtttttttttt
    ttttttttVVvvvvggtttttttttt
    tttttttt..ggggggtttttttttt
    tttttttt..ggggggtttttttttt
    tttttttt..tttttttttttttttt
    tttttttt..tttttttttttttttt
    tttttttt..tttttttttttttttt
    tttttttt..tttttttttttttttt
  ]],
  things = {
    { "home", 8, 39 }, { "ochreHome", 18, 5 },
  },
  doors = {
    { 9, 39, "door", to = "JO_BERRY_HOUSE", at = 1 },
    { 19, 5, "door", to = "JO_MR_POKEMONS_HOUSE", at = 1 },
  },
  connections = {
    { map = "JO_CHERRYGROVE_CITY", dir = "south", offset = -16 },
    { map = "JO_ROUTE_31", dir = "north", offset = -22 },
  },
  people = {
    { "OBJ_EVENT_GFX_CUT_TREE", 10, 6, "down", name = "cut1" },
    busy("OBJ_EVENT_GFX_YOUNGSTER", 26, "up", { { "say", "What? This is a big fight!\nLeave me alone!" } }),
    busy("rattata", 25, "up", fights("RATTATA")),
    busy("OBJ_EVENT_GFX_PIDGEY", 24, "down", fights("PIDGEY")),
    { "OBJ_EVENT_GFX_BOY", 7, 23, "down", name = "mikeyBusy", hidden = "ROAD_QUIET" },
    { "OBJ_EVENT_GFX_YOUNGSTER", 4, 28, "right", name = "joey", hidden = "ROAD_BUSY", trainer = "joey", sight = 3,
      talk = {
        { "say", "Do I need more POKéMON to win?\\p"
          .. "No! My RATTATA is in the top\npercentage of RATTATA!" },
      } },
    { "OBJ_EVENT_GFX_BOY", 7, 23, "down", name = "mikey", hidden = "ROAD_BUSY", trainer = "mikey", sight = 1,
      talk = {
        { "say", "Being a good TRAINER is hard work.\\p"
          .. "I'll fight everybody who goes by.\nOne of them has to lose!" },
      } },
    { "OBJ_EVENT_GFX_BUG_CATCHER", 3, 7, "right", name = "don", trainer = "don", sight = 4, talk = {
      { "say", "I ran out of POKé BALLS just when I\nsaw one I didn't have.\\p"
        .. "Always bring more than you need." },
    } },
    { "OBJ_EVENT_GFX_YOUNGSTER", 9, 30, "down", name = "walker", wanders = true, talk = {
      { "ifIs", "ELM", 2, yes = {
        { "say", "MR. POKéMON's? Keep going north, and\nthen to the right." },
      }, no = {
        { "say", "Everybody is fighting up there.\nIt looks fun! You should try." },
      } },
    } },
    { "OBJ_EVENT_GFX_COOLTRAINER_F", 4, 13, "right", talk = {
      { "say", "I'm not one of them. But if a TRAINER\nlooks you in the eyes…\\pGet ready!" },
    } },
    { "fruitTree", 7, 39, "down", talk = { { "fruit", "TREE_ROUTE_30", "ITEM_CHERI_BERRY" } } },
    { "fruitTree", 13, 5, "down", name = "tree2", talk = { { "fruit", "TREE_MR_POKEMON", "ITEM_PECHA_BERRY" } } },
    { "OBJ_EVENT_GFX_ITEM_BALL", 10, 35, "down", hidden = "ROUTE_30_ANTIDOTE", found = "ITEM_ANTIDOTE" },
  },
  buried = { { 16, 9, "ITEM_POTION", hidden = "ROUTE_30_HIDDEN_POTION" } },
  signs = {
    { 11, 43, "ROUTE 30\nVIOLET CITY - CHERRYGROVE CITY" },
    { 15, 29, "MR. POKéMON'S HOUSE\nThat way, to the right!" },
    { 17, 5, "MR. POKéMON'S HOUSE" },
    { 5, 21, "TRAINER TIPS\\pHands off other people's POKéMON!\\p"
      .. "Throw your POKé BALLS only at\nwild ones." },
  },
  scenes = {},
}
