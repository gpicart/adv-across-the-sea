-- The foot of MT. SILVER: a CENTER, a lake, and the mouth of its cave.
return {
  id = "JO_MT_SILVER",
  mapType = 3, -- a road
  song = "MUS_RG_VICTORY_ROAD",
  border = "^",
  grid = [[
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^....tt^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^.i..tt^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^..,,tt^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^..,,tt^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^,,ggtt^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^,,ggtt^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^ttggggtt^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^ttggggtt^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^ttttgg<,....<,,,,,tt^^^^^^
    ^^^^^^^^^^^^^^ttttgg<,....Lvv.vvtt,,,,^^
    ^^^^^^^^^^^^^^ttttgg<,,,,,,,,,,,tt,btttt
    ^^^^^^^^^^^^^^ttttggLvv.vvvv,,,,tt,btttt
    ^^^^tttt,,,>,,oooo,,gg,,ggggtt,,bb,btttt
    ^^^^tttt,,,>,,oooo,,gg,,ggggttb,,,,btttt
    ^^^^,,,,,,,>ggooooootttt,,,,tttt,,tttttt
    ^^^^v,vvvvvJggoooooottttv.vvttttvvtttttt
    ^^^^gggg,,ggggggoooooooo,,,,gg<,ggtttttt
    ^^^^gggg,,ggggggoooooooo,,,,gg<,ggtttttt
    ^^^^^^^^^^^^^^^^^^^^^^^^^^ttgg<,,,,>,,gg
    ^^^^^^^^^^^^^^^^^^^^^^^^^^ttggLvvvvJ,,gg
    ^^^^^^^^^^^^^^^^^^^^^^^^^^tt,,gggg,,gg^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^tt,,gggg,,gg^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
  ]],
  connections = { { map = "JO_ROUTE_28", dir = "east", offset = 16 } },
  things = { { "center", 22, 19 }, { "mouth", 18, 11 } },
  doors = {
    { 24, 19, "door", to = "JO_MT_SILVER_CENTER", at = 1 },
    { 18, 11, "opening", to = "JO_MT_SILVER_1F", at = 1 },
  },
  people = {
    { "OBJ_EVENT_GFX_CUT_TREE", 34, 23, "down", name = "cut1" },
    { "OBJ_EVENT_GFX_CUT_TREE", 31, 24, "down", name = "cut2" },
  },
  signs = { { 17, 13, "MT. SILVER" } },
  buried = { { 9, 25, "ITEM_FULL_RESTORE", hidden = "MT_SILVER_HIDDEN_RESTORE" } },
  scenes = {},
}
