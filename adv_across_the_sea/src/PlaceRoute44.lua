-- Route 44, from Mahogany Town to the ICE PATH: ponds and trees below, and
-- above them the way that comes back from the cave's mouth.
local function hunter(who, name, x, y, facing, sight, says, more)
  local row = { who, x, y, facing, name = name, trainer = name, sight = sight, talk = { { "say", says } } }
  for key, value in pairs(more or {}) do row[key] = value end
  return row
end

local function ball(x, y, name, hidden, item)
  return { "OBJ_EVENT_GFX_ITEM_BALL", x, y, "down", name = name, hidden = hidden, found = item }
end

return {
  id = "JO_ROUTE_44",
  mapType = 3, -- a road
  song = "MUS_RG_ROUTE24",
  border = "^",
  grid = [[
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^tttt,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,tttttttttt^^^^^^
    ^^^^^^^^^^tttt,,,,,,,,,,bbbbbb,,,,,,,,,,,,,,tttttttttt^^^^^^
    ^^^^^^^^,,,,,,,,,bttttttttttttoooooooooooo,,,,tt,,,,,,^^^^^^
    ^^^^^^^^,,,,,,,,,bttttttttttttoooooooooooo,,,,tt,,,,,,^^^^^^
    tttttttt,,,,ttttttttttttttttttttttoooooooooo,,<,....,,^^^^^^
    tttttttt,,,,ttttttttttttttttttttttoooooooooo,,<,..,,,i^^^^^^
    ..........,,bbbbttttttttooooggggggggoooooott,,<,..b,,,,,,,^^
    ..........,,,,,bttttttttooooggggggggoooooott,,<,..bvvvvvvv^^
    ^^^^..i.......,bbbttttoooooottttttttttttttbb,,<,..,,,,,,,,^^
    ^^^^..........,,,bttttooooootttttttttttttt,,,,<,..,,,,,,,,^^
    ^^^^oooooo........,,oooooooottttttttttttbb....<,..,,,,^^^^^^
    ^^^^oooooo........,,oooooooottttttttttttb,....Lvv.vvvv^^^^^^
    ^^^^^^oooooooo......................................,,^^^^^^
    ^^^^^^oooooooo......................................,,^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
  ]],
  connections = {
    { map = "JO_MAHOGANY_TOWN", dir = "west", offset = -6 },
  },
  things = { { "mouth", 56, 7 } },
  doors = { { 56, 7, "opening", to = "JO_ICE_PATH_1F", at = 1 } },
  people = {
    hunter("OBJ_EVENT_GFX_FISHER", "wilton", 35, 3, "down", 1,
      "That POLIWAG… It was five meters\nlong, I tell you. Five!"),
    hunter("OBJ_EVENT_GFX_FISHER", "edgar", 19, 13, "right", 1,
      "A hundred wins and a hundred and one\nlosses. I'll rest from battles today."),
    hunter("OBJ_EVENT_GFX_YOUNGSTER", "phil", 10, 9, "down", 3,
      "ARTICUNO, ZAPDOS and MOLTRES are the\nthree birds of legend.\\p"
        .. "But they say that there are others…", { restless = true }),
    hunter("OBJ_EVENT_GFX_POKE_MANIAC", "zach", 43, 2, "down", 3,
      "One of an odd color must be worth a\nlot, right? …It isn't?", { restless = true }),
    hunter("OBJ_EVENT_GFX_YOUNGSTER", "vance", 51, 5, "down", 2,
      "Flying over the ponds is lovely.\nFalling into them, not so much."),
    hunter("OBJ_EVENT_GFX_COOLTRAINER_M", "allen", 41, 15, "left", 5,
      "All those BADGES! Now I see why.\\p"
        .. "MORTY of ECRUTEAK beat me badly.\nIs he still training?"),
    hunter("OBJ_EVENT_GFX_COOLTRAINER_F", "cybil", 31, 14, "left", 5,
      "I fought and fought until I became\nwhat I am. It's the only way."),
    { "fruitTree", 9, 5, "down", name = "tree", talk = { { "fruit", "TREE_ROUTE_44", "ITEM_RAWST_BERRY" } } },
    ball(30, 8, "ball1", "ROUTE_44_REVIVE", "ITEM_MAX_REVIVE"),
    ball(45, 4, "ball2", "ROUTE_44_ULTRA_BALL", "ITEM_ULTRA_BALL"),
    ball(14, 9, "ball3", "ROUTE_44_REPEL", "ITEM_MAX_REPEL"),
  },
  buried = { { 32, 9, "ITEM_ELIXIR", hidden = "ROUTE_44_HIDDEN_ELIXIR" } },
  signs = {
    { 53, 7, "The ICE PATH is right ahead" },
    { 6, 10, "ROUTE 44\nMAHOGANY TOWN - BLACKTHORN CITY" },
  },
  scenes = {},
}
