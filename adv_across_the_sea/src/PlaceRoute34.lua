-- Route 34, along the sea from Ilex Forest to Goldenrod City, with the
-- DAY-CARE halfway.  The beach in the south is only got to over the water.
local DAY_CARE = "FR_FOUR_ISLAND_POKEMON_DAY_CARE"

-- He keeps the EGG, as the one of the other region's islands does; but first
-- there is the odd one that nobody came for.
local AS_THERE = { "theirs", "FR_FOUR_ISLAND", 1 }
local keeper = { { "ifSet", "ODD_EGG_GIVEN", yes = { AS_THERE }, no = {
  { "say", "I'm the DAY-CARE MAN. Come closer,\nI've got something odd here!\\p"
    .. "We were looking after somebody's\nPOKéMON, and one day… an EGG!\\p"
    .. "Its TRAINER didn't want it, so I've\nkept it all this time.\\p"
    .. "You look like one who walks a lot.\nHere, it's yours!" },
  { "egg", odd = true, yes = {
    { "got", "{PLAYER} received the ODD EGG!" },
    { "set", "ODD_EGG_GIVEN" },
    { "say", "Nobody knows what will come out of\nit. It'll have an unusual move!" },
  }, no = {
    { "say", "Oh, you've no room for it, not even in\nthe PC. It can wait here." },
    AS_THERE,
  } },
} } }

return {
  {
    id = "JO_ROUTE_34",
    mapType = 3, -- a road
    song = "MUS_RG_ROUTE24",
    border = "t",
    grid = [[
    wwwwwwww~~~~tttt....,,tttttttt
    wwwwwwww~~~~tttt....,,tttttttt
    wwwwwwwwrr~~tttt....,,tttttttt
    wwwwwwwwrr~~tttt....,,tttttttt
    wwwwwwww~~rr~~tt......ggtttttt
    wwwwwwww~~rr~~tt......ggtttttt
    wwwwwwww~~rrrrgg....i.ggtttttt
    wwwwwwww~~rrrrgg......ggtttttt
    wwwwwwww~~~~~~......ggggtttttt
    wwwwwwww~~~~~~......ggggtttttt
    wwwwwwwwrr~~~~....tttttttttttt
    wwwwwwwwrr~~~~....tttttttttttt
    wwwwwwww~~~~~~....bb,,,,,,,,tt
    wwwwwwww~~~~~~....iF,,,,,,,,tt
    wwwwwwww~~~~~~......,,,,,,,,tt
    wwwwwwww~~~~~~......,,,,,,,,tt
    wwwwwwww~~~~~~gg....,,,,,,f,tt
    wwwwwwww~~~~~~gg....,,f,,,,ftt
    wwwwwwww~~~~~~~~....,f,f,,o,tt
    wwwwwwww~~~~~~~~....,,,,,,o,tt
    wwwwwwww~~~~~~~~gg..,,ooooo,tt
    wwwwwwww~~~~~~~~gg..,,,,,,,,tt
    wwwwwwww~~~~~~~~gg........ggtt
    wwwwwwww~~~~~~~~gg........ggtt
    wwwwwwww~~~~~~~~FFgggggg....tt
    wwwwwwww~~~~~~~~y,gggggg....tt
    wwwwwwww~~~~~~~~y,....gggg..tt
    wwwwwwww~~~~~~~~y,....gggg..tt
    wwwwwwww~~~~~~yyy,gggggggg..tt
    wwwwwwww~~~~~~yyy,gggggggg..tt
    wwwwwwww~~~~~~yyy,gggggg....tt
    wwwwwwww~~~~~~yyy,gggggg....tt
    wwwwwwww~~~~~~yyttgg,,ff..ggtt
    wwwwwwww~~~~~~yyttggfi,,..ggtt
    wwwwwwww~~~~~~ttttgg......ggtt
    wwwwwwww~~~~~~ttttgg......ggtt
    wwwwwwww~~~~~~tttttt....tttttt
    wwwwwwww~~~~~~tttttt....tttttt
    wwwwwwww~~~~~~tttt,,,,,,,,tttt
    wwwwwwww~~~~~~tttt,,,,,,,,tttt
    wwwwwwww~~~~~~tttt,,,,,,,,tttt
    wwwwwwww~~~~~~tttt,,,,,,,,tttt
    wwwwwwww~~~~~~yytt,,,,,,,,tttt
    wwwwwwww~~~~~~yytt,,,,,,,,tttt
    wwwwwwwwttttttyytt,,,,,,,,tttt
    wwwwwwwwttttttyytt,,,,,,,,tttt
    ttttttttttttttyytttttttttttttt
    ttttttttttttttyytttttttttttttt
    ttttttttttyyyyyyyyyytttttttttt
    ttttttttttyyyyyyyyyytttttttttt
    ttttttttttttyyyytttttttttttttt
    ttttttttttttyyyytttttttttttttt
    tttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttt
  ]],
    connections = {
      { map = "JO_GOLDENROD_CITY", dir = "north", offset = -14 },
    },
    things = {
      { "ochreHome", 20, 15 }, { "gateBehind", 19, 45 }, { "gateLightBehind", 20, 37 }, { "fence", 20, 21 },
      { "fence", 21, 21 }, { "fence", 22, 21 }, { "fence", 23, 21 }, { "fence", 24, 21 }, { "fence", 25, 21 },
      { "fence", 26, 21 }, { "sideFence", 20, 16 }, { "sideFence", 20, 18 }, { "sideFence", 20, 19 },
      { "sideFence", 20, 20 },
      -- The beach behind it is only got to over the water.
      { "sideFence", 17, 25 }, { "sideFence", 17, 26 }, { "sideFence", 17, 27 }, { "sideFence", 17, 28 },
      { "sideFence", 17, 29 }, { "sideFence", 17, 30 }, { "sideFence", 17, 31 },
    },
    doors = {
      { 21, 37, "down", to = "JO_ROUTE_34_GATE", at = 2 },
      { 21, 15, "door", to = "JO_DAY_CARE", at = 1 },
      { 22, 37, "down", to = "JO_ROUTE_34_GATE", at = 2, aside = true },
    },
    people = {
      { "OBJ_EVENT_GFX_OLD_MAN_1", 23, 16, "down", name = "dayCare", talk = keeper },
      { "OBJ_EVENT_GFX_PSYDUCK", 22, 18, "left", name = "guest1",
        talk = { { "cry", "PSYDUCK" }, { "say", "PSYDUCK: …Psy?" } } },
      { "OBJ_EVENT_GFX_JIGGLYPUFF", 25, 19, "left", name = "guest2",
        talk = { { "cry", "JIGGLYPUFF" }, { "say", "JIGGLYPUFF: Jiggly!" } } },
      { "OBJ_EVENT_GFX_YOUNGSTER", 21, 7, "left", name = "samuel", trainer = "samuel", sight = 3, talk = {
        { "say", "I'll train twice as hard. One day I'll\nbe a GYM LEADER, you'll see." },
      } },
      { "OBJ_EVENT_GFX_YOUNGSTER", 23, 32, "down", name = "ian", trainer = "ian", sight = 3, talk = {
        { "say", "I do my best so that the whole class\nlooks up to me." },
      } },
      { "OBJ_EVENT_GFX_CAMPER", 19, 20, "down", name = "todd", trainer = "todd", sight = 4, talk = {
        { "say", "I was going to buy at the DEPARTMENT\nSTORE of GOLDENROD. Not any more." },
      } },
      { "OBJ_EVENT_GFX_PICNICKER", 18, 26, "left", name = "gina", trainer = "gina", sight = 2, talk = {
        { "say", "You're too good to practise with!" },
      } },
      { "OBJ_EVENT_GFX_GENTLEMAN", 26, 28, "up", name = "brandon", trainer = "brandon", sight = 3, talk = {
        { "say", "It came back with moves that I didn't\nknow it had. I got all mixed up!" },
      } },
      { "OBJ_EVENT_GFX_POLICEMAN", 17, 11, "right", name = "officer", talk = {
        { "say", "All quiet today. Behave yourself, and\nit will stay that way.\\p"
          .. "If you see anybody dressed in black,\ncall me." },
      } },
      { "OBJ_EVENT_GFX_COOLTRAINER_F", 19, 48, "left", name = "irene", trainer = "irene", sight = 5, talk = {
        { "say", "This beach is our secret. Isn't it\nlovely? Don't tell anybody!" },
      } },
      { "OBJ_EVENT_GFX_COOLTRAINER_F", 11, 48, "right", name = "jenn", trainer = "jenn", sight = 3, talk = {
        { "say", "A little sun every day, and you grow\nstronger. It works on POKéMON, too." },
      } },
      { "OBJ_EVENT_GFX_COOLTRAINER_F", 14, 51, "up", name = "kate", trainer = "kate", sight = 2, talk = {
        { "ifSet", "SOFT_SAND_GIVEN", no = {
          { "say", "There was nothing I could do. You're\nreally good!\\pTake this. You've earned it." },
          { "item", "ITEM_SOFT_SAND" },
          { "set", "SOFT_SAND_GIVEN" },
          { "say", "It makes GROUND-type moves stronger." },
        }, yes = {
          { "say", "Sorry that we jumped on you like that.\nNobody had ever found us here!" },
        } },
      } },
      { "OBJ_EVENT_GFX_ITEM_BALL", 15, 30, "down", name = "ball1", hidden = "ROUTE_34_NUGGET", found = "ITEM_NUGGET" },
    },
    buried = {
      { 16, 31, "ITEM_RARE_CANDY", hidden = "ROUTE_34_HIDDEN_CANDY" },
      { 25, 18, "ITEM_SUPER_POTION", hidden = "ROUTE_34_HIDDEN_POTION" },
    },
    signs = {
      { 20, 6, "ROUTE 34\nGOLDENROD CITY - AZALEA TOWN" },
      { 18, 13, "DAY-CARE\\pLeave a POKéMON, pick up a stronger\none!" },
      { 21, 33, "TRAINER TIPS\\pSome trees give fruit again every day.\nRemember where each one is." },
    },
  },
  {
    id = "JO_DAY_CARE",
    mapType = 8, -- an inside
    like = DAY_CARE,
    keep = "all",
    doors = { { 4, 7, "down", to = "JO_ROUTE_34", at = 2 } },
    people = {},
    signs = {},
  },
}
