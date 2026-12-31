-- Route 40: Olivine's beach, and the sea that begins there.
local function swimmer(who, x, y, facing, name, sight, says)
  return { "OBJ_EVENT_GFX_SWIMMER_" .. who .. "_WATER", x, y, facing, name = name, trainer = name, sight = sight,
    talk = { { "say", says } } }
end

return {
  id = "JO_ROUTE_40",
  mapType = 3, -- a road
  song = "MUS_RG_ROUTE24",
  border = "w",
  grid = [[
    ^^^^^^^^tttttttttttttttt
    ^^^^^^^^tttttttttttttttt
    ^^^^^^^^tttttt,,,,,,,,,,
    ^^^^^^^^ttttttFFFFFFFFFF
    ^^^^^^^^ttyyyy..........
    ^^^^^^^^ttyyyy..........
    ^^^^^^^^yyyyyyyyyyyyyyyy
    ^^^^^^^^yyyyyyyyyyyyyyyy
    ^^^^^^^^yyyyyyyyyyyy~~rr
    ^^^^^^^^yyyyyyyyyyyy~~rr
    wwww^^^^yyyyyyyyjyyy~~rr
    wwww^^^^yyyyyyyyyyyy~~rr
    wwwwrr~~~~~~yyyyyy~~~~rr
    wwwwrr~~~~~~yyyyyy~~~~rr
    wwwwrr~~~~~~~~~~~~~~~~rr
    wwwwrr~~~~~~~~~~~~~~~~rr
    wwwwrr~~~~~~~~~~~~~~~~rr
    wwwwrr~~~~~~~~~~~~~~~~rr
    wwrrrr~~~~~~~~~~~~~~~~rr
    wwrrrr~~~~~~~~~~~~~~~~rr
    wwrr~~~~~~~~~~~~~~~~~~rr
    wwrr~~~~~~~~~~~~~~~~~~rr
    wwrr~~~~~~~~~~~~~~~~~~rr
    wwrr~~~~~~~~~~~~~~~~~~rr
    wwrr~~~~~~~~~~~~~~~~~~rr
    wwrr~~~~~~~~~~~~~~~~~~rr
    rrrr~~~~~~~~~~~~~~~~~~rr
    rrrr~~~~~~~~~~~~~~~~~~rr
    rr~~~~~~~~~~~~~~~~~~~~rr
    rr~~~~~~~~~~~~~~~~~~~~rr
    rr~~~~~~~~~~~~~~~~~~~~rr
    rr~~~~~~~~~~~~~~~~~~~~rr
    rr~~~~~~~~~~~~~~~~~~~~rr
    rr~~~~~~~~~~~~~~~~~~~~rr
    rr~~~~~~~~~~~~~~~~~~~~rr
    rr~~~~~~~~~~~~~~~~~~~~rr
    rr~~~~~~~~~~~~~~~~~~~~rr
    rr~~~~~~~~~~~~~~~~~~~~rr
    rr~~~~~~~~~~~~~~~~~~~~rr
    rr~~~~~~~~~~~~~~~~~~~~rr
  ]],
  connections = {
    { map = "JO_OLIVINE_CITY", dir = "east", offset = -20 },
    { map = "JO_ROUTE_41", dir = "south", offset = -28 },
    { map = "JO_OLIVINE_WOODS", dir = "north", offset = 0 },
  },
  things = { { "beachHouse", 18, 3 } }, -- the house to buy; the top of its roof is in PlaceOlivineWoods.lua
  doors = { { 19, 3, "door", to = "JO_ROUTE_40_HOME", at = 1 } }, -- src/Route40House.lua sells it
  people = {
    swimmer("M", 16, 15, "left", "simon", 4, "CIANWOOD CITY is still a long way\noff, you know."),
    swimmer("M", 19, 30, "left", "randall", 4, "Swimming is good for every part of\nyou. It keeps you healthy!"),
    swimmer("F", 7, 19, "right", "elaine", 5, "But I'm the better swimmer. Oh, yes!"),
    swimmer("F", 12, 25, "left", "paula", 4, "I lie on my back like this, and the\nwaves carry me along."),
    { "OBJ_EVENT_GFX_ROCK_SMASH_ROCK", 9, 11, "down", name = "rock1" },
    { "OBJ_EVENT_GFX_ROCK_SMASH_ROCK", 8, 9, "down", name = "rock2" },
    { "OBJ_EVENT_GFX_ROCK_SMASH_ROCK", 9, 8, "down", name = "rock3" },
    { "OBJ_EVENT_GFX_LASS", 13, 13, "down", name = "lass", talk = {
      { "say", "You can't see it from here, but on the\nother side there's CIANWOOD." },
    } },
    { "OBJ_EVENT_GFX_TUBER_M_LAND", 16, 9, "right", name = "kid", restless = true, talk = {
      { "say", "I'm going to dig until I find a\nSHELLDER!" },
    } },
    { "OBJ_EVENT_GFX_COOLTRAINER_F", 15, 5, "left", name = "tourist", talk = {
      { "say", "I came to OLIVINE by ship, just to\nlook around.\\p"
        .. "A port feels so different from a big\ncity!" },
    } },
    { "OBJ_EVENT_GFX_BEAUTY", 10, 10, "down", name = "monica", talk = {
      { "ifDay", "monday", yes = {
        { "ifSet", "MONICA_GAVE", yes = {
          { "say", "MONICA: My brothers and sisters are\nall over JOHTO.\\p"
            .. "Let's see if you find us all!" },
        }, no = {
          { "say", "MONICA: Pleased to meet you. I'm\nMONICA of Monday.\\pLet's be friends! This is for you." },
          { "item", "ITEM_SHARP_BEAK" },
          { "set", "MONICA_GAVE" },
          { "say", "MONICA: It makes FLYING-type moves\nstronger. Give it to a bird!" },
        } },
      }, no = {
        { "say", "MONICA: Today isn't Monday, is it?\nWhat a pity…" },
      } },
    } },
  },
  buried = { { 9, 8, "ITEM_HYPER_POTION", hidden = "ROUTE_40_HIDDEN_POTION" } },
  signs = { { 16, 10, "ROUTE 40\nCIANWOOD CITY - OLIVINE CITY" } },
  scenes = {},
}
