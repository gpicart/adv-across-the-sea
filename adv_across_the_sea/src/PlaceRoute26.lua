-- Route 26, from the sea up to the gate of the POKéMON LEAGUE.
local function rival(who, name, x, y, facing, sight, says)
  return { "OBJ_EVENT_GFX_" .. who, x, y, facing, name = name, trainer = name, sight = sight,
    talk = { { "say", says } } }
end

local function ball(x, y, name, hidden, item)
  return { "OBJ_EVENT_GFX_ITEM_BALL", x, y, "down", name = name, hidden = hidden, found = item }
end

return {
  id = "JO_ROUTE_26",
  mapType = 3, -- a road
  song = "MUS_RG_ROUTE24",
  border = "^",
  grid = [[
    ^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^
    ^^^^^^...i^^^^^^^^^^
    ^^^^^^....^^^^^^^^^^
    ^^^^,,........^^^^^^
    ^^^^,,........^^^^^^
    ^^^^,,,,^^^^..^^^^^^
    ^^^^vvvv^^^^..^^^^^^
    ^^^^,,,,^^^^..^^^^^^
    ^^^^vvvv^^^^..^^^^^^
    ^^^^,,,,,,^^..^^^^^^
    ^^^^,,,,,,^^..^^^^^^
    ^^^^,,,,^^^^....^^^^
    ^^^^vvvv^^^^....^^^^
    ^^^^,,,,^^^^^^..^^^^
    ^^^^vvvv^^^^^^..^^^^
    ^^^^,,,,^^^^^^..^^^^
    ^^^^,,,,^^^^^^..^^^^
    ^^^^,,,,,,^^....^^^^
    ^^^^vvvvvv^^....^^^^
    ^^^^,,,,,,,,..,,^^^^
    ^^^^,,,,,,,,..,,^^^^
    ^^^^^^........^^^^^^
    ^^^^^^........^^^^^^
    ^^^^,,..^^^^^^^^^^^^
    ^^^^,,..^^^^^^^^^^^^
    ^^^^,,..^^^^^^^^^^tt
    ^^^^,,..^^^^^^^^^^tt
    ^^^^,,..^^^^^^wwwwww
    ^^^^,,..^^^^^^wwwwww
    ^^^^,,..^^^^~~rrwwww
    ^^^^,,..^^^^~~rrwwww
    ^^^^,,..^^~~~~rrwwrr
    ^^^^,,..^^~~~~rrwwrr
    ^^^^,,....~~~~rrwwww
    ^^^^,,....~~~~rrwwww
    ^^^^^^,,..^^^^^^^^ww
    ^^^^^^,,..^^^^^^^^ww
    ^^^^^^,,..^^^^^^^^^^
    ^^^^^^,,..^^^^^^^^^^
    ^^^^^^,,..^^^^^^^^^^
    ^^^^^^,,..^^^^^^^^^^
    ^^^^^^,,..,,^^^^^^^^
    ^^^^^^,,..,,^^^^^^^^
    ^^^^^^^^..,,tttttt^^
    ^^^^^^^^..,,tttttt^^
    ^^^^tttt..tttt^^tttt
    ^^^^tttt..tttt^^tttt
    ^^^^tttt..^^^^,,,,^^
    ^^^^tttt..^^^^,,,,^^
    ^^^^tttt....,,,,,,tt
    ^^^^tttt....,,,,,,tt
    ^^^^tt,,,,..,,,,,,tt
    ^^^^tt,,,,......,,tt
    ^^^^tt,,,,......,,tt
    ^^^^ttvvvvvvvv..vvtt
    ^^^^gggggggg,,..,,^^
    ^^^^gggggggg,,..,,^^
    ^^ttgggggggg,,..,,tt
    ^^ttgggggggg,,..,,tt
    ^^ttggtttt^^,,..,,tt
    ^^ttggtttt^^,,..,,tt
    ^^ttggtttttttt..,,tt
    ^^ttggtttttttt..,,tt
    ^^ttggggggtttt..,,tt
    ^^tt,,,,,gtttt..,,tt
    ^^tt,,,,,gtttt,,,,tt
    ^^tt,,,,,gtttt,,vvtt
    ^^tt,,,,,,tttt,,,,tt
    ^^tt,,,,,,tttt,,,,tt
    tttt,,tttttttt,,ggtt
    tttt,,tttttttt,,ggtt
    tttt,,tttttttt,,ggtt
    ttttvvttttttttvvggtt
    tttt,,tttt,,,,,,ggtt
    tttt,,tttt,,,,,,ggtt
    tttt,,<,,,,,ttggggtt
    tttt,,Lvvvvvttggggtt
    tt,,,,,,ggggtt,,ggtt
    tt,,,,,,ggggtt,,ggtt
    tt,,ttttttttttggtttt
    ttvvttttttttttggtttt
    tt,,tttttt,,,,ggtttt
    tt,,tttttt,,,,ggtttt
    tt,,tt~~~~==~~tttttt
    tt,,tt~~~~==~~tttttt
    tt,,tt~~~~==~~tttttt
    ttvvtt~~~~==~~tttttt
    tt,,tt~~~~==~~rrwwww
    tt,,tt~~~~==~~rrwwww
    ,,,,,,~~====~~rrwwww
    ,,,,,,~~====~~rrwwww
    tt,,,,~~==~~~~rrwwww
    tt,,,,~~==~~~~rrwwww
    ~~~~~~~~==~~~~rrwwww
    ~~~~~~~~==~~~~rrwwww
    ==========~~~~rrwwww
    ==========~~~~rrwwww
    ~~~~~~~~~~~~rrrrwwww
    ~~~~~~~~~~~~rrrrwwww
    rrrrrrrrrrrrrrwwwwww
    rrrrrrrrrrrrrrwwwwww
    wwwwwwwwwwwwwwwwwwww
    wwwwwwwwwwwwwwwwwwww
    wwwwwwwwwwwwwwwwwwww
    wwwwwwwwwwwwwwwwwwww
    wwwwwwwwwwwwwwwwwwww
    wwwwwwwwwwwwwwwwwwww
  ]],
  -- The mountain beside this road has its own edge, over the trees and the sea.
  past = {},
  connections = { { map = "JO_ROUTE_27", dir = "west", offset = 88 } },
  things = { { "gate", 5, 5 }, { "mountainHome", 13, 56 }, { "mountainHome", 4, 71 } },
  doors = {
    { 7, 5, "opening", to = "JO_LEAGUE_GATE", at = 1 },
    { 14, 56, "door", to = "JO_ROUTE_26_HEAL_HOUSE", at = 1 },
    { 5, 71, "door", to = "JO_ROUTE_26_WEEK_HOUSE", at = 1 },
    { 8, 5, "opening", to = "JO_LEAGUE_GATE", at = 1, aside = true },
  },
  people = {
    rival("COOLTRAINER_M", "jake", 14, 24, "left", 2,
      "The LEAGUE is going to be hard. I have\nto train some more.\\p"
        .. "They say that the ELITE FOUR are a lot\ntougher than GYM LEADERS."),
    rival("COOLTRAINER_M", "gaven", 9, 38, "left", 3,
      "VICTORY ROAD comes before the LEAGUE,\nand it's so hard that hardly anybody\\lgoes in."),
    rival("COOLTRAINER_F", "joyce", 10, 56, "down", 3,
      "I beat eight LEADERS, so I felt sure\nof myself. Too sure!"),
    rival("COOLTRAINER_F", "beth", 5, 8, "right", 4,
      "A boy with red hair beat me here. He\nwas strong, but he fought as if he\\lhad to win or else.\\p"
        .. "I was sorry for his POKéMON."),
    rival("YOUNGSTER", "richard", 13, 79, "right", 2,
      "People and POKéMON grow by what they\ngo through. So don't get lazy!"),
    rival("FISHER", "scott", 10, 92, "down", 3,
      "It's the same with fishing: if you\ngive up, it's over."),
    { "fruitTree", 12, 54, "down", name = "tree", talk = { { "fruit", "TREE_ROUTE_26", "ITEM_RAWST_BERRY" } } },
    ball(9, 15, "ball1", "ROUTE_26_MAX_ELIXIR", "ITEM_MAX_ELIXIR"),
  },
  signs = { { 9, 6, "ROUTE 26\nThe gate of the POKéMON LEAGUE" } },
  scenes = {},
}
