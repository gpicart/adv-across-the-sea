-- Route 42, from Ecruteak City's gate to Mahogany Town: two ponds to go over
-- with SURF, and the three mouths of MT. MORTAR.
local function hunter(who, name, x, y, facing, sight, says)
  return { who, x, y, facing, name = name, trainer = name, sight = sight, talk = { { "say", says } } }
end

local function tree(x, y, name, item)
  return { "fruitTree", x, y, "down", name = name:lower(), talk = { { "fruit", name, item } } }
end

-- It is seen for the second time, on its way east.
local SUICUNE = {
  { "walk", "player", "look right", "!", "wait" },
  { "cry", "SUICUNE" },
  { "walk", "suicune", "look left", "wait", "wait", "wait" },
  { "sound", "SE_WARP_OUT" },
  { "walk", "suicune", "leap up", "leap up", "leap up", "leap right", "leap right", "leap right" },
  { "leave", "suicune" },
  { "set", "SUICUNE_OFF_ROUTE_42" },
  { "var", "BEASTS", 4 },
  { "say", "It looked at you, and it ran away\nover the water…" },
}

return {
  id = "JO_ROUTE_42",
  mapType = 3, -- a road
  song = "MUS_RG_ROUTE24",
  border = "t",
  grid = [[
    tttttttttttttt^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    tttttttttttttt^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    tttttttttttttt^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    tttttttttttttt^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    tttttttttttttt^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    tttttttttttttt^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    tttttttttttt^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    tttttttttttt^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ttttttttttttbb,,^^^^^^oooo^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^..........
    ttttttttttttbb,i^^^^^^oooo^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^..........
    ,,,,,,,,,,bb........ffoooooo^^^^^^^^^^^^oooooooo^^^^^^^^^^............
    ,,,,,,,,,,bb........f,oooooo^^^^^^^^^^^^oooooooo^^^^^^^^^^............
    ,,,,,,,,..........,,,,oooooo^^^^^^^^^^^^,,oooooooo,,,,........i,^^^^^^
    ,,,,,,,,..........,,ffoooooo^^^^^^^^^^^^,,oooooooof,,i........,,^^^^^^
    ,,,,,,,,,,..i.....bboooo^^oo,,f,,,......,foo^^oo,,,,............^^^^^^
    bbbbbbbbb,........bboooo^^oo,f,f,,......f,oo^^oo,ff,............^^^^^^
    tttttttttttt....bbtt^^oooooo,,,,,,,,,bttttoooo^^^^^^^^gggggggg^^^^^^^^
    tttttttttttt....bbtt^^oooooo,,bb,bbbbbtttt,,oo^^^^^^^^gggggggg^^^^^^^^
    ttttttttttttttttttttttoooooo^^bb,,,,bbbbtttt^^^^^^^^^^^^^^^^^^^^^^^^^^
    tttttttttttttttttttttt,,,,,,^^bbb,f,,,,btttt^^^^^^^^^^^^^^^^^^^^^^^^^^
    ttttttttttttttttttttttttttttttttbb,f,f,btttt^^^^^^^^^^^^^^^^^^^^^^^^^^
    ttttttttttttttttttttttttttttttttbb,,,,,btttt^^^^^^^^^^^^^^^^^^^^^^^^^^
  ]],
  -- The mountain of MAHOGANY TOWN goes on around this end, among the trees.
  past = { { "^", 58, 22, 24, 12 }, { "^", 58, -12, 24, 12 } },
  connections = {
    { map = "JO_MAHOGANY_TOWN", dir = "east", offset = -2 },
  },
  things = {
    { "sideGate", 1, 14 }, { "mouth", 18, 9 }, { "mouth", 36, 13 }, { "mouth", 54, 11 },
  },
  doors = {
    { 8, 13, "left", to = "JO_ROUTE_42_GATE", at = 2 },
    { 18, 9, "opening", to = "JO_MT_MORTAR_1F", at = 1 },
    { 36, 13, "opening", to = "JO_MT_MORTAR_1F", at = 2 },
    { 54, 11, "opening", to = "JO_MT_MORTAR_1F", at = 3 },
  },
  people = {
    { "OBJ_EVENT_GFX_CUT_TREE", 32, 17, "down", name = "cut1" },
    hunter("OBJ_EVENT_GFX_FISHER", "tully", 48, 14, "left", 1,
      "I want to be the CHAMPION using only\nwhat I fish. That's the best part!"),
    hunter("OBJ_EVENT_GFX_HIKER", "benjamin", 59, 13, "up", 3,
      "Lost? Look up at the sky.\nIt's so big that you forget!"),
    hunter("OBJ_EVENT_GFX_POKE_MANIAC", "shane", 55, 12, "left", 4,
      "A POKéDEX? Then you've seen really\nrare ones! Show me. Please?"),
    { "suicune", 34, 20, "left", name = "suicune", hidden = "SUICUNE_OFF_ROUTE_42" },
    tree(35, 20, "TREE_ROUTE_42_A", "ITEM_PINK_APRICORN"),
    tree(36, 20, "TREE_ROUTE_42_B", "ITEM_GREEN_APRICORN"),
    tree(37, 20, "TREE_ROUTE_42_C", "ITEM_YELLOW_APRICORN"),
    { "OBJ_EVENT_GFX_ITEM_BALL", 14, 8, "down", name = "ball1", hidden = "ROUTE_42_ULTRA_BALL",
      found = "ITEM_ULTRA_BALL" },
    { "OBJ_EVENT_GFX_ITEM_BALL", 41, 12, "down", name = "ball2", hidden = "ROUTE_42_SUPER_POTION",
      found = "ITEM_SUPER_POTION" },
  },
  buried = { { 24, 15, "ITEM_MAX_POTION", hidden = "ROUTE_42_HIDDEN_POTION" } },
  signs = {
    { 53, 13, "MT. MORTAR\nThree mouths, one mountain." },
    { 12, 14, "ROUTE 42\nECRUTEAK CITY - MAHOGANY TOWN" },
    { 15, 9, "MT. MORTAR\nWaterfalls inside!" },
    { 62, 12, "ROUTE 42\nECRUTEAK CITY - MAHOGANY TOWN" },
  },
  scenes = { { cells = { { 32, 18 } }, var = "BEASTS", is = 3, steps = SUICUNE } },
}
