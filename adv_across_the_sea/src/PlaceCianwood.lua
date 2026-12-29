-- Cianwood City, at the end of the sea: CHUCK's GYM, the PHARMACY, and a beach
-- where EUSINE sees SUICUNE run over the waves.
local WIFE = {
  { "ifSet", "FLY_GIVEN", yes = {
    { "say", "He lost to you, so now he trains all\nday. Good! He was getting a belly.\\p"
      .. "With FLY you can be back in OLIVINE in\nno time." },
  }, no = { { "ifSet", "STORM_BADGE", yes = {
    { "say", "That's this city's BADGE! Then take\nthis HM, as I promised." },
    { "item", "ITEM_HM02" },
    { "set", "FLY_GIVEN" },
    { "say", "It's FLY. A POKéMON that knows it\ntakes you to any town you've been to." },
  }, no = {
    { "say", "You came over all that sea? How hard!\\p"
      .. "It would be easier if your POKéMON\ncould FLY…\\p"
      .. "Beat my husband at the GYM, and come\nback. I'll have something nice." },
  } } } },
}

local function after()
  return {
    { "say", "EUSINE: You're amazing, {PLAYER}!\nNow I see why POKéMON come to you.\\p"
      .. "I'll go on looking for SUICUNE. I'm\nsure we'll meet again. Farewell!" },
    { "walk", "eusine", "down", "down", "down", "down" },
    { "leave", "eusine" },
    { "set", "EUSINE_OFF_CIANWOOD" },
    { "var", "BEASTS", 3 },
    { "clear", "SUICUNE_OFF_ROUTE_42" },
    { "song" },
  }
end

-- It stands there from the day it woke up, to be seen from down the beach,
-- until the player comes close.
local ARRIVES = {}
for _, met in ipairs({ 1, 2 }) do
  table.insert(ARRIVES, { "ifIs", "BEASTS", met, yes = { { "clear", "SUICUNE_OFF_CIANWOOD" } }, no = {} })
end

local SUICUNE = {
  { "clear", "SUICUNE_OFF_CIANWOOD" },
  { "appear", "suicune" },
  { "walk", "player", "look up", "!", "wait" },
  { "cry", "SUICUNE" },
  { "walk", "suicune", "look down", "wait", "wait", "wait" },
  { "walk", "player", "down", "look up" },
  { "walk", "suicune", "right", "down", "down", "right", "right", "right", "right", "right", "right" },
  { "leave", "suicune" },
  { "set", "SUICUNE_OFF_CIANWOOD" },
  { "say", "It ran away over the sea…" },
  { "clear", "EUSINE_OFF_CIANWOOD" },
  { "appear", "eusine" },
  { "walk", "eusine", "up", "up", "up" },
  { "walk", "player", "look down" },
  { "say", "EUSINE: {PLAYER}! Wasn't that\nSUICUNE just now?\\p"
    .. "I only saw it for a second, but it was\nrunning on the waves!\\p"
    .. "So beautiful, so great… And how it\nraces across towns and roads!\\p"
    .. "I want to see it up close. I've made\nup my mind.\\p"
    .. "I'll battle you as a TRAINER, so that\nSUICUNE respects me! Come on!" },
  { "fight", "eusine", won = after() },
}

local BAY = { { 11, 16 } }

local function rock(x, y, name) return { "OBJ_EVENT_GFX_ROCK_SMASH_ROCK", x, y, "down", name = name } end

return {
  id = "JO_CIANWOOD_CITY",
  mapType = 2, -- a city
  song = "MUS_RG_CINNABAR",
  border = "^",
  arrives = ARRIVES,
  grid = [[
    ^^^^^^^^^^^^^^^^wwwwwwwwwwrr~~
    ^^^^^^^^^^^^^^^^wwwwwwwwwwrr~~
    ^^^^^^^^^^^^^^^^wwwwwwwwwwrr~~
    ^^^^^^^^^^^^^^^^wwwwwwwwwwrr~~
    ^^^^^^^^^^^^^^^^wwwwwwwwwwrr~~
    ^^^^^^^^^^^^^^^^wwwwwwwwwwrr~~
    ^^^^^^^^^^^^^^^^wwwwwwwwwwrr~~
    ^^^^^^^^^^^^^^^^wwwwwwwwwwrr~~
    ^^^^^^^^^^^^^^^^wwwwwwrrrrrr~~
    ^^^^^^^^^^^^^^^^wwwwwwrrrrrr~~
    ^^^^^^^^^^^^^^^^^^wwwwrr~~~~~~
    ^^^^^^^^^^^^^^^^^^wwwwrr~~~~~~
    ^^^^^^^^^^^^^^^^^^wwwwrr~~~~~~
    ^^^^^^^^^^^^^^^^^^wwwwrr~~~~~~
    ^^^^^^^^^^yy^^^^^^wwrrrr~~~~~~
    ^^^^^^^^^^vy^^^^^^wwrrrr~~~~~~
    ^^^^yyyyyyyyyy~~~~rr~~~~~~~~~~
    ^^^^yyyyy,f,yy~~~~rr~~~~~~~~~~
    ^^^^yyyyyff,yy~~~~rr~~~~~~~~~~
    ^^^^yyyyyyyyyy~~~~rr~~~~~~~~~~
    ^^^^^^yyyyyy~~~~~~rr~~~~~~~~~~
    ^^^^^^yyyyyy~~~~~~rr~~~~~~~~~~
    ^^^^^^yyyy~~~~~~~~rr~~~~~~~~~~
    ^^^^^^yyyy~~~~~~~~rr~~~~~~~~~~
    ^^^^yyyyjy~~~~~~rrrr~~~~~~~~~~
    ^^^^yyyyyy~~~~~~rrrr~~~~~~~~~~
    ^^^^yyyyyyyy~~~~rr~~~~~~~~~~~~
    ^^^^,fyyyyyy~~~~rr~~~~~~~~~~~~
    ^^^^f,yyyyyyyyyyrr~~~~~~~~~~~~
    ^^^^yyyyyyyyyyyyrr~~~~~~~~~~~~
    ^^^^^^yyyyyyyfyyyyyy~~~~~~~~~~
    ^^^^^^yyyyyyyfyyyyyy~~~~~~~~~~
    ^^^^^^yyyyyyyyyyyyyyyyyy~~~~~~
    ^^^^^^yyjyyyyyyyyyyyyyyy~~~~~~
    ^^^^^^^^^^yyyyyyyyyyjyyyyy~~~~
    ^^^^^^^^^^yyyyyyyyyyyyyyyy~~~~
    ^^^^^^^^^^f,yyyyyyyfyyyyyy~~~~
    ^^^^^^^^^^,,yyyyyyyfyyyyyy~~~~
    ^^^^^^^^^^,fyyyyyyyyyyyyyyyy~~
    ^^^^^^^^^^yyyyyyyyyyyyyyyyyy~~
    ^^^^^^^^^^yyyyyyyyyyyy,,,,,y~~
    ^^^^^^^^^^yyyyyyyyyyyy,,,,,y~~
    ^^^^^^,,,,,,yyfyyyyyyy,,,,,y~~
    ^^^^^^,,,,,,yyfyyyyyyy,,,,,y~~
    ^^^^^^,,,,,,yyyyyyyyyy,,,,,y~~
    ^^^^^^,,,,,,yyyyyyyyyy,,,,,y~~
    ^^^^^^yyyyyyyyyyyyyyyyyyyyyy~~
    ^^^^^^yyyyyyyyyyyyyyyyyyyyyy~~
    ^^^^^^^^yy,f,yyyyyyy^^^^^^^^^^
    ^^^^^^^^yy,,fyyyyyyj^^^^^^^^^^
    ^^^^^^^^^^^^yyyyyyyy^^^^^^^^^^
    ^^^^^^^^^^^^yyyyyyyy^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
  ]],
  connections = {
    { map = "JO_ROUTE_41", dir = "east", offset = 0 },
  },
  things = {
    { "islandHome", 4, 17 }, { "islandHome", 8, 31 }, { "islandHome", 14, 37 }, { "gym", 5, 45 },
    { "beachGymSign", 12, 45 }, { "islandHome", 15, 43 }, { "center", 22, 45 }, { "islandHome", 14, 49 },
  },
  doors = {
    { 24, 45, "door", to = "JO_CIANWOOD_CENTER", at = 1 },
    { 8, 45, "door", to = "JO_CIANWOOD_GYM", at = 1 },
    { 15, 49, "door", to = "JO_CIANWOOD_PHARMACY", at = 1 },
    { 16, 43, "door", to = "JO_MANIACS_HOUSE", at = 1 },
    { 9, 31, "door", to = "JO_PHOTO_STUDIO", at = 1 },
    { 15, 37, "door", to = "JO_CIANWOOD_TALES_HOUSE", at = 1 },
    { 5, 17, "door", to = "JO_SEERS_HOUSE", at = 1 },
  },
  people = {
    { "OBJ_EVENT_GFX_WOMAN_3", 10, 48, "down", name = "wife", talk = WIFE },
    { "OBJ_EVENT_GFX_YOUNGSTER", 21, 37, "down", name = "boy", talk = {
      { "say", "With FLY you're in OLIVINE in a\nblink. I swam here, and look at me!" },
    } },
    { "OBJ_EVENT_GFX_MAN", 17, 33, "left", name = "man", wanders = true, talk = {
      { "say", "The rocks north of the town can be\nbroken. There may be something there.\\p"
        .. "ROCK SMASH would do it." },
    } },
    { "OBJ_EVENT_GFX_LASS", 14, 44, "left", name = "lass", talk = {
      { "say", "CHUCK, the LEADER, trains hand to hand\nwith his own POKéMON!" },
    } },
    { "OBJ_EVENT_GFX_OLD_MAN_1", 9, 20, "right", name = "gramps", talk = {
      { "say", "Between here and OLIVINE there are a\nfew islands.\\p"
        .. "They say a creature of the sea lives\nthere. My grandfather saw it!" },
    } },
    { "OBJ_EVENT_GFX_SUICUNE", 10, 14, "down", name = "suicune", hidden = "SUICUNE_OFF_CIANWOOD" },
    { "eusine", 11, 21, "up", hidden = "EUSINE_OFF_CIANWOOD" },
    rock(9, 16, "rock1"), rock(10, 17, "rock2"), rock(4, 25, "rock3"), rock(5, 29, "rock4"), rock(10, 27, "rock5"),
    rock(4, 19, "rock6"),
  },
  buried = {
    { 4, 19, "ITEM_REVIVE", hidden = "CIANWOOD_HIDDEN_REVIVE" },
    { 5, 29, "ITEM_MAX_ETHER", hidden = "CIANWOOD_HIDDEN_ETHER" },
  },
  signs = {
    { 20, 34, "CIANWOOD CITY\nA port among rough seas" },
    { 12, 45, "CIANWOOD CITY POKéMON GYM\nLEADER: CHUCK\\pHis fists talk for him" },
    { 19, 49, "CIANWOOD PHARMACY\n500 years looking after you" },
    { 8, 33, "PHOTO STUDIO\nA picture to remember!" },
    { 8, 24, "POKé SEER\nThe house up ahead, to the north" },
  },
  scenes = {
    { cells = BAY, var = "BEASTS", is = 1, steps = SUICUNE },
    { cells = BAY, var = "BEASTS", is = 2, steps = SUICUNE },
  },
}
