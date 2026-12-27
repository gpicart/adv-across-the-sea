-- Route 28, from the gate of the POKéMON LEAGUE to the foot of MT. SILVER.
return {
  id = "JO_ROUTE_28",
  mapType = 3, -- a road
  song = "MUS_RG_ROUTE24",
  border = "^",
  grid = [[
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    tttttt,,,,,^^^^^^^^^,,,,,,tttt,^^^^^^^^^
    tttttt,,,,,^^^^^^^^^,,,,,,tttt,^^^^^^^^^
    tttt,,,.,,,,,,,,,,,,,,tttttttt..^^^^^^^^
    ttttvvv.vvvvvvbbbbbbbbtttttttt..^^^^^^^^
    ttttgggggggg,,<,,,,,bbtttttt......^^^^^^
    ttttgggggggg,,Lvv.vvbbtttttti.......^^^^
    tttt,,,,tt,,gggg,,ggoooo,,<,,...tttt^^^^
    tttt,,,,tt,,gggg,,ggoooo,,Lvvv.vtttt^^^^
    tttttttt,,,,tt,,ttgggggggggggg,,tttt^^^^
    ttttttttvvvvtt,,ttgggggggggggg,,tttt^^^^
    gg,,gggggg,,ggggttttoooooooo^^^^^^^^^^^^
    gg,,gggggg,,ggggttttoooooooo^^^^^^^^^^^^
    ^^^^^^^^^^tttt,,,,,,ggoooooo^^^^^^^^^^^^
    ^^^^^^^^^^tttt,,,,,,ggoooooo^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
  ]],
  connections = { { map = "JO_MT_SILVER", dir = "west", offset = -16 } },
  things = { { "mountainHome", 6, 5 }, { "gate", 31, 7 } },
  doors = {
    { 7, 5, "door", to = "JO_ROUTE_28_HOUSE", at = 1 },
    { 33, 7, "opening", to = "JO_LEAGUE_GATE", at = 3 },
    { 34, 7, "opening", to = "JO_LEAGUE_GATE", at = 3, aside = true },
  },
  people = {},
  signs = { { 28, 9, "ROUTE 28" } },
  buried = { { 25, 4, "ITEM_RARE_CANDY", hidden = "ROUTE_28_HIDDEN_CANDY" } },
  scenes = {},
}
