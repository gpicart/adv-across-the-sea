-- Olivine City, the port of Johto: its lighthouse, a GYM without its LEADER,
-- and the road to the beach on the west.
local ROW = {} -- in front of the GYM, one row away from Silver
for x = 6, 14 do ROW[#ROW + 1] = { x, 13 } end
ROW[#ROW + 1], ROW[#ROW + 2] = { 8, 12 }, { 12, 12 }

local SILVER = {
  { "walk", "silver", "!", "wait" },
  { "song", "MUS_RG_ENCOUNTER_RIVAL" },
  { "say", "SILVER: …You again?\\p"
    .. "Don't make that face. I don't waste\nmy time on weaklings like you.\\p"
    .. "And speaking of weaklings, the LEADER\nof this GYM isn't here.\\p"
    .. "She's up in the LIGHTHOUSE, nursing a\nsick POKéMON. Boo-hoo!\\p"
    .. "A POKéMON that can't battle is of no\nuse. Let it go and be done with it!\\p"
    .. "Go and train in the LIGHTHOUSE. Maybe\nyou'll be a little less weak." },
  { "walk", "silver", "right", "right", "right", "right", "right", "right" },
  { "leave", "silver" },
  { "set", "SILVER_LEFT_OLIVINE" },
  { "var", "OLIVINE", 1 },
  { "song" },
}

return {
  id = "JO_OLIVINE_CITY",
  mapType = 2, -- a city
  song = "MUS_RG_VERMILLION",
  border = "w",
  grid = [[
    tttttttttttttttt.]....[.tttttttttttttttttttt
    tttttttttttttttt.]....[.tttttttttttttttttttt
    tttttttttttttttt.]....[.tttttttttttttttttttt
    tttttttttttttttt.]....[.tttttttttttttttttttt
    tttttttttttttt,,.]....[.,,tttttttttttttttttt
    tttttttttttttt,,.]....[.,,tttttttttttttttttt
    tttttttttttttt,,.]....[.,,tttttttttttttttttt
    tttttttttttttt,,.]....[.,,tttttttttttttttttt
    tttt,,................,...........tttttttttt
    tttt,,f,,,,,,,FFFF....FFFFFFFFFFFFtttttttttt
    tttt,]f,,,,,,,,ff,....[,,,,,,,,,,,tttttttttt
    tttt,],,,,,,,,,f,i....[,,,,,,,,,,,tttttttttt
    tttt,]................[...........tttttttttt
    tttt,]................[...........tttttttttt
    tttt,]ff..f,,,,,,,......,,,,,,,,,,tttttttttt
    tttt,]f,..f,,,,,,,......,,,,,,,,,,tttttttttt
    tttt,]FF..FF,,,,,F......~~~~~~~~~~~~ttttttww
    tttt,],,..,,,,,,,,......~~~~~~~~~~~~ttttttww
    tttt,]..................~~~~~~~~~~~~ttttttww
    tttt,]..................~~~~~~~~~~~~ttttttww
    tttt,],,,,,F,,,,,,......~~~~~~~~~~~~ttttttww
    tttt,],,,,,,,,,,,,......~~~~~~~~~~~~ttttttww
    ,,,,,],,,,,,,,,,,,......~~~~~~~~~~~~~~~~~~ww
    FFFFFF,,,,,,,,,,,,......~~~~~~~~~~~~~~~~~~ww
    ....................................rrwwwwww
    ....................................rrwwwwww
    yyyyyyyyyy^^~~~~^^...i,~~~..,,,,,,,,~~rrrrww
    yyyyyyyyyy^^~~~~^^....,~~~..,,,,,,,,~~rrrrww
    ~~~~~~~~~~~~~~~~~,....,~~~..,,,,,,,,~~~~rrww
    ~~~~~~~~~~~~~~~~~F....F~~~..,,,,,,,,~~~~rrww
    ~~~~~~~~~~~~~~~~~,,,,,,~~~..........~~~~rrww
    ~~~~~~~~~~~~~~~~~,,,,,,~~~.......i..~~~~rrww
    ~~~~~~~~~~~~~~~~~,,,,,,~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~,,,,,,~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~,,,,,,~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~,,,,,,~~~~~~~~~~~~~~~~~rrww
    rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrww
    rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrww
    wwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww
    wwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww
    wwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww
    wwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww
  ]],
  connections = {
    { map = "JO_ROUTE_39", dir = "north", offset = 6 },
    { map = "JO_ROUTE_40", dir = "west", offset = 20 },
  },
  things = {
    { "gym", 7, 11 }, { "gymSign", 14, 11 }, { "portHome", 24, 11 }, { "portHome", 29, 11 },
    { "portHome", 12, 17 }, { "mart", 18, 19 }, { "portHome", 6, 23 }, { "center", 12, 23 },
    { "lighthouse", 28, 29 }, { "portHall", 17, 34 }, { "gateLightBehind", 18, 29 },
  },
  doors = {
    { 14, 23, "door", to = "JO_OLIVINE_CENTER", at = 1 },
    { 20, 19, "door", to = "JO_OLIVINE_MART", at = 1 },
    { 10, 11, "door", to = "JO_OLIVINE_GYM", at = 1 },
    { 7, 23, "door", to = "JO_OLIVINE_CAFE", at = 1 },
    { 30, 11, "door", to = "JO_OLIVINE_HEALED_HOUSE", at = 1 },
    { 25, 11, "door", to = "JO_OLIVINE_FAMILY_HOUSE", at = 1 },
    { 13, 17, "door", to = "JO_OLIVINE_FISHERS_HOUSE", at = 1 },
    { 31, 29, "door", to = "JO_LIGHTHOUSE_1F", at = 1 },
    { 19, 29, "down", to = "JO_OLIVINE_PORT", at = 1 },
    { 20, 29, "down", to = "JO_OLIVINE_PORT", at = 1, aside = true },
  },
  people = {
    { "silver", 10, 12, "down", hidden = "SILVER_LEFT_OLIVINE", talk = SILVER },
    { "OBJ_EVENT_GFX_SAILOR", 26, 29, "right", name = "lookout", talk = {
      { "ifIs", "AMPHY", 2, yes = {
        { "say", "The light is back! Now no ship will\nlose its way." },
      }, no = {
        { "say", "A dark road is dangerous, but the sea\nat night is far worse!\\p"
          .. "Without the light of the LIGHTHOUSE\nno ship can sail." },
      } },
    } },
    { "OBJ_EVENT_GFX_BOY", 20, 13, "left", name = "boy", restless = true, talk = {
      { "say", "Is that a POKéDEX? Wow! How many are\nin it?" },
    } },
    { "OBJ_EVENT_GFX_SAILOR", 17, 23, "up", name = "singer", wanders = true, talk = {
      { "say", "Oh, how sweet is the sea! And the sun\ngoing down on it!\\p"
        .. "Sing with me! Yo-ho-ho!" },
    } },
    { "OBJ_EVENT_GFX_LASS", 7, 25, "down", name = "girl", talk = {
      { "say", "The beach is that way, on ROUTE 40.\\p"
        .. "With SURF you can go on to CIANWOOD,\nacross the sea." },
    } },
  },
  signs = {
    { 14, 11, "OLIVINE CITY POKéMON GYM\nLEADER: JASMINE\\pA girl with a heart of steel" },
    { 17, 11, "OLIVINE CITY\nThe port closest to foreign lands" },
    { 21, 26, "OLIVINE PORT\nPier of the FAST SHIP" },
    { 33, 31, "OLIVINE LIGHTHOUSE\nIts friends call it GLITTER." },
  },
  scenes = { { cells = ROW, var = "OLIVINE", is = 0, steps = SILVER } },
}
