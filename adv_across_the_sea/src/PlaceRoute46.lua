-- Route 46, from the foot of Route 45 to the house of Route 29: whoever comes
-- down by the ledges cannot go back up.
local function hunter(who, name, x, y, facing, sight, says, more)
  local row = { who, x, y, facing, name = name, trainer = name, sight = sight, talk = { { "say", says } } }
  for key, value in pairs(more or {}) do row[key] = value end
  return row
end

local function ball(x, y, name, hidden, item)
  return { "OBJ_EVENT_GFX_ITEM_BALL", x, y, "down", name = name, hidden = hidden, found = item }
end

return {
  id = "JO_ROUTE_46",
  mapType = 3, -- a road
  song = "MUS_RG_ROUTE24",
  border = "t",
  grid = [[
    ^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^
    ^^^^^^,,,,^^^^^^^^..
    ^^^^^^,,,,^^^^^^^^..
    ^^^^^^,,,,,,,,......
    ^^^^^^,,,,,,,,......
    ^^^^^^^^^^^^,,,,,,,,
    ^^^^^^^^^^^^,,,,,,,,
    tttt^^^^^^^^,,,,^^^^
    tttt^^^^^^^^vvvv^^^^
    ,,..,,,,<,,,,,,,^^^^
    ,,..,,,,<,,,,,,,^^^^
    ,,..,,^^^^,,^^^^^^^^
    ,,..,,^^^^vv^^^^^^^^
    tt..^^^^^^,,^^^^^^^^
    tt..^^^^^^,,^^^^^^^^
    tt..^^^^^^,,,,^^^^^^
    ttvv^^^^^^,,,,^^^^^^
    ttgggg<,,,,,,,^^^^^^
    ttgggg<,,,,,,,^^^^^^
    ttgggg<,,,,,,,^^^^^^
    ttggggLvvvvvvv^^^^^^
    ttttgggggggggg^^^^^^
    ttttgggggggggg^^^^^^
    ttttgg,,,,gggg^^^^^^
    ttttgg,,,igggg^^^^^^
    tttt,,,...,,ggtttttt
    tttt,,,...,,ggtttttt
    tttttt,...,,tttttttt
    tttttt,...,,tttttttt
    ttttxx....xxtttttttt
    ttttxx....xxtttttttt
    tttt,,,,,,,,tttttttt
    tttt,,,,,,,,tttttttt
    tttt,,,,,,,,tttttttt
    tttt,,,,,,,,tttttttt
    tttt,,,,,,,,tttttttt
    tttt,,,,,,,,tttttttt
    tttt,,,,,,,,tttttttt
    tttt,,,,,,,,tttttttt
  ]],
  -- The mountains of ROUTE 45, which goes by, are around its upper half.
  past = { { "^", 0, -12, 20, 12 }, { "^", 20, 18, 12, 10 } },
  connections = { { map = "JO_ROUTE_45", dir = "east", offset = -72 } },
  things = { { "mouth", 14, 5 }, { "gateBehind", 5, 41 }, { "gateLightBehind", 6, 33 } },
  doors = {
    { 7, 33, "down", to = "JO_ROUTE_46_GATE", at = 2 },
    { 14, 5, "opening", to = "JO_DARK_CAVE_WEST", at = 3 },
    { 8, 33, "down", to = "JO_ROUTE_46_GATE", at = 2, aside = true },
  },
  people = {
    hunter("OBJ_EVENT_GFX_HIKER", "bailey", 12, 19, "left", 2,
      "It's over, and I don't mind. We of the\nmountain are like that."),
    hunter("OBJ_EVENT_GFX_CAMPER", "ted", 4, 14, "up", 2,
      "I did what I could, and it wasn't\nenough. No excuses!"),
    hunter("OBJ_EVENT_GFX_PICNICKER", "erin", 2, 13, "down", 2,
      "I've been to many GYMS, but the one of\nGOLDENROD is my favorite.\\p"
        .. "It's full of flowers! And of crying,\nif you beat the LEADER."),
    { "fruitTree", 7, 5, "down", name = "tree1", talk = { { "fruit", "TREE_ROUTE_46_A", "ITEM_ORAN_BERRY" } } },
    { "fruitTree", 8, 6, "down", name = "tree2", talk = { { "fruit", "TREE_ROUTE_46_B", "ITEM_CHERI_BERRY" } } },
    ball(1, 15, "ball1", "ROUTE_46_X_SPEED", "ITEM_X_SPEED"),
  },
  signs = { { 9, 27, "ROUTE 46\nThe mountain is ahead" } },
  scenes = {},
}
