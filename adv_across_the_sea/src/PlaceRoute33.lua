-- Route 33, a short way in the rain from Union Cave to Azalea Town.
return {
  id = "JO_ROUTE_33",
  mapType = 3, -- a route
  weather = 3, -- rain
  song = "MUS_RG_ROUTE3",
  border = "t",
  grid = [[
    ^^^^^^^^^^^^^^^^tttt
    ^^^^^^^^^^^^^^^^tttt
    ^^^^^^^^^^^^^^^^tttt
    ^^^^^^^^^^^^^^^^tttt
    tttttttt^^^^^^^^tttt
    tttttttt^^^^^^^^tttt
    ^^tttttt^^^^^^^^tttt
    ^^tttttt^^^^^^^^tttt
    tttttttt^^^^^^^^^^tt
    tttttttt^^^^^^^^^^tt
    tttttt,,<f,,,,^^^^^^
    tttttt,,<,,i,f^^^^^^
    tt^^,,,,<,,,,,^^^^^^
    tt^^,,ffLvvvv,^^^^^^
    ..........,,,,,,^^^^
    ..........,,,,ff^^^^
    ttttttggggggf,,f^^^^
    ttttttgggggg,,,,^^^^
    tttttttttttttttt^^^^
    tttttttttttttttt^^^^
  ]],
  things = {
    { "mouth", 11, 9 },
  },
  doors = {
    { 11, 9, "opening", to = "JO_UNION_CAVE_1F", at = 2 },
  },
  connections = {
    { map = "JO_AZALEA_TOWN", dir = "west", offset = -4 },
  },
  people = {
    { "OBJ_EVENT_GFX_HIKER", 6, 13, "down", name = "anthony", trainer = "anthony", sight = 3, talk = {
      { "say", "Did you see a DUNSPARCE? I caught one\nin the dark.\\p"
        .. "Out here in the light… What a face!" },
    } },
    { "OBJ_EVENT_GFX_LASS", 13, 16, "down", restless = true, talk = {
      { "say", "Phew… I'm out of the cave at last.\\p"
        .. "It goes down and down! I gave up\nbefore I saw the end of it." },
    } },
    { "fruitTree", 14, 16, "down", talk = { { "fruit", "TREE_ROUTE_33", "ITEM_PECHA_BERRY" } } },
  },
  signs = { { 11, 11, "ROUTE 33\nAZALEA TOWN to the west" } },
  scenes = {},
}
