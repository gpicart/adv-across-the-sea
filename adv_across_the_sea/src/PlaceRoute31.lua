-- Route 31, from the north of Route 30 to Violet City: a pond, tall grass
-- under a ledge, and the hill of DARK CAVE.

-- What the friend of Route 35's officer does with his letter.
local LETTER = {
  { "say", "… Hnuh? A letter? For me?\\p"
    .. "Oh, my friend from GOLDENROD! He says\nI should get up and visit him…\\p"
    .. "Tomorrow, maybe. Take this, you came\na long way." },
  { "item", "ITEM_TM44" },
  { "set", "KENYA_READ" },
  { "say", "It's REST. Nobody knows it better\nthan I do… Zzzz…" },
}

return {
  id = "JO_ROUTE_31",
  mapType = 3, -- a route
  song = "MUS_RG_ROUTE1",
  border = "t",
  grid = [[
    tttttttttttttttttttttttttttttttttttt^^^^^^^^^^
    tttttttttttttttttttttttttttttttttttt^^^^^^^^^^
    ttttttttttttttttttttooooootttttttttt^^^^^^^^^^
    ttttttttttttttttttttooooootttttttttt^^^^^^^^^^
    ,,,,,,,,,,,,,,,,,bttoooooottttttff,,^^^^^^^^^^
    ,,,,,,,,,,,i,,,,,,ttooooootttttt,f,i^^^^^^^^^^
    ,,,,,,,,.........>..,,ffootttttt,,,,,,,,fftttt
    ,,,,,,,,.........>..,,f,ootttttt,,,,,,,,f,tttt
    tttttttttt,,,,,,,>..........,,,,,,,,,,,,,ftttt
    ttttttttttvvv,vvvJ..........,,,,,,,,,,,,,,tttt
    ttttttttttggggggggtt,,,,,,ttb,ttttttgg,,,,tttt
    ttttttttttggggggggttvvv,vvtt,,ttttttgg,,,,tttt
    ttttttttttttgggggg,,gg,,,,tt,,,bttttggggtttttt
    ttttttttttttgggggg,,gg,,,,tt,,,bttttggggtttttt
    ttttttttttttttgg,,gg,,ff,,tt..,,ggggggtttttttt
    ttttttttttttttgg,,gg,,,f,,tt..,,ggggggtttttttt
    tttttttttttttttttttttttttttt..,,tttttttttttttt
    tttttttttttttttttttttttttttt..,,tttttttttttttt
    tttttttttttttttttttttttttttt..,,tttttttttttttt
    tttttttttttttttttttttttttttt..,,tttttttttttttt
  ]],
  things = {
    { "sideGate", 1, 7 }, { "mouth", 38, 5 },
  },
  doors = {
    { 8, 6, "left", to = "JO_ROUTE_31_GATE", at = 2 },
    { 38, 5, "opening", to = "JO_DARK_CAVE_WEST", at = 1 },
  },
  connections = {
    { map = "JO_ROUTE_30", dir = "south", offset = 22 },
  },
  people = {
    { "OBJ_EVENT_GFX_CUT_TREE", 17, 5, "down", name = "cut1" },
    { "OBJ_EVENT_GFX_CUT_TREE", 29, 10, "down", name = "cut2" },
    { "OBJ_EVENT_GFX_BUG_CATCHER", 25, 13, "up", name = "wade", trainer = "wade", sight = 5, talk = {
      { "say", "With six already on your team you can\nstill catch more, you know?\\p"
        .. "The new one goes to your BOX by\nitself. How handy is that?" },
    } },
    { "OBJ_EVENT_GFX_FISHER", 21, 7, "down", name = "sleepy", talk = {
      { "ifSet", "KENYA_READ", yes = {
        { "say", "I sleep better now that I know they\nremember me… Zzzz…" },
        { "stop" },
      } },
      { "ifSet", "KENYA_GIVEN", yes = {
        -- In a save from before the letter was MAIL, he is told of it.
        { "ifSet", "KENYA_LETTER", yes = {
          { "call", "kenyaRead", cases = { LETTER }, no = {
            { "say", "… Hnuh? A letter? For me?\nI don't see any…\\p"
              .. "If it got lost, my friend will write\nit again. He's at GOLDENROD's gate,\\p"
              .. "on the way to ROUTE 35… Zzzz…" },
          } },
        }, no = LETTER },
        { "stop" },
      } },
      { "say", "… Hnuh? Huh?\\pI walked too far looking for POKéMON.\nMy feet hurt, and I'm so sleepy…\\p"
        .. "If I were a wild POKéMON, I'd be\nvery easy to catch… Zzzz…" },
    } },
    { "OBJ_EVENT_GFX_YOUNGSTER", 13, 5, "down", wanders = true, talk = {
      { "say", "I came to see VIOLET CITY's tower.\nIt sways! And it never falls down." },
    } },
    { "OBJ_EVENT_GFX_COOLTRAINER_M", 37, 8, "down", name = "caver", restless = true, talk = {
      { "say", "DARK CAVE…\nIt's so black that I came out again.\\p"
        .. "If a POKéMON could light it up, I'd\nexplore it to the last corner." },
    } },
    { "fruitTree", 20, 7, "down", talk = { { "fruit", "TREE_ROUTE_31", "ITEM_PERSIM_BERRY" } } },
    { "OBJ_EVENT_GFX_ITEM_BALL", 33, 5, "down", name = "ball1", hidden = "ROUTE_31_POTION", found = "ITEM_POTION" },
    { "OBJ_EVENT_GFX_ITEM_BALL", 23, 15, "down", name = "ball2", hidden = "ROUTE_31_BALL", found = "ITEM_POKE_BALL" },
  },
  signs = {
    { 11, 5, "ROUTE 31\nVIOLET CITY to the west" },
    { 35, 5, "DARK CAVE" },
  },
  scenes = {},
}
