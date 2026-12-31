-- Ecruteak City, where the leaves are always yellow and red: the DANCE
-- THEATER, what is left of one of its two towers, and the other one behind
-- the hall of the sages.

-- Who lets nobody into the tower without its bell.
local KEEPER = {
  { "ifItem", "ITEM_CLEAR_BELL", yes = {
    { "say", "That bell! It's the one that rang from\nour top floor, long ago…\\p"
      .. "Do you hear it? Something is answering\nfrom inside. Please, go in!" },
    { "walk", "keeper", "look up" },
    { "sound", "SE_DOOR" },
    { "walk", "keeper", "up" },
    { "leave", "keeper" },
    { "walk", "partner", "up" },
    { "leave", "partner" },
    { "set", "TIN_KEEPER_ASIDE" },
  }, no = {
    { "say", "Our top floor had a bell once, the\nCLEAR BELL. It was lost long ago.\\p"
      .. "Until the CLEAR BELL is back, the\nTIN TOWER stays shut." },
    { "say", "Stay as long as you like, though. The\nleaves never stop falling here." },
  } },
}

return {
  id = "JO_ECRUTEAK_CITY",
  mapType = 2, -- a city
  song = "MUS_RG_LAVENDER",
  border = "t",
  grid = [[
    ttttttttaaaaAAAAAAAAAAaaaaAAAAAAAAAAAAAAAAAAAAAAAAaa
    ttttttttaaaaAAAAAAAAAAaaaaAAAAAAAAAAAAAAAAAAAAAAAAaa
    ttttttttaaaaAAAAaaAAAAAAaaAAAAAAAAAAAAAAAAAAAAAAaaaa
    ttttttttaaaaAAAAaaAAAAAAaaAAAAAAAAAAAAAAAAAAAAAAaaaa
    ttttttttaaaaAAAAAAAAAA,,,,,,AAAAAAAAAAAAAAAAAAAAAAaa
    ttttttttaaaaAAAAAAAAAA,,,,,,AAAAAAAAAAAAAAAAAAAAAAaa
    tttttttt^^^^^^^^^^^^AA,,,,,,AAAAAAAAAAAAAAAAAAAAaaaa
    tttttttt^^^^^^^^^^^^AA,,,,,,AAAAAAAAAAAAAAAAAAAAaaaa
    tttttttt^^,,,,,,,^^^AA,,,,,,AAaaAAAAAAAAAA,,,,,,,,,,
    tttttttt^^,,,,,,,^^^AA,,,,,,AAaaAAAAAAAAAA,,,,,,,,,,
    tttttttt^^,,,,,,,^^^AA,...............aaAA,,,,,,,,,,
    tttttttt^^,,,,,,,^^^AA,...............aaAA,,,,,,,,,,
    tttttttt^^,,,,,,,^^^aaAAAAAAAAAAAAAA......,,,,,,,,,,
    tttttttt^^,,,,,,,^^^aaAAAAAAAAAAAAAA......,,,,,,,,,,
    tttttttt^^......^^,,aaAAaaAAAAAAAAaaAAAA....,,,,,,,,
    tttttttt^^......^^,,aaAAaaAAAAAAAAaaAAAA....,,,,,,,,
    ttttttttaaFFFF..AA,,,,,,,,,,,,,,AAAAAAAAAA........aa
    ttttttttaa......AA,,,,,,,,,,,,,,AAAAAAAAAA........aa
    ttttttttaai......>,,,,,,,,,,,,,bAAAAAAAAAA....i...aa
    ttttttttaa..vvVVvJ,,,,,,,,,,,,,bAAAAAAAAAA........aa
    ttttttttttlllllllllllllllllllloooooooo,,,,tttttttttt
    ttttttttttlllllllllllllllllllloooooooo,,,,tttttttttt
    ttttttttttll,,,,,,ll,,,,,lll,f,,oooooo,,,,tttttttttt
    ttttttttttll,,,,,,ll,,,,,lllf,f,,,,,,,,,,,tttttttttt
    ,,,,,,,,,,ll,,,,,,ll,,,,,llllllllllllllllltttttttttt
    ,,,,,,,,,,ll,,,,,,ll,,,,,llllllllllllllllltttttttttt
    ,,,,,,,,llllllllllllllllllll,,,,,,,,,,,,lltttttttttt
    ,,,,,,,,llllllllllllllllllll,,,,,,,,,,,,lltttttttttt
    ttttttttttll,,,,,,ll,,,,,lll,,,,,,,,,,,,lltttttttttt
    ttttttttttll,,,,,,ll,,,,,lll,,,,,,,,,,,,lltttttttttt
    ttttttttttll,,,,,,ll,ff,,lll,,,,,,,,,,,,lltttttttttt
    ttttttttttll,,,,,,ll,f,i,lll,,,,,,,,,,,,lltttttttttt
    ttttttttttlllllllllllllllllllllllllllllllltttttttttt
    ttttttttttlllllllllllllllllllllllllllllllltttttttttt
    ttttttttttll,,,,,,ll,,,,,lllf,,,,,,,,,,,ll,,,,,,,,,,
    ttttttttttll,,,,,,ll,,,,,lllf,,,,,,f,,,,ll,,,,,,,,,,
    ttttttttttll,,,,,,ll,,,,,lllf,,,,,,,,,,,llll,,,,,,,,
    ttttttttttll,,,,,,ll,,,,,lll,,,,,,,,,,,,llll,,,,,,,,
    ttttttttttlllllllllllllllllllllllllllllllltttttttttt
    ttttttttttlllllllllllllllllllllllllllllllltttttttttt
    tttttttttttttttttttttttt,,,,tttttttttttttttttttttttt
    tttttttttttttttttttttttt,,,,tttttttttttttttttttttttt
    tttttttttttttttttttttttt,,,,tttttttttttttttttttttttt
    tttttttttttttttttttttttt,,,,tttttttttttttttttttttttt
    tttttttttttttttttttttttt,,,,tttttttttttttttttttttttt
    tttttttttttttttttttttttt,,,,tttttttttttttttttttttttt
    tttttttttttttttttttttttt,,,,tttttttttttttttttttttttt
    tttttttttttttttttttttttt,,,,tttttttttttttttttttttttt
    tttttttttttttttttttttttt,,,,tttttttttttttttttttttttt
    tttttttttttttttttttttttt,,,,tttttttttttttttttttttttt
  ]],
  things = {
    { "burnedTower", 10, 13 }, { "bellTower", 43, 15 }, { "redHome", 23, 9 }, { "sagesHall", 23, 19 },
    { "springRings", 32, 22 }, { "spring", 32, 21 }, { "torii", 23, 43 },
    { "sagesHome", 18, 19 }, { "redHome", 12, 25 }, { "redHome", 20, 25 }, { "theatre", 28, 31 },
    { "mart", 36, 31 }, { "redHome", 12, 31 }, { "gym", 12, 37 }, { "gymSign", 19, 37 }, { "redHome", 20, 37 },
    { "center", 29, 37 }, { "redHome", 36, 37 }, { "sideGate", 1, 27 }, { "sideGate", 43, 37 },
  },
  doors = {
    { 31, 37, "door", to = "JO_ECRUTEAK_CENTER", at = 1 },
    { 38, 31, "door", to = "JO_ECRUTEAK_MART", at = 1 },
    { 15, 37, "door", to = "JO_ECRUTEAK_GYM", at = 1 },
    { 31, 31, "door", to = "JO_DANCE_THEATER", at = 1 },
    { 13, 13, "opening", to = "JO_BURNED_TOWER_1F", at = 1 },
    { 26, 19, "door", to = "JO_SAGES_HALL", at = 1 },
    { 13, 31, "door", to = "JO_ECRUTEAK_OLD_HOUSE", at = 1 },
    { 21, 37, "door", to = "JO_ECRUTEAK_SEEKERS_HOUSE", at = 1 },
    { 8, 26, "left", to = "JO_ROUTE_38_GATE", at = 2 },
    { 43, 36, "right", to = "JO_ROUTE_42_GATE", at = 1 },
    { 24, 9, "door", to = "JO_SAGES_HALL", at = 2 },
    { 46, 15, "door", to = "JO_TIN_TOWER_1F", at = 1 },
    { 13, 25, "door", to = "JO_ECRUTEAK_WALKERS_HOUSE", at = 1 },
    { 21, 25, "door", to = "JO_ECRUTEAK_KIMONO_HOUSE", at = 1 },
    { 37, 37, "door", to = "JO_ECRUTEAK_TEA_HOUSE", at = 1 },
    { 45, 15, "door", to = "JO_TIN_TOWER_1F", at = 1, aside = true },
  },
  connections = {
    { map = "JO_ROUTE_37", dir = "south", offset = 9 },
  },
  people = {
    { "sage", 46, 16, "down", name = "keeper", hidden = "TIN_KEEPER_ASIDE", talk = KEEPER },
    { "sage", 45, 16, "down", name = "partner", hidden = "TIN_KEEPER_ASIDE", talk = KEEPER },
    { "OBJ_EVENT_GFX_OLD_MAN_1", 26, 23, "right", name = "gramps", talk = {
      { "say", "ECRUTEAK had two towers once, one in\nthe east and one in the west." },
    } },
    { "OBJ_EVENT_GFX_OLD_MAN_2", 28, 32, "right", name = "fan", talk = {
      { "say", "Do you dance as the KIMONO GIRLS do?\\p"
        .. "There's an odd gentleman at their\nTHEATER who gives presents, they say." },
    } },
    { "OBJ_EVENT_GFX_LASS", 29, 39, "down", name = "dancer", restless = true, talk = {
      { "say", "I'm on my way to the THEATER to\npractise. Are you coming?" },
    } },
    { "OBJ_EVENT_GFX_LITTLE_GIRL", 11, 17, "up", name = "girl", talk = {
      { "say", "There was a tower here. Grandma says\nit was much, much taller." },
    } },
    { "OBJ_EVENT_GFX_FAT_MAN", 17, 32, "down", name = "walker", restless = true, talk = {
      { "ifSet", "BEASTS_GONE", yes = {
        { "say", "Three big POKéMON went running past\nme, each its own way!\\p"
          .. "What on earth were they?" },
      }, no = {
        { "say", "The LIGHTHOUSE of OLIVINE is dark, I\nheard. The POKéMON that lit it is\\lill." },
      } },
    } },
    { "OBJ_EVENT_GFX_YOUNGSTER", 18, 22, "down", name = "reader", talk = {
      { "say", "POKéMON are going wild at the LAKE OF\nRAGE. How I'd like to see that!" },
    } },
    { "OBJ_EVENT_GFX_OLD_WOMAN", 11, 15, "left", name = "granny", talk = {
      { "say", "Long ago this tower burned, and three\nPOKéMON without a name died in it.\\p"
        .. "Then one with the colors of the\nrainbow came down, and gave them life." },
      { "say", "The LEADERS of the GYM have always\nhanded this story down.\\p"
        .. "Me? I had my own team, back then.\nHo ho ho!" },
    } },
  },
  buried = { { 31, 22, "ITEM_HYPER_POTION", hidden = "ECRUTEAK_HIDDEN_POTION" } },
  signs = {
    { 23, 31, "ECRUTEAK CITY\n“What was, meets what is.”" },
    { 46, 18, "TIN TOWER\\pThey say a POKéMON of legend rests\nat the top." },
    { 19, 37, "ECRUTEAK CITY POKéMON GYM\nLEADER: MORTY\\pHe sees what others can't" },
    { 29, 31, "DANCE THEATER\nThe KIMONO GIRLS dance today!" },
    { 10, 18, "BURNED TOWER\\pNobody knows how the fire began.\nIt isn't safe. Keep out!" },
  },
  scenes = {},
}
